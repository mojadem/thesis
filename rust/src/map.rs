use crate::core::map as map_core;
use crate::core::map::{Map as MapCore, MapParams as MapParamsCore};
use godot::classes::mesh::PrimitiveType;
use godot::classes::multi_mesh::TransformFormat;
use godot::classes::{ArrayMesh, Mesh, MultiMesh, RandomNumberGenerator, SurfaceTool};
use godot::{obj::WithBaseField, prelude::*};

#[derive(GodotClass)]
#[class(tool, base=Node3D)]
struct Map {
    map: MapCore,
    base: Base<Node3D>,
}

#[godot_api]
impl INode3D for Map {
    fn init(base: Base<Node3D>) -> Self {
        let params = MapParams::new_gd();
        let map = MapCore::new(params.clone().into());

        Self { map, base }
    }
}

#[godot_api]
impl Map {
    #[func]
    fn regenerate_map(&mut self, params: Gd<MapParams>) {
        self.map = MapCore::new(params.into())
    }

    #[func]
    fn get_map_origin(&self) -> Vector3 {
        Vector3::new(
            -self.map.params.size / 2.0,
            0.0,
            -self.map.params.size / 2.0,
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

        for f in self.map.get_mesh_faces() {
            let v0_to_v1 = Vector3::from(f[1]) - Vector3::from(f[0]);
            let v0_to_v2 = Vector3::from(f[2]) - Vector3::from(f[0]);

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

        for v in self.get_wall_mesh_vertices() {
            st.add_vertex(v);
        }

        st.generate_normals();
        st.commit().unwrap()
    }

    #[func]
    fn get_height(&self, point: Vector2) -> f32 {
        self.map.get_height(point.into())
    }

    #[func]
    fn get_random_point(&self) -> Vector2 {
        let mut rng = RandomNumberGenerator::new_gd();

        Vector2::new(
            rng.randf_range(0.0, self.map.params.size),
            rng.randf_range(0.0, self.map.params.size),
        )
    }

    #[func]
    fn populate_ground(&self, mesh: Gd<Mesh>, count: i32) -> Gd<MultiMesh> {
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
            let transform = Transform3D::new(self.base().get_basis(), position);
            let color = colors.pick_random().unwrap();

            multimesh.set_instance_transform(i, transform);
            multimesh.set_instance_color(i, color);
        }

        multimesh
    }

    #[func]
    fn get_random_vertex_with_distance(&self, distance: i32) -> Vector3 {
        let verts: Array<Vector3> = self
            .map
            .get_vertices_with_distance(distance as usize)
            .into_iter()
            .map(|v| v.into())
            .collect();

        verts.pick_random().unwrap()
    }

    #[func]
    fn get_peak_position(&self) -> Vector3 {
        self.map.get_peak_position().into()
    }
}

impl Map {
    fn get_wall_mesh_vertices(&self) -> Vec<Vector3> {
        let pairs = self
            .map
            .get_wall_base_vertex_pairs()
            .into_iter()
            .map(|(vec1, vec2)| (Vector3::from(vec1), Vector3::from(vec2)));

        let mut verts: Vec<Vector3> = vec![];

        for base_pair in pairs {
            let top_pair = (
                Vector3::from(base_pair.0) + Vector3::UP * self.map.params.wall_height,
                Vector3::from(base_pair.1) + Vector3::UP * self.map.params.wall_height,
            );

            let b0_to_b1 = base_pair.1 - base_pair.0;
            let b0_to_t0 = top_pair.0 - base_pair.0;

            let cross = b0_to_b1.cross(b0_to_t0);
            let to_peak = Vector3::from(self.map.get_peak_position()) - base_pair.0;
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
pub struct MapParams {
    #[export]
    #[var(get, set = set_size)]
    pub size: f32,

    #[export]
    #[var(get, set = set_height)]
    pub height: f32,

    #[export]
    #[var(get, set = set_radius)]
    pub radius: f32,

    #[export]
    #[var(get, set = set_base_distance)]
    pub base_distance: i32,

    #[export]
    #[var(get, set = set_jitter)]
    pub jitter: f32,

    #[export]
    #[var(get, set = set_wall_distance)]
    pub wall_distance: i32,

    #[export]
    #[var(get, set = set_wall_height)]
    pub wall_height: f32,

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
            jitter: 5.0,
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
    pub fn set_jitter(&mut self, value: f32) {
        if value == self.jitter {
            return;
        }

        if value < 0.0 {
            return;
        }

        self.jitter = value;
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

impl From<Vector2> for map_core::Point2 {
    fn from(v: Vector2) -> Self {
        map_core::Point2 { x: v.x, y: v.y }
    }
}

impl From<Vector3> for map_core::Point3 {
    fn from(v: Vector3) -> Self {
        map_core::Point3 {
            x: v.x,
            y: v.y,
            z: v.z,
        }
    }
}

impl From<map_core::Point2> for Vector2 {
    fn from(v: map_core::Point2) -> Self {
        Vector2 { x: v.x, y: v.y }
    }
}

impl From<map_core::Point3> for Vector3 {
    fn from(v: map_core::Point3) -> Self {
        Vector3 {
            x: v.x,
            y: v.y,
            z: v.z,
        }
    }
}

impl From<Gd<MapParams>> for MapParamsCore {
    fn from(value: Gd<MapParams>) -> Self {
        Self {
            size: value.bind().size,
            height: value.bind().height,
            radius: value.bind().radius,
            base_distance: value.bind().base_distance as usize,
            jitter: value.bind().jitter,
            wall_distance: value.bind().wall_distance as usize,
            wall_height: value.bind().wall_height,
        }
    }
}
