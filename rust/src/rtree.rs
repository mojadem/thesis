use godot::prelude::*;
use rstar::{self, PointDistance, RTree, RTreeObject, AABB};

enum LocationOccupant {
    Empty,
    Tree,
    NPC,
}

struct SpawnLocation {
    position: Vector2,
    occupant: LocationOccupant,
}

impl RTreeObject for SpawnLocation {
    type Envelope = AABB<[f32; 2]>;

    fn envelope(&self) -> Self::Envelope {
        AABB::from_point([self.position.x, self.position.y])
    }
}

impl PointDistance for SpawnLocation {
    fn distance_2(&self, point: &[f32; 2]) -> f32 {
        let dx = self.position.x - point[0];
        let dy = self.position.y - point[0];
        dx * dx + dy * dy
    }
}

pub fn generate_rtree(points: Vec<Vector2>) -> RTree<SpawnLocation> {
    RTree::bulk_load(
        points
            .into_iter()
            .map(|position| SpawnLocation {
                position,
                occupant: LocationOccupant::Empty,
            })
            .collect(),
    )
}
