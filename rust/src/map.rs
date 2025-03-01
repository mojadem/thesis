use crate::core::map as map_core;
use crate::core::map::{Map as MapCore, MapParams as MapParamsCore};
use godot::classes::multi_mesh::TransformFormat;
use godot::classes::{Mesh, MultiMesh, RandomNumberGenerator};
use godot::{obj::WithBaseField, prelude::*};

#[derive(GodotClass)]
#[class(no_init, tool)]
struct Map {
    map: MapCore,
}

#[godot_api]
impl Map {
    #[func]
    fn create(params: Gd<MapParams>) -> Gd<Self> {
        Gd::from_object(Self {
            map: MapCore::new(params.into()),
        })
    }

    #[func]
    fn get_mesh_vertices(&self) -> PackedVector3Array {
        self.map
            .get_mesh_vertices()
            .into_iter()
            .map(|v| v.into())
            .collect()
    }

    #[func]
    fn get_wall_mesh_vertices(&self) -> PackedVector3Array {
        let pairs = self
            .map
            .get_wall_base_vertex_pairs()
            .into_iter()
            .map(|(vec1, vec2)| (Vector3::from(vec1), Vector3::from(vec2)));

        let mut verts = PackedVector3Array::new();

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
    fn populate_ground(&self, mesh: Gd<Mesh>, count: i32, basis: Basis) -> Gd<MultiMesh> {
        let mut multimesh = MultiMesh::new_gd();
        multimesh.set_transform_format(TransformFormat::TRANSFORM_3D);
        multimesh.set_mesh(&mesh);
        multimesh.set_instance_count(count);
        multimesh.set_visible_instance_count(-1); // -1 draws all instances

        // TODO: parameterize
        let height_offset = 0.1;

        for i in 0..count {
            let point = self.get_random_point();
            let instance_pos =
                Vector3::new(point.x, self.get_height(point) + height_offset, point.y);
            multimesh.set_instance_transform(i, Transform3D::new(basis, instance_pos));
        }

        multimesh
    }

    #[func]
    fn get_random_point_with_distance(&self, distance: i32) -> Vector3 {
        let verts: Array<Vector3> = self
            .map
            .get_vertices_with_distance(distance as usize)
            .into_iter()
            .map(|v| v.into())
            .collect();

        verts.pick_random().unwrap()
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
