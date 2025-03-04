use super::common::AudioSamples;
use piper_rs::synth::PiperSpeechSynthesizer;
use std::path::Path;
use std::sync::mpsc::{Receiver, Sender};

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

struct SynthesisRequest {
    text: String,
    speaker_id: i64,
}

pub struct Tts {
    request_tx: Sender<SynthesisRequest>,
    samples_rx: Receiver<AudioSamples>,
}

impl Tts {
    pub fn new(model_path: &str) -> Self {
        init_ort_environment();

        let model_path = Path::new(model_path);
        let model = piper_rs::from_config_path(model_path).unwrap();

        let (request_tx, request_rx) = std::sync::mpsc::channel::<SynthesisRequest>();
        let (samples_tx, samples_rx) = std::sync::mpsc::channel();

        std::thread::spawn(move || {
            while let Ok(request) = request_rx.recv() {
                model.set_speaker(request.speaker_id);
                let synth = PiperSpeechSynthesizer::new(model.clone()).unwrap();

                let samples = synthesize(&synth, request.text);
                samples_tx.send(samples).unwrap();
            }
        });

        Self {
            request_tx,
            samples_rx,
        }
    }

    pub fn start_synthesis(&self, text: String, speaker_id: i64) {
        let synthesis_request = SynthesisRequest { text, speaker_id };
        self.request_tx.send(synthesis_request).unwrap();
    }

    pub fn check_synthesis_result(&self) -> Option<AudioSamples> {
        match self.samples_rx.try_recv() {
            Ok(samples) => Some(samples),
            Err(std::sync::mpsc::TryRecvError::Empty) => None,
            Err(std::sync::mpsc::TryRecvError::Disconnected) => panic!("tts channel disconnected"),
        }
    }
}
