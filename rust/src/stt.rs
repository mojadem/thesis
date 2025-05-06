use godot::{classes::ProjectSettings, prelude::*};
use rubato::{FftFixedInOut, Resampler};
use whisper_rs::{FullParams, SamplingStrategy, WhisperContext, WhisperContextParameters};

use crate::{common::AudioSamples, worker::Worker};

type SttWorker = Worker<AudioSamples, String>;

const WHISPER_SAMPLE_RATE: usize = 16000;

#[derive(GodotClass)]
#[class(init, base=Node)]
struct Stt {
    #[export(file)]
    model_path: GString,

    worker: Option<SttWorker>,
    base: Base<Node>,
}

#[godot_api]
impl INode for Stt {
    fn process(&mut self, _delta: f64) {
        let worker = match &self.worker {
            Some(w) => w,
            None => return,
        };

        if let Some(result) = worker.check_for_result() {
            self.signals().transcribed().emit(result.into());
        }
    }
}

#[godot_api]
impl Stt {
    #[signal]
    fn transcribed(transcription: GString);

    #[func]
    fn start_worker(&mut self) {
        if self.worker.is_some() {
            godot_error!("Stt: start_worker called twice");
            return;
        }

        let project_settings = ProjectSettings::singleton();
        let model_path = project_settings.globalize_path(&self.model_path);

        let ctx = WhisperContext::new_with_params(
            &model_path.to_string(),
            WhisperContextParameters::default(),
        )
        .unwrap();

        let worker = SttWorker::new(move |samples| transcribe(&ctx, samples));

        self.worker = Some(worker);
    }

    #[func]
    fn start_transcribe(&self, samples: PackedFloat32Array, sample_rate: f64) {
        if let Some(worker) = &self.worker {
            let samples = resample(samples.to_vec(), sample_rate as usize, WHISPER_SAMPLE_RATE);

            worker.start(samples);
        } else {
            godot_error!("Stt: start_transcribe called before start_worker");
        }
    }

    #[func]
    fn stereo_to_mono(samples: PackedVector2Array) -> PackedFloat32Array {
        samples.as_slice().iter().map(|vec| vec.x).collect()
    }
}

fn resample(samples_in: AudioSamples, sr_in: usize, sr_out: usize) -> AudioSamples {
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
