use spade::{HasPosition, Point2};

use crate::common::Point2D;

#[derive(Clone, Debug)]
pub struct MapVertex {
    pub position: Point2D,
    pub distance_to_peak: usize,
}

impl HasPosition for MapVertex {
    type Scalar = f32;

    fn position(&self) -> Point2<Self::Scalar> {
        Point2 {
            x: self.position.x,
            y: self.position.y,
        }
    }
}
