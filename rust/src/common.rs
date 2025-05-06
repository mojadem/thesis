use godot::builtin::{Vector2, Vector3};

#[derive(Copy, Clone, PartialEq, Debug)]
pub struct Point2D {
    pub x: f32,
    pub y: f32,
}

impl From<Vector2> for Point2D {
    fn from(value: Vector2) -> Self {
        Self {
            x: value.x,
            y: value.y,
        }
    }
}

impl From<Vector3> for Point2D {
    fn from(value: Vector3) -> Self {
        Self {
            x: value.x,
            y: value.z,
        }
    }
}

impl From<Point2D> for Vector2 {
    fn from(value: Point2D) -> Self {
        Self {
            x: value.x,
            y: value.y,
        }
    }
}

pub type AudioSamples = Vec<f32>;
