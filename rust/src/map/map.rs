use std::cell::OnceCell;

use godot::classes::mesh::PrimitiveType;
use godot::classes::multi_mesh::TransformFormat;
use godot::classes::{
    ArrayMesh, FastNoiseLite, Mesh, MultiMesh, RandomNumberGenerator, SurfaceTool,
};
use godot::prelude::*;
use spade::handles::VertexHandle;
use spade::{DelaunayTriangulation, FloatTriangulation, Point2, Triangulation};

use crate::spawn::{PointOccupant, SpawnPoints};

use super::params::MapParams;
use super::utils;
use super::vertex::MapVertex;

#[derive(GodotClass)]
#[class(tool, base=Node3D)]
struct Map {
    params: Gd<MapParams>,
    triangulation: OnceCell<DelaunayTriangulation<MapVertex>>,
    spawn_points: OnceCell<SpawnPoints>,
    noise: Option<Gd<FastNoiseLite>>,
    use_heightmap: bool,
    base: Base<Node3D>,
}

#[godot_api]
impl INode3D for Map {
    fn init(base: Base<Node3D>) -> Self {
        let params = MapParams::new_gd();

        Self {
            params,
            base,
            noise: None,
            use_heightmap: false,
            triangulation: OnceCell::new(),
            spawn_points: OnceCell::new(),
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
    fn set_noise(&mut self, noise: Gd<FastNoiseLite>) {
        self.noise = Some(noise)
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
    fn get_height(&self, point: Vector2) -> f32 {
        self.get_triangulation()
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
    fn get_triangulation(&self) -> &DelaunayTriangulation<MapVertex> {
        self.triangulation.get_or_init(|| {
            utils::generate_triangulation(self.params.bind().size, self.params.bind().radius)
        })
    }

    fn get_spawn_points(&self) -> &SpawnPoints {
        self.spawn_points.get_or_init(|| {
            SpawnPoints::from_points(
                utils::generate_poisson_points(
                    self.params.bind().size,
                    1.0 / self.params.bind().tree_density,
                ),
                PointOccupant::Empty,
            )
        })
    }

    fn get_peak(&self) -> VertexHandle<MapVertex> {
        let midpoint = Point2::new(self.params.bind().size / 2.0, self.params.bind().size / 2.0);
        self.get_triangulation().nearest_neighbor(midpoint).unwrap()
    }

    fn get_height_step(&self) -> f32 {
        self.params.bind().height / self.params.bind().base_distance as f32
    }

    fn get_vertex_height(&self, vertex: VertexHandle<MapVertex>) -> f32 {
        let mut height = if self.use_heightmap {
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
        self.get_triangulation()
            .inner_faces()
            .map(|f| f.vertices())
            .collect()
    }

    fn get_vertices_with_distance(&self, distance: usize) -> Vec<Vector3> {
        self.get_triangulation()
            .vertices()
            .filter(|v| v.data().distance_to_peak == distance)
            .map(|v| self.get_vertex_position(v))
            .collect()
    }

    fn get_vertex_pairs_with_distance(
        &self,
        distance: usize,
    ) -> Vec<(VertexHandle<MapVertex>, VertexHandle<MapVertex>)> {
        self.get_triangulation()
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
}
