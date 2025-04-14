use godot::builtin::Vector2;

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

impl From<Point2D> for Vector2 {
    fn from(value: Point2D) -> Self {
        Self {
            x: value.x,
            y: value.y,
        }
    }
}
