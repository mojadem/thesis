use std::collections::{HashSet, VecDeque};

use fast_poisson::Poisson2D;
use spade::handles::FixedVertexHandle;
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

impl HasPosition for MapVertex {
    type Scalar = f32;

    fn position(&self) -> Point2<Self::Scalar> {
        self.position
    }
}

pub struct Map {
    triangulation: DelaunayTriangulation<MapVertex>,
    size: f32,
    height: f32,
    base_distance: usize,
}

impl Map {
    pub fn new(size: f32, radius: f32, height: f32, base_distance: usize) -> Self {
        // we pad the poisson area with poisson_radius so that the boundary points
        // added later will be a reasonable distance from the poisson area
        let poisson_points: Vec<Point2<f32>> = Poisson2D::new()
            .with_dimensions([size - radius * 2.0, size - radius * 2.0], radius)
            .iter()
            .map(|[x, y]| Point2::new(x + radius, y + radius))
            .collect();

        // add points along bounding box as anchor points for the triangulation
        let mut boundary_points: Vec<Point2<f32>> = vec![];

        boundary_points.push(Point2::new(0.0, 0.0));
        boundary_points.push(Point2::new(0.0, size));
        boundary_points.push(Point2::new(size, 0.0));
        boundary_points.push(Point2::new(size, size));

        let npoints_on_edge = (size / radius) as i32;
        for i in 1..npoints_on_edge {
            let i = i as f32;

            boundary_points.push(Point2::new(i * radius, 0.0));
            boundary_points.push(Point2::new(0.0, i * radius));
            boundary_points.push(Point2::new(i * radius, size));
            boundary_points.push(Point2::new(size, i * radius));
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
            height,
            base_distance,
        };

        map.assign_distances();

        map
    }

    fn assign_distances(&mut self) {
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

                deque.push_back(v);
            }
        }
    }

    fn get_vertex_height(&self, vertex: &MapVertex) -> f32 {
        f32::max(
            0.0,
            self.height - self.height * vertex.distance_to_peak as f32 / self.base_distance as f32,
        )
    }

    fn get_vertex_position(&self, vertex: &MapVertex) -> Point3 {
        Point3 {
            x: vertex.position.x,
            y: self.get_vertex_height(vertex),
            z: vertex.position.y,
        }
    }

    pub fn get_vertices(&self) -> Vec<Point3> {
        self.triangulation
            .vertices()
            .map(|v| self.get_vertex_position(v.data()))
            .collect()
    }

    pub fn get_mesh_vertices(&self) -> Vec<Point3> {
        self.triangulation
            .inner_faces()
            .flat_map(|f| f.vertices().map(|v| self.get_vertex_position(v.data())))
            .collect()
    }
}
