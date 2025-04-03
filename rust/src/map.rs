use std::collections::{HashSet, VecDeque};

use fast_poisson::Poisson2D;
use godot::classes::mesh::PrimitiveType;
use godot::classes::multi_mesh::TransformFormat;
use godot::classes::{ArrayMesh, Mesh, MultiMesh, RandomNumberGenerator, SurfaceTool};
use godot::{obj::WithBaseField, prelude::*};
use spade::handles::{FixedVertexHandle, VertexHandle};
use spade::{DelaunayTriangulation, FloatTriangulation, HasPosition, Point2, Triangulation};

#[derive(Clone, Debug)]
struct MapVertex {
    position: Vector2,
    distance_to_peak: usize,
}

impl HasPosition for MapVertex {
    type Scalar = f32;

    fn position(&self) -> Point2<Self::Scalar> {
        Point2 {
            x: self.position.x,
            y: self.position.y,
        }
    }
}

#[derive(GodotClass)]
#[class(tool, no_init)]
struct Map {
    triangulation: DelaunayTriangulation<MapVertex>,
    params: Gd<MapParams>,
}

#[godot_api]
impl Map {
    #[func]
    fn create(params: Gd<MapParams>) -> Gd<Self> {
        let poisson_points = Map::generate_poisson_points(params.bind().size, params.bind().radius);
        let boundary_points =
            Map::generate_boundary_points(params.bind().size, params.bind().radius);

        let points = [boundary_points, poisson_points]
            .concat()
            .into_iter()
            .map(|p| MapVertex {
                position: p,
                distance_to_peak: 0, // assigned later
            })
            .collect();

        let triangulation = DelaunayTriangulation::<MapVertex>::bulk_load_stable(points).unwrap();

        let mut map = Self {
            triangulation,
            params,
        };

        map.assign_distances();

        Gd::from_object(map)
    }

    #[func]
    fn get_map_origin(&self) -> Vector3 {
        Vector3::new(
            -self.params.bind().size / 2.0,
            0.0,
            -self.params.bind().size / 2.0,
        )
    }

    #[func]
    fn generate_ground_mesh(&self) -> Gd<ArrayMesh> {
        let mut st = SurfaceTool::new_gd();

        st.begin(PrimitiveType::TRIANGLES);
        st.set_color(Color {
            r: 1.0,
            g: 0.0,
            b: 0.0,
            a: 1.0,
        });

        for f in self.get_mesh_faces() {
            let f = [
                self.get_vertex_position(f[0]),
                self.get_vertex_position(f[1]),
                self.get_vertex_position(f[2]),
            ];

            let v0_to_v1 = f[1] - f[0];
            let v0_to_v2 = f[2] - f[0];

            let normal = v0_to_v1.cross(v0_to_v2);
            st.set_normal(normal);

            for v in f {
                st.add_vertex(v.into());
            }
        }

        st.commit().unwrap()
    }

    #[func]
    fn generate_wall_mesh(&self) -> Gd<ArrayMesh> {
        let mut st = SurfaceTool::new_gd();

        st.begin(PrimitiveType::TRIANGLES);

        for v in self.generate_wall_mesh_vertices(self.params.bind().wall_height) {
            st.add_vertex(v);
        }

        st.generate_normals();
        st.commit().unwrap()
    }

    #[func]
    fn get_height(&self, point: Vector2) -> f32 {
        self.triangulation
            .barycentric()
            .interpolate(
                |v| self.get_vertex_height(v),
                Point2 {
                    x: point.x,
                    y: point.y,
                },
            )
            .unwrap_or(0.0)
    }

    #[func]
    fn get_random_point(&self) -> Vector2 {
        let mut rng = RandomNumberGenerator::new_gd();

        Vector2::new(
            rng.randf_range(0.0, self.params.bind().size),
            rng.randf_range(0.0, self.params.bind().size),
        )
    }

    #[func]
    fn populate_ground(&self, mesh: Gd<Mesh>, basis: Basis, count: i32) -> Gd<MultiMesh> {
        let mut multimesh = MultiMesh::new_gd();
        multimesh.set_transform_format(TransformFormat::TRANSFORM_3D);
        multimesh.set_mesh(&mesh);
        multimesh.set_use_colors(true);
        multimesh.set_instance_count(count);
        multimesh.set_visible_instance_count(-1); // -1 draws all instances

        // TODO: parameterize
        let height_offset = 0.1;
        let colors = array![
            // yellow
            Color::from_u32_rgba(0xd79921ff, ColorChannelOrder::RGBA),
            // blue
            Color::from_u32_rgba(0x458588ff, ColorChannelOrder::RGBA),
            // red
            Color::from_u32_rgba(0xcc241dff, ColorChannelOrder::RGBA),
        ];

        for i in 0..count {
            let point = self.get_random_point();
            let position = Vector3::new(point.x, self.get_height(point) + height_offset, point.y);
            let transform = Transform3D::new(basis, position);
            let color = colors.pick_random().unwrap();

            multimesh.set_instance_transform(i, transform);
            multimesh.set_instance_color(i, color);
        }

        multimesh
    }

