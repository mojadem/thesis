mod params;
mod triangulation;
mod utils;

use std::cell::OnceCell;
use std::f32::consts::PI;

use godot::classes::mesh::PrimitiveType;
use godot::classes::multi_mesh::TransformFormat;
use godot::classes::{
    ArrayMesh, FastNoiseLite, Mesh, MultiMesh, RandomNumberGenerator, SurfaceTool,
};
use godot::global::deg_to_rad;
use godot::prelude::*;
use rand::seq::IteratorRandom;
use spade::handles::{FixedFaceHandle, InnerTag, VertexHandle};
use spade::PositionInTriangulation::{OnEdge, OnFace, OnVertex};
use spade::{FloatTriangulation, Point2, Triangulation};
use triangulation::{MapTriangulation, MapVertex};

use crate::common::Point2D;
use crate::spawn::{PointOccupant, SpawnPoints};
use params::MapParams;

#[derive(GodotClass)]
#[class(tool, base=Node3D)]
struct Map {
    params: Gd<MapParams>,
    triangulation: OnceCell<MapTriangulation>,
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
    fn set_params(&mut self, params: Gd<MapParams>) {
        self.params = params;
    }

    #[func]
    fn set_noise(&mut self, noise: Gd<FastNoiseLite>) {
        self.noise = Some(noise)
    }

