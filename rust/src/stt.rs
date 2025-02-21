use crate::core::stt::{self, SttRunner};
use godot::{classes::ProjectSettings, prelude::*};

#[derive(GodotClass)]
#[class(init, base=Node)]
struct SttManager {
    #[export(file = "*.bin")]
    model_path: GString,

    runner: Option<SttRunner>,
}

#[godot_api]
impl SttManager {
    #[func]
    fn setup(&mut self) {
        if self.runner.is_some() {
            godot_error!("SttManager::setup called when already set up");
            return;
        }

        godot_print!("{}", self.model_path);

        let project_settings = ProjectSettings::singleton();
        let model_path: String = project_settings
            .globalize_path(&self.model_path.clone())
            .into();

        let runner = SttRunner::new(model_path.as_str());

        self.runner = Some(runner);
        godot_print!("SttManager::setup complete");
    }

    #[func]
    fn transcribe(&self, samples: PackedFloat32Array, sample_rate: f64) -> GString {
        match &self.runner {
            Some(r) => {
                godot_print!("SttManager::transcribe called");

                let whisper_sample_rate = 16000;

                let samples =
                    stt::resample(samples.to_vec(), sample_rate as usize, whisper_sample_rate);

                r.transcribe(samples).into()
            }
            None => {
                godot_error!("SttManager::transcribe called before setup");

                "".into()
            }
        }
    }
}
