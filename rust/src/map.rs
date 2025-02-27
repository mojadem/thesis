use crate::core::map as map_core;
use crate::core::map::{Map as MapCore, MapParams as MapParamsCore};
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
    fn get_height(&self, point: Vector2) -> f32 {
        self.map.get_height(point.into())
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
            jitter: 5.0,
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
}

impl From<Vector2> for map_core::Vector2 {
    fn from(v: Vector2) -> Self {
        map_core::Vector2 { x: v.x, y: v.y }
    }
}

impl From<Vector3> for map_core::Vector3 {
    fn from(v: Vector3) -> Self {
        map_core::Vector3 {
            x: v.x,
            y: v.y,
            z: v.z,
        }
    }
}

impl From<map_core::Vector2> for Vector2 {
    fn from(v: map_core::Vector2) -> Self {
        Vector2 { x: v.x, y: v.y }
    }
}

impl From<map_core::Vector3> for Vector3 {
    fn from(v: map_core::Vector3) -> Self {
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
        }
    }
}