    #[func]
    fn get_random_vertex_with_distance(&self, distance: i32) -> Vector3 {
        let verts: Array<Vector3> = self
            .get_vertices_with_distance(distance as usize)
            .into_iter()
            .map(|v| v.into())
            .collect();

        verts.pick_random().unwrap()
    }

    #[func]
    fn get_peak_position(&self) -> Vector3 {
        let peak = self.get_peak();
        self.get_vertex_position(peak)
    }
}

impl Map {
    fn generate_poisson_points(size: f32, radius: f32) -> Vec<Vector2> {
        // we pad the poisson area with radius so that the boundary points
        // added later will be a reasonable distance from the poisson area
        Poisson2D::new()
            .with_dimensions([size - radius * 2.0, size - radius * 2.0], radius)
            .iter()
            .map(|[x, y]| Vector2::new(x + radius, y + radius))
            .collect()
    }

    fn generate_boundary_points(size: f32, radius: f32) -> Vec<Vector2> {
        // add points along bounding box as anchor points for the triangulation
        let mut boundary_points: Vec<Vector2> = vec![];

        boundary_points.push(Vector2::new(0.0, 0.0));
        boundary_points.push(Vector2::new(0.0, size));
        boundary_points.push(Vector2::new(size, 0.0));
        boundary_points.push(Vector2::new(size, size));

        let npoints_on_edge = (size / radius) as i32;
        for i in 1..npoints_on_edge {
            let i = i as f32;

            boundary_points.push(Vector2::new(i * radius, 0.0));
            boundary_points.push(Vector2::new(0.0, i * radius));
            boundary_points.push(Vector2::new(i * radius, size));
            boundary_points.push(Vector2::new(size, i * radius));
        }

        boundary_points
    }

    fn get_peak(&self) -> VertexHandle<MapVertex> {
        let midpoint = Point2::new(self.params.bind().size / 2.0, self.params.bind().size / 2.0);
        self.triangulation.nearest_neighbor(midpoint).unwrap()
    }

    fn assign_distances(&mut self) {
        let mut visited = HashSet::new();
        let mut deque = VecDeque::new();

        let start_v = self.get_peak().fix();

        deque.push_back(start_v);
        visited.insert(start_v);

        while let Some(cur_v) = deque.pop_front() {
            let next_verts: Vec<FixedVertexHandle> = self
                .triangulation
                .vertex(cur_v)
                .out_edges()
                .flat_map(|e| e.vertices().into_iter().filter(|v| v.fix() != cur_v))
                .map(|v| v.fix())
                .filter(|v| visited.insert(v.clone()))
                .collect();

            for v in next_verts {
                let cur_distance = self.triangulation.vertex(cur_v).data().distance_to_peak;

                let v_mut = self.triangulation.vertex_data_mut(v);
                v_mut.distance_to_peak = cur_distance + 1;

                deque.push_back(v);
            }
        }
    }

    fn get_height_step(&self) -> f32 {
        self.params.bind().height / self.params.bind().base_distance as f32
    }

    fn get_vertex_height(&self, vertex: VertexHandle<MapVertex>) -> f32 {
        // TODO: handle special case better to flatten peak
        let height = if vertex.data().distance_to_peak == 0 {
            self.params.bind().height - self.get_height_step() * 0.5
        } else {
            f32::max(
                0.0,
                self.params.bind().height
                    - vertex.data().distance_to_peak as f32 * self.get_height_step(),
            )
        };

        return height;
    }

    fn get_vertex_position(&self, vertex: VertexHandle<MapVertex>) -> Vector3 {
        Vector3 {
            x: vertex.data().position.x,
            y: self.get_vertex_height(vertex),
            z: vertex.data().position.y,
        }
    }

    fn get_mesh_faces(&self) -> Vec<[VertexHandle<MapVertex>; 3]> {
        self.triangulation
            .inner_faces()
            .map(|f| f.vertices())
            .collect()
    }

