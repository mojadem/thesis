use std::collections::{HashSet, VecDeque};

use fast_poisson::Poisson2D;
use rand::{Rng, SeedableRng};
use rand_chacha::ChaCha8Rng;
use spade::handles::{FixedVertexHandle, VertexHandle};
use spade::Point2 as SpadePoint2;
use spade::Triangulation;
use spade::{DelaunayTriangulation, FloatTriangulation, HasPosition};

#[derive(Copy, Clone, Debug)]
pub struct Point2 {
    pub x: f32,
    pub y: f32,
}

#[derive(Copy, Clone, Debug)]
pub struct Point3 {
    pub x: f32,
    pub y: f32,
    pub z: f32,
}

#[derive(Clone, Debug)]
struct MapVertex {
    position: SpadePoint2<f32>,
    distance_to_peak: usize,
}

impl HasPosition for MapVertex {
    type Scalar = f32;

    fn position(&self) -> SpadePoint2<Self::Scalar> {
        self.position
    }
}

pub struct MapParams {
    pub size: f32,
    pub height: f32,
    pub radius: f32,
    pub base_distance: usize,
    pub jitter: f32,
    pub wall_distance: usize,
    pub wall_height: f32,
}

pub struct Map {
    triangulation: DelaunayTriangulation<MapVertex>,
    pub params: MapParams,
}

impl Map {
    pub fn new(params: MapParams) -> Self {
        // we pad the poisson area with radius so that the boundary points
        // added later will be a reasonable distance from the poisson area
        let poisson_points: Vec<SpadePoint2<f32>> = Poisson2D::new()
            .with_dimensions(
                [
                    params.size - params.radius * 2.0,
                    params.size - params.radius * 2.0,
                ],
                params.radius,
            )
            .iter()
            .map(|[x, y]| SpadePoint2::new(x + params.radius, y + params.radius))
            .collect();

        // add points along bounding box as anchor points for the triangulation
        let mut boundary_points: Vec<SpadePoint2<f32>> = vec![];

        boundary_points.push(SpadePoint2::new(0.0, 0.0));
        boundary_points.push(SpadePoint2::new(0.0, params.size));
        boundary_points.push(SpadePoint2::new(params.size, 0.0));
        boundary_points.push(SpadePoint2::new(params.size, params.size));

        let npoints_on_edge = (params.size / params.radius) as i32;
        for i in 1..npoints_on_edge {
            let i = i as f32;

            boundary_points.push(SpadePoint2::new(i * params.radius, 0.0));
            boundary_points.push(SpadePoint2::new(0.0, i * params.radius));
            boundary_points.push(SpadePoint2::new(i * params.radius, params.size));
            boundary_points.push(SpadePoint2::new(params.size, i * params.radius));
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
            params,
        };

        map.assign_distances();

        map
    }

    fn get_peak(&self) -> VertexHandle<MapVertex> {
        let midpoint = SpadePoint2::new(self.params.size / 2.0, self.params.size / 2.0);
        self.triangulation.nearest_neighbor(midpoint).unwrap()
    }

    fn assign_distances(&mut self) {
        let mut visited = HashSet::new();
        let mut deque = VecDeque::new();

        let start_v = self.get_peak().fix();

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

    fn get_height_step(&self) -> f32 {
        self.params.height / self.params.base_distance as f32
    }

    fn get_vertex_height(&self, vertex: VertexHandle<MapVertex>) -> f32 {
        // TODO: handle special case better to flatten peak
        let height = if vertex.data().distance_to_peak == 0 {
            self.params.height - self.get_height_step() * 0.5
        } else {
            f32::max(
                0.0,
                self.params.height - vertex.data().distance_to_peak as f32 * self.get_height_step(),
            )
        };

        let mut rng = ChaCha8Rng::seed_from_u64(vertex.index() as u64);
        let height = height + rng.random_range(self.params.jitter * -1.0..self.params.jitter);

        return height;
    }

    fn get_vertex_position(&self, vertex: VertexHandle<MapVertex>) -> Point3 {
        Point3 {
            x: vertex.data().position.x,
            y: self.get_vertex_height(vertex),
            z: vertex.data().position.y,
        }
    }

    pub fn get_height(&self, point: Point2) -> f32 {
        self.triangulation
            .barycentric()
            .interpolate(|v| self.get_vertex_height(v), point.into())
            .unwrap_or(0.0)
    }

    pub fn get_mesh_faces(&self) -> Vec<[Point3; 3]> {
        self.triangulation
            .inner_faces()
            .map(|f| f.vertices().map(|v| self.get_vertex_position(v)))
            .collect()
    }

    pub fn get_mesh_vertices(&self) -> Vec<Point3> {
        self.triangulation
            .inner_faces()
            .flat_map(|f| f.vertices().map(|v| self.get_vertex_position(v)))
            .collect()
    }

    pub fn get_wall_base_vertex_pairs(&self) -> Vec<(Point3, Point3)> {
        self.triangulation
            .undirected_edges()
            .filter(|e| {
                e.vertices()
                    .into_iter()
                    .all(|v| v.data().distance_to_peak == self.params.wall_distance)
            })
            .map(|e| e.as_directed())
            .map(|e| {
                (
                    self.get_vertex_position(e.from()),
                    self.get_vertex_position(e.to()),
                )
            })
            .collect()
    }

    pub fn get_peak_position(&self) -> Point3 {
        self.get_vertex_position(self.get_peak())
    }

    pub fn get_vertices_with_distance(&self, distance: usize) -> Vec<Point3> {
        self.triangulation
            .vertices()
            .filter(|v| v.data().distance_to_peak == distance)
            .map(|v| self.get_vertex_position(v))
            .collect()
    }
}

impl From<Point2> for SpadePoint2<f32> {
    fn from(value: Point2) -> Self {
        Self {
            x: value.x,
            y: value.y,
        }
    }
}
