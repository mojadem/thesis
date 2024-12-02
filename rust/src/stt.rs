use rubato::{FftFixedInOut, Resampler};
use whisper_rs::{FullParams, SamplingStrategy, WhisperContext, WhisperContextParameters};

pub fn resample(samples_in: Vec<f32>, sr_in: usize, sr_out: usize) -> Vec<f32> {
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

pub struct SttRunner {
    ctx: WhisperContext,
}

impl SttRunner {
    // TODO: parameterize path
    pub fn new() -> Self {
        let model_path = "bin/whisper-tiny.bin";

        let ctx = WhisperContext::new_with_params(model_path, WhisperContextParameters::default())
            .unwrap();

        Self { ctx }
    }

    pub fn transcribe(&self, samples: Vec<f32>) -> String {
        let mut state = self.ctx.create_state().unwrap();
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
}
