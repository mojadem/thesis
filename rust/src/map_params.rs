use godot::prelude::*;

#[derive(GodotClass)]
#[class(tool, base=Resource)]
pub struct MapParams {
    #[export]
    pub size: f32,

    #[export]
    pub height: f32,

    #[export]
    pub radius: f32,

    #[export]
    pub base_distance: i32,

    #[export]
    pub wall_distance: i32,

    #[export]
    pub wall_height: f32,

    #[export]
    pub flower_density: f32,

    #[export]
    pub spawn_density: f32,

    #[export]
    pub noise_scale: f32,
}

#[godot_api]
impl IResource for MapParams {
    fn init(_: Base<Resource>) -> Self {
        Self {
            size: 500.0,
            height: 100.0,
            radius: 25.0,
            base_distance: 4,
            wall_distance: 6,
            wall_height: 25.0,
            flower_density: 20.0,
            spawn_density: 1.0,
            noise_scale: 5.0,
        }
    }
}
