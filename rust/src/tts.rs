use std::path::Path;

use piper_rs::synth::SonataSpeechSynthesizer;

fn init_ort_environment() {
    ort::init()
        .with_name("tts")
        .commit()
        .expect("Failed to initialize onnxruntime");
}

pub struct TtsRunner {
    synth: SonataSpeechSynthesizer,
}

impl TtsRunner {
    // TODO: paramaterize path
    pub fn new() -> Self {
        init_ort_environment();

        let model_path = Path::new("bin/en_US-hfc_male-medium.onnx.json");
        let voice = piper_rs::from_config_path(model_path).unwrap();
        let synth = SonataSpeechSynthesizer::new(voice).unwrap();

        Self { synth }
    }

    pub fn synthesize(&self, text: &str) -> Vec<f32> {
        let mut samples: Vec<f32> = Vec::new();
        let audio = self
            .synth
            .synthesize_parallel(text.to_string(), None)
            .unwrap();

        for result in audio {
            samples.append(&mut result.unwrap().into_vec());
        }

        samples
    }
}
