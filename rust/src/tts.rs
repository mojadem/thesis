use crate::core::tts::Tts;
use godot::{classes::ProjectSettings, prelude::*};

#[derive(GodotClass)]
#[class(init, base=Node)]
struct TtsManager {
    tts: Option<Tts>,
    base: Base<Node>,
}

#[godot_api]
impl INode for TtsManager {
    fn process(&mut self, _delta: f64) {
        let tts = match &self.tts {
            Some(tts) => tts,
            None => return,
        };

        let samples: PackedFloat32Array = match tts.check_synthesis_result() {
            Some(samples) => samples.into(),
            None => return,
        };

        self.base_mut()
            .emit_signal("synthesized", &[Variant::from(samples)]);
    }
}

#[godot_api]
impl TtsManager {
    #[signal]
    fn synthesized(samples: PackedFloat32Array);

    #[func]
    fn setup(&mut self, model_path: GString, speaker_id: i64) {
        let project_settings = ProjectSettings::singleton();
        let model_path: String = project_settings.globalize_path(&model_path).into();

        self.tts = Some(Tts::new(&model_path, speaker_id));
        godot_print!("TtsManager::setup complete");
    }

    #[func]
    fn start_synthesis(&self, text: GString) {
        let tts = match &self.tts {
            Some(tts) => tts,
            None => return,
        };

        let text = String::from(text);
        tts.start_synthesis(text);
    }
}
