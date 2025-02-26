use crate::core::map::{Map as MapCore, Point3};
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
            map: MapCore::new(
                params.bind().size,
                params.bind().radius,
                params.bind().height,
                params.bind().base_distance as usize,
            ),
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
}

impl From<Point3> for Vector3 {
    fn from(p: Point3) -> Self {
        Vector3::new(p.x, p.y, p.z)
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

    base: Base<Resource>,
}

#[godot_api]
impl IResource for MapParams {
    fn init(base: Base<Resource>) -> Self {
        Self {
            size: 500.0,
            height: 100.0,
            radius: 25.0,
            base_distance: 5,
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
}
