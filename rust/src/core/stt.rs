use super::common::AudioSamples;
use core::panic;
use rubato::{FftFixedInOut, Resampler};
use std::sync::mpsc::{Receiver, Sender};
use whisper_rs::{FullParams, SamplingStrategy, WhisperContext, WhisperContextParameters};

pub fn resample(samples_in: AudioSamples, sr_in: usize, sr_out: usize) -> AudioSamples {
    let mut samples_out = Vec::with_capacity(
        (samples_in.len() as f64 * sr_out as f64 / sr_in as f64) as usize + 1024,
    );

    let mut resampler = FftFixedInOut::<f32>::new(sr_in, sr_out, 1024, 1).unwrap();
    let mut output_buffer = resampler.output_buffer_allocate(true);
    let mut pos_in = 0;
    while pos_in + resampler.input_frames_next() < samples_in.len() {
        let (in_len, out_len) = resampler
            .process_into_buffer(&[&samples_in[pos_in..]], &mut output_buffer, None)
            .unwrap();
        pos_in += in_len;
        samples_out.extend_from_slice(&output_buffer[0][..out_len]);
    }

    if pos_in < samples_in.len() {
        let (_in_len, out_len) = resampler
            .process_partial_into_buffer(Some(&[&samples_in[pos_in..]]), &mut output_buffer, None)
            .unwrap();
        samples_out.extend_from_slice(&output_buffer[0][..out_len]);
    }

    samples_out
}

fn transcribe(ctx: &WhisperContext, samples: AudioSamples) -> String {
    let mut state = ctx.create_state().unwrap();
    let params = FullParams::new(SamplingStrategy::Greedy { best_of: 1 });

    state.full(params, &samples).unwrap();

    let num_segments = state.full_n_segments().unwrap();

    let mut result = String::new();

    for i in 0..num_segments {
        let segment = state.full_get_segment_text(i).unwrap();
        result += segment.as_str();
    }

    result
}

pub struct Stt {
    samples_tx: Sender<AudioSamples>,
    transcription_rx: Receiver<String>,
}

impl Stt {
    pub fn new(model_path: &str) -> Self {
        let ctx = WhisperContext::new_with_params(model_path, WhisperContextParameters::default())
            .unwrap();
        let (samples_tx, samples_rx) = std::sync::mpsc::channel();
        let (transcription_tx, transcription_rx) = std::sync::mpsc::channel();

        std::thread::spawn(move || {
            while let Ok(samples) = samples_rx.recv() {
                let transcription = transcribe(&ctx, samples);
                transcription_tx.send(transcription).unwrap();
            }
        });

        Self {
            samples_tx,
            transcription_rx,
        }
    }

    pub fn start_transcribe(&self, samples: AudioSamples) {
        self.samples_tx.send(samples).unwrap();
    }

    pub fn check_transcribe_result(&self) -> Option<String> {
        match self.transcription_rx.try_recv() {
            Ok(transcription) => Some(transcription),
            Err(std::sync::mpsc::TryRecvError::Empty) => None,
            Err(std::sync::mpsc::TryRecvError::Disconnected) => panic!("stt channel disconnected"),
        }
    }
}
