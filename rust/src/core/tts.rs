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

pub struct Tts {
    text_tx: Sender<String>,
    samples_rx: Receiver<AudioSamples>,
}

impl Tts {
    // TODO: support changing speaker_id at synthesis time
    pub fn new(model_path: &str, speaker_id: i64) -> Self {
        init_ort_environment();

        let model_path = Path::new(model_path);
        let model = piper_rs::from_config_path(model_path).unwrap();
        model.set_speaker(speaker_id);
        let synth = PiperSpeechSynthesizer::new(model).unwrap();

        let (text_tx, text_rx) = std::sync::mpsc::channel();
        let (samples_tx, samples_rx) = std::sync::mpsc::channel();

        std::thread::spawn(move || {
            while let Ok(text) = text_rx.recv() {
                let samples = synthesize(&synth, text);
                samples_tx.send(samples).unwrap();
            }
        });

        Self {
            text_tx,
            samples_rx,
        }
    }

    pub fn start_synthesis(&self, text: String) {
        self.text_tx.send(text).unwrap();
    }

    pub fn check_synthesis_result(&self) -> Option<AudioSamples> {
        match self.samples_rx.try_recv() {
            Ok(samples) => Some(samples),
            Err(std::sync::mpsc::TryRecvError::Empty) => None,
            Err(std::sync::mpsc::TryRecvError::Disconnected) => panic!("tts channel disconnected"),
        }
    }
}
