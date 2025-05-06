use std::collections::{HashSet, VecDeque};

use spade::{
    handles::FixedVertexHandle, DelaunayTriangulation, HasPosition, Point2, Triangulation,
};

use super::utils;
use crate::common::Point2D;

pub type MapTriangulation = DelaunayTriangulation<MapVertex>;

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

pub fn generate_triangulation(size: f32, radius: f32) -> MapTriangulation {
    // we pad the poisson area with radius so that the boundary points
    // added later will be a reasonable distance from the poisson area
    let poisson_size = size - radius * 2.0;
    let poisson_points = utils::generate_poisson_points(poisson_size, radius)
        .into_iter()
        .map(|v| Point2D {
            x: v.x + radius,
            y: v.y + radius,
        })
        .collect();

    let boundary_points = generate_boundary_points(size, radius);

    let points = [boundary_points, poisson_points]
        .concat()
        .into_iter()
        .map(|p| MapVertex {
            position: p,
            distance_to_peak: 0, // assigned later
        })
        .collect();

    let mut triangulation = MapTriangulation::bulk_load_stable(points).unwrap();

    let midpoint = Point2::new(size / 2.0, size / 2.0);
    let peak = triangulation.nearest_neighbor(midpoint).unwrap().fix();
    assign_distances(&mut triangulation, peak);

    triangulation
}

fn assign_distances(triangulation: &mut MapTriangulation, start_vertex: FixedVertexHandle) {
    let mut visited = HashSet::new();
    let mut deque = VecDeque::new();

    deque.push_back(start_vertex);
    visited.insert(start_vertex);

    while let Some(cur_v) = deque.pop_front() {
        let next_verts: Vec<FixedVertexHandle> = triangulation
            .vertex(cur_v)
            .out_edges()
            .flat_map(|e| e.vertices().into_iter().filter(|v| v.fix() != cur_v))
            .map(|v| v.fix())
            .filter(|v| visited.insert(*v))
            .collect();

        for v in next_verts {
            let cur_distance = triangulation.vertex(cur_v).data().distance_to_peak;

            let v_mut = triangulation.vertex_data_mut(v);
            v_mut.distance_to_peak = cur_distance + 1;

            deque.push_back(v);
        }
    }
}

fn generate_boundary_points(size: f32, radius: f32) -> Vec<Point2D> {
    // add points along bounding box as anchor points for the triangulation
    let mut boundary_points = vec![
        Point2D { x: 0.0, y: 0.0 },
        Point2D { x: 0.0, y: size },
        Point2D { x: size, y: 0.0 },
        Point2D { x: size, y: size },
    ];

    let npoints_on_edge = (size / radius) as i32;
    for i in 1..npoints_on_edge {
        let i = i as f32;

        boundary_points.push(Point2D {
            x: i * radius,
            y: 0.0,
        });
        boundary_points.push(Point2D {
            x: 0.0,
            y: i * radius,
        });
        boundary_points.push(Point2D {
            x: i * radius,
            y: size,
        });
        boundary_points.push(Point2D {
            x: size,
            y: i * radius,
        });
    }

    boundary_points
}
