use crate::core::map::{Map as MapCore, Point3};
use godot::prelude::*;

#[derive(GodotClass)]
#[class(tool, base=Resource)]
struct Map {
    #[export]
    size: f32,

    map: MapCore,
}

#[godot_api]
impl IResource for Map {
    fn init(_base: Base<Resource>) -> Self {
        Self {
            size: 500.0,
            map: MapCore::new(500.0, 25.0, 20.0),
        }
    }
}

impl From<Point3> for Vector3 {
    fn from(p: Point3) -> Self {
        Vector3::new(p.x, p.y, p.z)
    }
}

#[godot_api]
impl Map {
    #[func]
    fn print_vertices(&self) {
        for v in self.map.get_vertices() {
            godot_print!("x: {}, y: {}, z: {}", v.x, v.y, v.z)
        }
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
