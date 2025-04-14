use std::collections::{HashSet, VecDeque};

use fast_poisson::Poisson2D;
use godot::classes::mesh::PrimitiveType;
use godot::classes::multi_mesh::TransformFormat;
use godot::classes::{
    ArrayMesh, FastNoiseLite, Mesh, MultiMesh, RandomNumberGenerator, SurfaceTool,
};
use godot::prelude::*;
use rand::seq::IteratorRandom;
use spade::handles::{FixedVertexHandle, VertexHandle};
use spade::{DelaunayTriangulation, FloatTriangulation, HasPosition, Point2, Triangulation};

use crate::common::Point2D;
use crate::map_params::MapParams;
use crate::spawn::{PointOccupant, SpawnPoints};

#[derive(Clone, Debug)]
struct MapVertex {
    position: Point2D,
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
#[class(tool, base=Node3D)]
struct Map {
    triangulation: DelaunayTriangulation<MapVertex>,
    params: Gd<MapParams>,
    noise: Option<Gd<FastNoiseLite>>,
    is_heightmap_assigned: bool,
    spawn_points: SpawnPoints,
    base: Base<Node3D>,
}

#[godot_api]
impl INode3D for Map {
    fn init(base: Base<Node3D>) -> Self {
        let params = MapParams::new_gd();
        let triangulation = Self::generate_triangulation(params.bind().size, params.bind().radius);
        let spawn_points = SpawnPoints::from_points(
            Self::generate_poisson_points(params.bind().size, 1.0 / params.bind().spawn_density)
                .into_iter()
                .map(|v| v.into())
                .collect(),
            PointOccupant::Empty,
        );

        Self {
            triangulation,
            params,
            noise: None,
            is_heightmap_assigned: false,
            spawn_points,
            base,
        }
    }
}

#[godot_api]
impl Map {
    #[func]
    fn update_params(&mut self, params: Gd<MapParams>) {
        self.params = params;
    }

    #[func]
    fn regenerate_triangulation(&mut self) {
        self.triangulation =
            Self::generate_triangulation(self.params.bind().size, self.params.bind().radius);
        self.is_heightmap_assigned = false;
    }

    #[func]
    fn set_noise(&mut self, noise: Gd<FastNoiseLite>) {
        self.noise = Some(noise)
    }

    #[func]
    fn assign_heightmap(&mut self) {
        let midpoint = self.get_peak().fix();
        Self::assign_distances(&mut self.triangulation, midpoint);
        self.is_heightmap_assigned = true;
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

        for v in self.generate_wall_mesh_vertices(
            self.params.bind().wall_distance as usize,
            self.params.bind().wall_height,
        ) {
            st.add_vertex(v);
        }

        st.generate_normals();
        st.commit().unwrap()
    }

    #[func]
    fn generate_flower_multimesh(&self, flower_mesh: Gd<Mesh>) -> Gd<MultiMesh> {
        let mut multimesh = Self::initialize_multimesh(flower_mesh);
        multimesh.set_use_colors(true);

        let positions = Self::generate_poisson_points(
            self.params.bind().size,
            1.0 / self.params.bind().flower_density,
        )
        .into_iter()
        .map(|p| {
            let height = self.get_height(p.into()) + 0.1; // offset height
            Vector3::new(p.x, height, p.y)
        })
        .collect();

        Self::initialize_multimesh_instances(&mut multimesh, positions, self.base().get_basis());

        // TODO: parameterize
        let colors = array![
            // yellow
            Color::from_u32_rgba(0xd79921ff, ColorChannelOrder::RGBA),
            // blue
            Color::from_u32_rgba(0x458588ff, ColorChannelOrder::RGBA),
            // red
            Color::from_u32_rgba(0xcc241dff, ColorChannelOrder::RGBA),
        ];

        for i in 0..multimesh.get_instance_count() {
            let color = colors.pick_random().unwrap();
            multimesh.set_instance_color(i, color);
        }

        multimesh
    }

