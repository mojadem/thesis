use std::path::Path;

use piper_rs::synth::PiperSpeechSynthesizer;

fn init_ort_environment() {
    ort::init()
        .with_name("tts")
        .commit()
        .expect("Failed to initialize onnxruntime");
}

pub struct TtsRunner {
    synth: PiperSpeechSynthesizer,
}

impl TtsRunner {
    // TODO: paramaterize path
    pub fn new(model_path: &str, speaker_id: i64) -> Self {
        init_ort_environment();

        let model_path = Path::new(model_path);
        let model = piper_rs::from_config_path(model_path).unwrap();
        model.set_speaker(speaker_id);
        let synth = PiperSpeechSynthesizer::new(model).unwrap();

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
