mod nlg;

use nlg::NlgRunner;

use godot::prelude::*;

struct ThesisExtension;

#[gdextension]
unsafe impl ExtensionLibrary for ThesisExtension {}

#[derive(GodotClass)]
#[class(base=Node)]
struct NlgManager {
    runner: Option<NlgRunner>,

    base: Base<Node>,
}

#[godot_api]
impl INode for NlgManager {
    fn init(base: Base<Node>) -> Self {
        Self { runner: None, base }
    }
}

#[godot_api]
impl NlgManager {
    #[func]
    fn setup(&mut self) {
        if self.runner.is_some() {
            godot_error!("NlgManager::setup called when already set up");
            return;
        }

        let result = NlgRunner::new();

        match result {
            Ok(runner) => {
                self.runner = Some(runner);
                godot_print!("NlgManager setup complete");
            }
            Err(err) => godot_print!("NlgManager setup error: {}", err),
        }
    }
}
