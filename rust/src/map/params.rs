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
    pub flower_count: i32,

    #[export]
    pub spawn_radius: f32,

    #[export]
    pub tree_fill_percentage: f32,

    #[export]
    pub tree_color_variation: f32,

    #[export]
    pub multimesh_scale_variation: f32,

    #[export]
    pub multimesh_tilt_variation: f32,

    #[export]
    pub noise_scale: f32,
}

#[godot_api]
impl IResource for MapParams {
    fn init(_: Base<Resource>) -> Self {
        Self {
            size: 1500.0,
            height: 250.0,
            radius: 25.0,
            base_distance: 10,
            wall_distance: 20,
            wall_height: 100.0,
            flower_count: 50000,
            spawn_radius: 15.0,
            tree_fill_percentage: 0.7,
            tree_color_variation: 0.05,
            multimesh_scale_variation: 0.2,
            multimesh_tilt_variation: 5.0,
            noise_scale: 30.0,
        }
    }
}
