use rstar::{iterators::RTreeIterator, Point, PointDistance, RTree, RTreeObject, AABB};

use crate::common::Point2D;

impl Point for Point2D {
    type Scalar = f32;
    const DIMENSIONS: usize = 2;

    fn generate(mut generator: impl FnMut(usize) -> Self::Scalar) -> Self {
        Point2D {
            x: generator(0),
            y: generator(1),
        }
    }

    fn nth(&self, index: usize) -> Self::Scalar {
        match index {
            0 => self.x,
            1 => self.y,
            _ => unreachable!(),
        }
    }

    fn nth_mut(&mut self, index: usize) -> &mut Self::Scalar {
        match index {
            0 => &mut self.x,
            1 => &mut self.y,
            _ => unreachable!(),
        }
    }
}

#[derive(Clone, Copy, PartialEq)]
pub enum PointOccupant {
    Empty = 0,
    Invalid = 1,
    Tree = 2,
}

pub struct SpawnPoint {
    pub position: Point2D,
    pub occupant: PointOccupant,
}

impl RTreeObject for SpawnPoint {
    type Envelope = AABB<Point2D>;

    fn envelope(&self) -> Self::Envelope {
        AABB::from_point(self.position)
    }
}

impl PointDistance for SpawnPoint {
    fn distance_2(&self, point: &Point2D) -> f32 {
        let dx = self.position.x - point.x;
        let dy = self.position.y - point.y;
        dx * dx + dy * dy
    }
}

pub struct SpawnPoints {
    rtree: RTree<SpawnPoint>,
}

impl SpawnPoints {
    pub fn from_points(points: Vec<Point2D>, occupant: PointOccupant) -> Self {
        let rtree = RTree::bulk_load(
            points
                .into_iter()
                .map(|p| SpawnPoint {
                    position: p,
                    occupant,
                })
                .collect(),
        );

        Self { rtree }
    }

    pub fn iter(&self) -> RTreeIterator<SpawnPoint> {
        self.rtree.iter()
    }

    pub fn nearest_point_with_occupancy(
        &self,
        point: &Point2D,
        occupant: PointOccupant,
    ) -> Point2D {
        self.rtree
            .nearest_neighbor_iter(point)
            .find(|point| point.occupant == occupant)
            .map(|point| point.position)
            .unwrap()
    }

    pub fn update_point_occupancy(&mut self, point: &Point2D, occupant: PointOccupant) {
        if let Some(point) = self.rtree.locate_at_point_mut(point) {
            point.occupant = occupant;
        }
    }
}
