use std::borrow::{Borrow, BorrowMut};
use std::collections::{HashMap, HashSet, VecDeque};
use std::ops::Deref;

use fast_poisson::Poisson2D;
use godot::global::godot_print;
use spade::handles::{DirectedEdgeHandle, FixedVertexHandle, UndirectedEdgeHandle, VertexHandle};
use spade::{DelaunayTriangulation, HasPosition};
use spade::{Point2, Triangulation};

pub struct Point3 {
    pub x: f32,
    pub y: f32,
    pub z: f32,
}

#[derive(Clone, Debug)]
struct MapVertex {
    position: Point2<f32>,
    distance_to_peak: usize,
}

impl MapVertex {
    fn get_height(&self) -> f32 {
        return -25.0 * self.distance_to_peak as f32;
    }

    pub fn position(&self) -> Point3 {
        Point3 {
            x: self.position.x,
            y: self.get_height(),
            z: self.position.y,
        }
    }
}

impl HasPosition for MapVertex {
    type Scalar = f32;

    fn position(&self) -> Point2<Self::Scalar> {
        self.position
    }
}

pub struct Map {
    triangulation: DelaunayTriangulation<MapVertex>,
    size: f32,
}

impl Map {
    // TODO: find some correlation between these variables, as map_size is assumed
    // to be divisible by poisson_radius
    //
    // default vals: map_size = 500, poisson_radius=25, poisson_padding=20
    pub fn new(size: f32, poisson_radius: f32, poisson_padding: f32) -> Self {
        let poisson_points: Vec<Point2<f32>> = Poisson2D::new()
            .with_dimensions(
                [size - poisson_padding * 2.0, size - poisson_padding * 2.0],
                poisson_radius,
            )
            .iter()
            .map(|[x, y]| Point2::new(x + poisson_padding, y + poisson_padding))
            .collect();

        // add points along bounding box as anchor points for the triangulation
        let mut boundary_points: Vec<Point2<f32>> = vec![];

        boundary_points.push(Point2::new(0.0, 0.0));
        boundary_points.push(Point2::new(0.0, size));
        boundary_points.push(Point2::new(size, 0.0));
        boundary_points.push(Point2::new(size, size));

        let npoints_on_edge = (size / poisson_radius) as i32;
        for i in 1..npoints_on_edge {
            let i = i as f32;

            boundary_points.push(Point2::new(i * poisson_radius, 0.0));
            boundary_points.push(Point2::new(0.0, i * poisson_radius));
            boundary_points.push(Point2::new(i * poisson_radius, size));
            boundary_points.push(Point2::new(size, i * poisson_radius));
        }

        let points = [boundary_points, poisson_points]
            .concat()
            .into_iter()
            .map(|p| MapVertex {
                position: p,
                distance_to_peak: 0, // assigned later
            })
            .collect();

        let triangulation = DelaunayTriangulation::<MapVertex>::bulk_load_stable(points).unwrap();

        let mut map = Self {
            triangulation,
            size,
        };

        map.assign_heights();

        map
    }

    fn get_peak(&self) -> VertexHandle<MapVertex> {
        let midpoint = Point2::new(self.size / 2.0, self.size / 2.0);

        self.triangulation.nearest_neighbor(midpoint).unwrap()
    }

    fn assign_heights(&mut self) {
        let mut visited = HashSet::new();
        let mut deque = VecDeque::new();

        let midpoint = Point2::new(self.size / 2.0, self.size / 2.0);
        let start_v = self.triangulation.nearest_neighbor(midpoint).unwrap().fix();

        deque.push_back(start_v);
        visited.insert(start_v);

        while let Some(cur_v) = deque.pop_front() {
            let next_verts: Vec<FixedVertexHandle> = self
                .triangulation
                .vertex(cur_v)
                .out_edges()
                .flat_map(|e| e.vertices().into_iter().filter(|v| v.fix() != cur_v))
                .map(|v| v.fix())
                .filter(|v| visited.insert(v.clone()))
                .collect();

            for v in next_verts {
                let cur_distance = self.triangulation.vertex(cur_v).data().distance_to_peak;

                let v_mut = self.triangulation.vertex_data_mut(v);
                v_mut.distance_to_peak = cur_distance + 1;

                godot_print!("pushing vertex {:?}", v_mut.distance_to_peak);
                deque.push_back(v);
            }
        }
    }

    pub fn get_vertices(&self) -> Vec<Point3> {
        self.triangulation
            .vertices()
            .map(|v| v.data().position())
            .collect()
    }

    pub fn get_mesh_vertices(&self) -> Vec<Point3> {
        self.triangulation
            .inner_faces()
            .flat_map(|f| f.vertices().map(|v| v.data().position()))
            .collect()
    }
}
