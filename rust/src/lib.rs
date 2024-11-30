mod nlg;
mod tts;

use nlg::NlgRunner;

use godot::prelude::*;
use tts::TtsRunner;

struct ThesisExtension;

#[gdextension]
unsafe impl ExtensionLibrary for ThesisExtension {}

#[derive(GodotClass)]
#[class(init, base=Node)]
struct NlgManager {
    runner: Option<NlgRunner>,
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
                godot_print!("NlgManager::setup complete");
            }
            Err(err) => godot_print!("NlgManager::setup error: {}", err),
        }
    }

    #[func]
    fn generate(&self, prompt: GString) -> GString {
        let prompt = String::from(prompt);

        match &self.runner {
            Some(r) => {
                godot_print!("NlgManager::generate called with prompt: {}", prompt);

                r.generate(prompt.as_str()).into()
            }
            None => {
                godot_error!("NlgManager::generate called before setup");
                "".into()
            }
        }
    }
}

#[derive(GodotClass)]
#[class(init, base=Node)]
struct TtsManager {
    runner: Option<TtsRunner>,
    #[export]
    player: Option<Gd<AudioStreamPlayer>>,
}

#[godot_api]
impl TtsManager {
    #[func]
    fn setup(&mut self) {
        if self.runner.is_some() {
            godot_error!("TtsManager::setup called when already set up");
            return;
        }

        let runner = TtsRunner::new();

        self.runner = Some(runner);
        godot_print!("TtsManager::setup complete");
    }

    #[func]
    fn synthesize(&self, text: GString) -> PackedFloat32Array {
        let text = String::from(text);

        match &self.runner {
            Some(r) => {
                godot_print!("TtsManager::synthesize called with text: {}", text);

                let samples = r.synthesize(text.as_str());
                PackedFloat32Array::from(samples)
            }
            None => {
                godot_error!("TtsManager::synthesize called before setup");

                PackedFloat32Array::new()
            }
        }
    }
}
