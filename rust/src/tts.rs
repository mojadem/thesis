use crate::core::tts::TtsRunner;
use godot::{classes::ProjectSettings, prelude::*};

#[derive(GodotClass)]
#[class(init, base=Node)]
struct TtsManager {
    #[export(file = "*.onnx.json")]
    model_path: GString,
    #[export]
    speaker_id: i64,

    runner: Option<TtsRunner>,
}

#[godot_api]
impl TtsManager {
    #[func]
    fn setup(&mut self) {
        if self.runner.is_some() {
            godot_error!("TtsManager::setup called when already set up");
            return;
        }

        let project_settings = ProjectSettings::singleton();
        let model_path: String = project_settings
            .globalize_path(&self.model_path.clone())
            .into();

        let runner = TtsRunner::new(model_path.as_str(), self.speaker_id);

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
