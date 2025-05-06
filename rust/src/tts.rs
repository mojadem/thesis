use std::path::Path;

use crate::{common::AudioSamples, worker::Worker};
use godot::{classes::ProjectSettings, prelude::*};
use piper_rs::synth::PiperSpeechSynthesizer;

struct SynthesisRequest {
    text: String,
    speaker_id: i64,
}

type TtsWorker = Worker<SynthesisRequest, AudioSamples>;

#[derive(GodotClass)]
#[class(base=Node)]
struct Tts {
    #[export(file = "*.onnx.json")]
    model_path: GString,

    worker: Option<TtsWorker>,
    base: Base<Node>,
}

#[godot_api]
impl INode for Tts {
    fn init(base: Base<Node>) -> Self {
        Self {
            model_path: "model.onnx.json".into(),
            worker: None,
            base,
        }
    }

    fn process(&mut self, _delta: f64) {
        let worker = match &self.worker {
            Some(w) => w,
            None => return,
        };

        if let Some(result) = worker.check_for_result() {
            self.signals().synthesized().emit(result.into());
        }
    }
}

#[godot_api]
impl Tts {
    #[signal]
    fn synthesized(samples: PackedFloat32Array);

    #[func]
    fn start_worker(&mut self) {
        init_ort_environment();

        let project_settings = ProjectSettings::singleton();
        let model_path = project_settings.globalize_path(&self.model_path);
        let model = piper_rs::from_config_path(Path::new(&model_path.to_string())).unwrap();

        let worker = TtsWorker::new(move |request| {
            model.set_speaker(request.speaker_id);
            let synth = PiperSpeechSynthesizer::new(model.clone()).unwrap();

            synthesize(&synth, request.text)
        });

        self.worker = Some(worker);
    }

    #[func]
    fn start_synthesis(&self, text: GString, speaker_id: i64) {
        if let Some(worker) = &self.worker {
            let request = SynthesisRequest {
                text: text.into(),
                speaker_id,
            };

            worker.start(request);
        } else {
            godot_error!("Tts: start_synthesis called before start_worker");
        }
    }
}

fn init_ort_environment() {
    ort::init()
        .with_name("tts")
        .commit()
        .expect("ort::init() failed");
}

fn synthesize(synth: &PiperSpeechSynthesizer, text: String) -> AudioSamples {
    let mut samples: Vec<f32> = Vec::new();
    let audio = synth.synthesize_parallel(text.to_string(), None).unwrap();

    for result in audio {
        samples.append(&mut result.unwrap().into_vec());
    }

    samples
}
