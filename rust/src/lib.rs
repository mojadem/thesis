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

    #[func]
    fn generate(&self, prompt: GString) -> GString {
        let prompt = String::from(prompt);

        match &self.runner {
            Some(r) => {
                godot_print!("NlgManager generate called with prompt: {}", prompt);

                r.generate(prompt.as_str()).into()
            }
            None => {
                godot_error!("NlgManager::generate called before setup");
                "".into()
            }
        }
    }
}
