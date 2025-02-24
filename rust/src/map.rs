use crate::core::map::{Map as MapCore, Point3};
use godot::{
    classes::{
        mesh::PrimitiveType, CollisionShape3D, IMeshInstance3D, MeshInstance3D, SurfaceTool,
    },
    obj::WithBaseField,
    prelude::*,
};

#[derive(GodotClass)]
#[class(init, tool, base=MeshInstance3D)]
struct Map {
    #[export]
    #[var(get, set = set_size)]
    #[init(val = 500.0)]
    size: f32,

    #[export]
    #[var(get, set = set_radius)]
    #[init(val = 25.0)]
    radius: f32,

    #[export]
    #[var(get, set = set_height)]
    #[init(val = 100.0)]
    height: f32,

    #[export]
    #[var(get, set = set_base_distance)]
    #[init(val = 5)]
    base_distance: i32,

    #[init(node = "StaticBody3D/CollisionShape3D")]
    collision_shape: OnReady<Gd<CollisionShape3D>>,

    #[init(val = (MapCore::new(500.0, 25.0, 100.0, 5)))]
    map: MapCore,

    base: Base<MeshInstance3D>,
}

#[godot_api]
impl IMeshInstance3D for Map {
    fn ready(&mut self) {
        self.update_mesh();
    }
}

#[godot_api]
impl Map {
    #[func]
    fn set_size(&mut self, value: f32) {
        self.size = value;
        self.update_mesh();
    }

    #[func]
    fn set_radius(&mut self, value: f32) {
        self.radius = value;
        self.update_mesh();
    }

    #[func]
    fn set_height(&mut self, value: f32) {
        self.height = value;
        self.update_mesh();
    }

    #[func]
    fn set_base_distance(&mut self, value: i32) {
        if value <= 0 {
            godot_error!(
                "Map::set_base_distance: invalid value {}, cannot be <= 0",
                value
            );
            return;
        }

        self.base_distance = value;
        self.update_mesh();
    }

    fn construct_map(&mut self) {
        self.map = MapCore::new(
            self.size,
            self.radius,
            self.height,
            self.base_distance as usize,
        );
    }

    fn update_mesh(&mut self) {
        self.construct_map();

        let mut st = SurfaceTool::new_gd();
        st.begin(PrimitiveType::TRIANGLES);

        for v in self.map.get_mesh_vertices() {
            st.add_vertex(v.into());
        }

        st.generate_normals();

        let mesh = st.commit().unwrap();
        let trimesh = mesh.create_trimesh_shape().unwrap();

        self.base_mut().set_mesh(&mesh);
        self.collision_shape.set_shape(&trimesh);
    }

    #[func]
    fn print_vertices(&self) {
        let verts = self.map.get_vertices();

        for v in &verts {
            godot_print!("x: {}, y: {}, z: {}", v.x, v.y, v.z)
        }

        godot_print!("total vertices: {}", verts.len());
    }

    #[func]
    fn get_mesh_vertices(&self) -> PackedVector3Array {
        self.map
            .get_mesh_vertices()
            .into_iter()
            .map(|v| v.into())
            .collect()
    }
}

impl From<Point3> for Vector3 {
    fn from(p: Point3) -> Self {
        Vector3::new(p.x, p.y, p.z)
    }
}
