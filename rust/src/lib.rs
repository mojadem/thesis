mod nlg;
mod stt;
mod tts;

use nlg::NlgRunner;
use stt::SttRunner;
use tts::TtsRunner;

use godot::{classes::ProjectSettings, prelude::*};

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
    fn start_generation(&self, prompt: GString) {
        let prompt = String::from(prompt);

        match &self.runner {
            Some(r) => {
                godot_print!(
                    "NlgManager::start_generation called with prompt: {}",
                    prompt
                );

                r.start_generation(prompt.to_string());
            }
            None => {
                godot_error!("NlgManager::start_generation called before setup");
            }
        }
    }
}

#[godot_api]
impl INode for NlgManager {
    fn process(&mut self, delta: f64) {
        if let Some(r) = &self.runner {
            if let Some(response) = r.check_generation() {
                godot_print!("generation finished: {}", response);
            }
        }
    }
}

#[derive(GodotClass)]
#[class(init, base=Node)]
struct TtsManager {
    #[export(file = "*.onnx.json")]
    model_path: GString,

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

        let runner = TtsRunner::new(model_path.as_str());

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