    fn get_vertices_with_distance(&self, distance: usize) -> Vec<Vector3> {
        self.triangulation
            .vertices()
            .filter(|v| v.data().distance_to_peak == distance)
            .map(|v| self.get_vertex_position(v))
            .collect()
    }

    fn get_wall_base_vertex_pairs(
        &self,
    ) -> Vec<(VertexHandle<MapVertex>, VertexHandle<MapVertex>)> {
        self.triangulation
            .undirected_edges()
            .filter(|e| {
                e.vertices()
                    .into_iter()
                    .all(|v| v.data().distance_to_peak as i32 == self.params.bind().wall_distance)
            })
            .map(|e| e.as_directed())
            .map(|e| (e.from(), e.to()))
            .collect()
    }

    fn generate_wall_mesh_vertices(&self, wall_height: f32) -> Vec<Vector3> {
        let pairs = self
            .get_wall_base_vertex_pairs()
            .into_iter()
            .map(|(v1, v2)| (self.get_vertex_position(v1), self.get_vertex_position(v2)));

        let mut verts: Vec<Vector3> = vec![];

        for base_pair in pairs {
            let top_pair = (
                Vector3::from(base_pair.0) + Vector3::UP * wall_height,
                Vector3::from(base_pair.1) + Vector3::UP * wall_height,
            );

            let b0_to_b1 = base_pair.1 - base_pair.0;
            let b0_to_t0 = top_pair.0 - base_pair.0;

            let cross = b0_to_b1.cross(b0_to_t0);
            let to_peak = Vector3::from(self.get_peak_position()) - base_pair.0;
            let dot = to_peak.dot(cross);

            if dot > 0.0 {
                // clockwise winding order

                // first face
                verts.push(top_pair.0);
                verts.push(base_pair.1);
                verts.push(base_pair.0);

                // second face
                verts.push(top_pair.0);
                verts.push(top_pair.1);
                verts.push(base_pair.1);
            } else {
                // counter clockwise

                // first face
                verts.push(top_pair.0);
                verts.push(base_pair.0);
                verts.push(base_pair.1);

                // second face
                verts.push(top_pair.0);
                verts.push(base_pair.1);
                verts.push(top_pair.1);
            }
        }

        verts
    }
}

#[derive(GodotClass)]
#[class(tool, base=Resource)]
struct MapParams {
    #[export]
    #[var(get, set = set_size)]
    size: f32,

    #[export]
    #[var(get, set = set_height)]
    height: f32,

    #[export]
    #[var(get, set = set_radius)]
    radius: f32,

    #[export]
    #[var(get, set = set_base_distance)]
    base_distance: i32,

    #[export]
    #[var(get, set = set_wall_distance)]
    wall_distance: i32,

    #[export]
    #[var(get, set = set_wall_height)]
    wall_height: f32,

    base: Base<Resource>,
}

#[godot_api]
impl IResource for MapParams {
    fn init(base: Base<Resource>) -> Self {
        Self {
            size: 500.0,
            height: 100.0,
            radius: 25.0,
            base_distance: 4,
            wall_distance: 6,
            wall_height: 25.0,
            base,
        }
    }
}

#[godot_api]
impl MapParams {
    #[func]
    pub fn set_size(&mut self, value: f32) {
        if value == self.size {
            return;
        }
        self.size = value;
        self.base_mut().emit_changed();
    }

    #[func]
    pub fn set_height(&mut self, value: f32) {
        if value == self.height {
            return;
        }
        self.height = value;
        self.base_mut().emit_changed();
    }

    #[func]
    pub fn set_radius(&mut self, value: f32) {
        if value == self.radius {
            return;
        }
        self.radius = value;
        self.base_mut().emit_changed();
    }

    #[func]
    pub fn set_base_distance(&mut self, value: i32) {
        if value == self.base_distance {
            return;
        }

        if value < 0 {
            return;
        }

        self.base_distance = value;
        self.base_mut().emit_changed();
    }

    #[func]
    pub fn set_wall_distance(&mut self, value: i32) {
        if value == self.wall_distance {
            return;
        }

        if value < 0 {
            return;
        }

        self.wall_distance = value;
        self.base_mut().emit_changed();
    }

    #[func]
    pub fn set_wall_height(&mut self, value: f32) {
        if value == self.wall_height {
            return;
        }

        if value < 0.0 {
            return;
        }

        self.wall_height = value;
        self.base_mut().emit_changed();
    }
}
