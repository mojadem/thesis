use fast_poisson::Poisson2D;

use crate::common::Point2D;

pub fn generate_poisson_points(size: f32, radius: f32) -> Vec<Point2D> {
    Poisson2D::new()
        .with_dimensions([size, size], radius)
        .iter()
        .map(|[x, y]| Point2D { x, y })
        .collect()
}