    #[func]
    fn generate_tree_multimesh(&mut self, tree_mesh: Gd<Mesh>) -> Gd<MultiMesh> {
        let mut multimesh = Self::initialize_multimesh(tree_mesh);

        let mut rng = rand::rng();

        // TODO: parameterize tree fill percentage
        let spawn_points = self.spawn_points.get_points();
        let count = (spawn_points.len() as f32 * 0.8).floor() as usize;
        let tree_spawn_points: Vec<Point2D> = self
            .spawn_points
            .get_points()
            .into_iter()
            .choose_multiple(&mut rng, count);

        for p in &tree_spawn_points {
            self.spawn_points
                .update_point_occupancy(p, PointOccupant::Tree);
        }

        Self::initialize_multimesh_instances(
            &mut multimesh,
            tree_spawn_points
                .into_iter()
                .map(|p| {
                    let height = self.get_height(p.clone().into());
                    Vector3::new(p.x, height, p.y)
                })
                .collect(),
            self.base().get_basis(),
        );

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

    #[func]
    fn get_random_point(&self) -> Vector2 {
        let mut rng = RandomNumberGenerator::new_gd();

        Vector2::new(
            rng.randf_range(0.0, self.params.bind().size),
            rng.randf_range(0.0, self.params.bind().size),
        )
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
}

impl Map {
    fn generate_triangulation(size: f32, radius: f32) -> DelaunayTriangulation<MapVertex> {
        // we pad the poisson area with radius so that the boundary points
        // added later will be a reasonable distance from the poisson area
        let poisson_size = size - radius * 2.0;
        let poisson_points = Map::generate_poisson_points(poisson_size, radius)
            .into_iter()
            .map(|v| Point2D {
                x: v.x + radius,
                y: v.y + radius,
            })
            .collect();

        let boundary_points = Map::generate_boundary_points(size, radius);

        let points = [boundary_points, poisson_points]
            .concat()
            .into_iter()
            .map(|p| MapVertex {
                position: p,
                distance_to_peak: 0, // assigned later
            })
            .collect();

        let triangulation = DelaunayTriangulation::<MapVertex>::bulk_load_stable(points).unwrap();

        triangulation
    }

    fn generate_poisson_points(size: f32, radius: f32) -> Vec<Point2D> {
        Poisson2D::new()
            .with_dimensions([size, size], radius)
            .iter()
            .map(|[x, y]| Point2D { x, y })
            .collect()
    }

    fn generate_boundary_points(size: f32, radius: f32) -> Vec<Point2D> {
        // add points along bounding box as anchor points for the triangulation
        let mut boundary_points = vec![
            Point2D { x: 0.0, y: 0.0 },
            Point2D { x: 0.0, y: size },
            Point2D { x: size, y: 0.0 },
            Point2D { x: size, y: size },
        ];

        let npoints_on_edge = (size / radius) as i32;
        for i in 1..npoints_on_edge {
            let i = i as f32;

            boundary_points.push(Point2D {
                x: i * radius,
                y: 0.0,
            });
            boundary_points.push(Point2D {
                x: 0.0,
                y: i * radius,
            });
            boundary_points.push(Point2D {
                x: i * radius,
                y: size,
            });
            boundary_points.push(Point2D {
                x: size,
                y: i * radius,
            });
        }

        boundary_points
    }

    fn assign_distances(
        triangulation: &mut DelaunayTriangulation<MapVertex>,
        start_vertex: FixedVertexHandle,
    ) {
        let mut visited = HashSet::new();
        let mut deque = VecDeque::new();

        deque.push_back(start_vertex);
        visited.insert(start_vertex);

        while let Some(cur_v) = deque.pop_front() {
            let next_verts: Vec<FixedVertexHandle> = triangulation
                .vertex(cur_v)
                .out_edges()
                .flat_map(|e| e.vertices().into_iter().filter(|v| v.fix() != cur_v))
                .map(|v| v.fix())
                .filter(|v| visited.insert(v.clone()))
                .collect();

            for v in next_verts {
                let cur_distance = triangulation.vertex(cur_v).data().distance_to_peak;

                let v_mut = triangulation.vertex_data_mut(v);
                v_mut.distance_to_peak = cur_distance + 1;

                deque.push_back(v);
            }
        }
    }

    fn get_peak(&self) -> VertexHandle<MapVertex> {
        let midpoint = Point2::new(self.params.bind().size / 2.0, self.params.bind().size / 2.0);
        self.triangulation.nearest_neighbor(midpoint).unwrap()
    }

    fn get_height_step(&self) -> f32 {
        self.params.bind().height / self.params.bind().base_distance as f32
    }

    fn get_vertex_height(&self, vertex: VertexHandle<MapVertex>) -> f32 {
        let mut height = if self.is_heightmap_assigned {
            f32::max(
                0.0,
                self.params.bind().height
                    - (vertex.data().distance_to_peak as f32 * self.get_height_step()),
            )
        } else {
            0.0
        };

        if let Some(noise) = &self.noise {
            let global_pos = self.base().get_global_position();
            let noise_pos = Vector2 {
                x: global_pos.x + vertex.position().x,
                y: global_pos.z + vertex.position().y,
            };

            height += noise.get_noise_2d(noise_pos.x, noise_pos.y) * self.params.bind().noise_scale;
        }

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

    fn get_vertex_pairs_with_distance(
        &self,
        distance: usize,
    ) -> Vec<(VertexHandle<MapVertex>, VertexHandle<MapVertex>)> {
        self.triangulation
            .undirected_edges()
            .filter(|e| {
                e.vertices()
                    .into_iter()
                    .all(|v| v.data().distance_to_peak == distance)
            })
            .map(|e| e.as_directed())
            .map(|e| (e.from(), e.to()))
            .collect()
    }

    fn generate_wall_mesh_vertices(&self, distance: usize, height: f32) -> Vec<Vector3> {
        let pairs = self
            .get_vertex_pairs_with_distance(distance)
            .into_iter()
            .map(|(v1, v2)| (self.get_vertex_position(v1), self.get_vertex_position(v2)));

        let mut verts: Vec<Vector3> = vec![];

        for base_pair in pairs {
            let top_pair = (
                Vector3::from(base_pair.0) + Vector3::UP * height,
                Vector3::from(base_pair.1) + Vector3::UP * height,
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

    fn initialize_multimesh(mesh: Gd<Mesh>) -> Gd<MultiMesh> {
        let mut multimesh = MultiMesh::new_gd();
        multimesh.set_transform_format(TransformFormat::TRANSFORM_3D);
        multimesh.set_mesh(&mesh);

        multimesh
    }

    fn initialize_multimesh_instances(
        multimesh: &mut Gd<MultiMesh>,
        positions: Vec<Vector3>,
        basis: Basis,
    ) {
        multimesh.set_instance_count(positions.len() as i32);
        // TODO: optimize
        multimesh.set_visible_instance_count(-1); // -1 draws all instances

        for (i, position) in positions.into_iter().enumerate() {
            let transform = Transform3D::new(basis, position);
            multimesh.set_instance_transform(i as i32, transform);
        }
    }
}