    #[func]
    fn clear_geometry(&mut self) {
        let _ = self.triangulation.take();
        let _ = self.spawn_points.take();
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
    fn get_point_position(&self, point: Vector2) -> Vector3 {
        Vector3 {
            x: point.x,
            y: self.get_height(point),
            z: point.y,
        }
    }

    #[func]
    fn get_peak_position(&self) -> Vector3 {
        let peak = self.get_peak();
        self.get_vertex_position(peak)
    }

    #[func]
    fn get_random_vertex_with_distance(&self, distance: i32) -> Vector3 {
        let verts: Array<Vector3> = self
            .get_vertices_with_distance(distance as usize)
            .into_iter()
            .collect();

        verts.pick_random().unwrap()
    }

    #[func]
    fn get_random_point(&self) -> Vector3 {
        let mut rng = RandomNumberGenerator::new_gd();

        let vec2 = Vector2::new(
            rng.randf_range(0.0, self.params.bind().size),
            rng.randf_range(0.0, self.params.bind().size),
        );

        self.get_point_position(vec2)
    }

    #[func]
    fn get_nearest_tree(&self, position: Vector3) -> Vector3 {
        let point = self
            .get_spawn_points()
            .nearest_point_with_occupancy(&position.into(), PointOccupant::Tree);

        self.get_point_position(point.into())
    }

    #[func]
    fn get_nearest_empty_spawn_point(&self, position: Vector3) -> Vector3 {
        let point = self
            .get_spawn_points()
            .nearest_point_with_occupancy(&position.into(), PointOccupant::Empty);

        self.get_point_position(point.into())
    }

    #[func]
    fn generate_ground_mesh(&mut self, use_heightmap: bool) -> Gd<ArrayMesh> {
        self.use_heightmap = use_heightmap;

        let mut st = SurfaceTool::new_gd();

        st.begin(PrimitiveType::TRIANGLES);
        st.set_color(Color {
            r: 1.0,
            g: 0.0,
            b: 0.0,
            a: 1.0,
        });

        for face in self.get_triangulation().inner_faces() {
            let normal = self.get_face_normal(face.fix());
            st.set_normal(normal);

            for v in self.get_face_vertices(face.fix()) {
                st.add_vertex(v);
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

        let positions = (0..self.params.bind().flower_count)
            .map(|_| {
                let mut p = self.get_random_point();

                while !self.is_spawn_point_valid(p.into()) {
                    p = self.get_random_point();
                }

                p.y += 0.2; // add small height offset
                p
            })
            .collect();

        Self::initialize_multimesh_instances(
            &mut multimesh,
            positions,
            self.base().get_basis(),
            self.params.bind().get_multimesh_scale_variation(),
            self.params.bind().get_multimesh_tilt_variation(),
        );

        // r, g, or b is encoded in the vertex data for each flower and the
        // color is assigned in a vertex shader (flower.gdshader)
        let colors = array![
            Color::from_rgb(1.0, 0.0, 0.0),
            Color::from_rgb(0.0, 1.0, 0.0),
            Color::from_rgb(0.0, 0.0, 1.0),
        ];

        for i in 0..multimesh.get_instance_count() {
            let color = colors.pick_random().unwrap();
            multimesh.set_instance_color(i, color);
        }

        multimesh
    }

    #[func]
    fn generate_tree_multimesh(&mut self, tree_mesh: Gd<Mesh>) -> Gd<MultiMesh> {
        self.mark_invalid_spawn_points();

        let mut multimesh = Self::initialize_multimesh(tree_mesh);

        let spawn_points: Vec<Point2D> = self
            .get_spawn_points()
            .iter()
            .filter(|sp| sp.occupant == PointOccupant::Empty)
            .map(|sp| sp.position)
            .collect();

        let count = spawn_points.len() as f32 * self.params.bind().get_tree_fill_percentage();
        // TODO: extract rng to struct field
        let mut rng = rand::rng();
        let spawn_points = spawn_points
            .into_iter()
            .choose_multiple(&mut rng, count.floor() as usize);

        for p in &spawn_points {
            self.get_mut_spawn_points()
                .update_point_occupancy(p, PointOccupant::Tree);
        }

        Self::initialize_multimesh_instances(
            &mut multimesh,
            spawn_points
                .into_iter()
                .map(|p| self.get_point_position(p.into()))
                .collect(),
            self.base().get_basis(),
            self.params.bind().get_multimesh_scale_variation(),
            self.params.bind().get_multimesh_tilt_variation(),
        );

        for i in 0..multimesh.get_instance_count() {
            let color_variation = self.params.bind().get_tree_color_variation();
            let color_shift = rand::random_range(-color_variation..color_variation);
            // encode color shift in vertex color alpha channel normalized at .5 to avoid negatives
            let color = Color::from_rgba(0.0, 0.0, 0.0, color_shift + 0.5);

            multimesh.set_instance_color(i, color);
        }

        multimesh
    }
}

impl Map {
    fn get_triangulation(&self) -> &MapTriangulation {
        self.triangulation.get_or_init(|| {
            triangulation::generate_triangulation(
                self.params.bind().size,
                self.params.bind().radius,
            )
        })
    }

    fn get_spawn_points(&self) -> &SpawnPoints {
        self.spawn_points.get_or_init(|| {
            SpawnPoints::from_points(
                utils::generate_poisson_points(
                    self.params.bind().size,
                    self.params.bind().spawn_radius,
                ),
                PointOccupant::Empty,
            )
        })
    }

    fn get_mut_spawn_points(&mut self) -> &mut SpawnPoints {
        let _ = self.get_spawn_points();
        self.spawn_points.get_mut().unwrap()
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

        // flatten peak
        if height == self.params.bind().height {
            height -= self.get_height_step() / 2.0;
        }

        if let Some(noise) = &self.noise {
            let global_pos = self.base().get_global_position();
            let noise_pos = Vector2 {
                x: global_pos.x + vertex.position().x,
                y: global_pos.z + vertex.position().y,
            };

            height += noise.get_noise_2d(noise_pos.x, noise_pos.y) * self.params.bind().noise_scale;
        }

        height
    }

    fn get_vertex_position(&self, vertex: VertexHandle<MapVertex>) -> Vector3 {
        self.get_point_position(vertex.data().position.into())
    }

    fn get_face_vertices(&self, handle: FixedFaceHandle<InnerTag>) -> [Vector3; 3] {
        self.get_triangulation()
            .face(handle)
            .vertices()
            .map(|v| self.get_vertex_position(v))
    }

    fn get_face_normal(&self, handle: FixedFaceHandle<InnerTag>) -> Vector3 {
        let vertices = self.get_face_vertices(handle);
        let v0_to_v1 = vertices[1] - vertices[0];
        let v0_to_v2 = vertices[2] - vertices[0];

        let mut normal = v0_to_v1.cross(v0_to_v2);

        if normal.dot(Vector3::UP) < 0.0 {
            normal = -normal;
        }

        normal.normalized()
    }

    fn is_face_flat(&self, handle: FixedFaceHandle<InnerTag>) -> bool {
        let normal = self.get_face_normal(handle);
        let dot = normal.dot(Vector3::UP);

        dot > f32::cos(PI / 4.0)
    }

    fn is_spawn_point_valid(&self, point: Point2D) -> bool {
        match self.get_triangulation().locate(Point2 {
            x: point.x,
            y: point.y,
        }) {
            OnVertex(_) | OnEdge(_) => true,
            OnFace(handle) => self.is_face_flat(handle),
            _ => unreachable!(),
        }
    }

    fn mark_invalid_spawn_points(&mut self) {
        let points: Vec<Point2D> = self
            .get_spawn_points()
            .iter()
            .map(|sp| sp.position)
            .collect();

        for point in points {
            if !self.is_spawn_point_valid(point) {
                self.get_mut_spawn_points()
                    .update_point_occupancy(&point, PointOccupant::Invalid);
            }
        }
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
                base_pair.0 + Vector3::UP * height,
                base_pair.1 + Vector3::UP * height,
            );

            let b0_to_b1 = base_pair.1 - base_pair.0;
            let b0_to_t0 = top_pair.0 - base_pair.0;

            let cross = b0_to_b1.cross(b0_to_t0);
            let to_peak = self.get_peak_position() - base_pair.0;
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
        multimesh.set_use_colors(true);

        multimesh
    }

    fn initialize_multimesh_instances(
        multimesh: &mut Gd<MultiMesh>,
        positions: Vec<Vector3>,
        basis: Basis,
        scale_variation: f32,
        tilt_variation: f32,
    ) {
        multimesh.set_instance_count(positions.len() as i32);
        // TODO: optimize
        multimesh.set_visible_instance_count(-1); // -1 draws all instances

        for (i, position) in positions.into_iter().enumerate() {
            let scale = rand::random_range(-scale_variation..scale_variation);
            let scale_vec = Vector3::ONE * (1.0 + scale);

            let tilt = rand::random_range(0.0..tilt_variation);
            let rotation = rand::random_range(0.0..(2.0 * PI));

            let transform = Transform3D::new(basis, position)
                .scaled_local(scale_vec)
                .rotated_local(Vector3::UP, rotation)
                .rotated_local(Vector3::RIGHT, deg_to_rad(tilt.into()) as f32);

            multimesh.set_instance_transform(i as i32, transform);
        }
    }
}
