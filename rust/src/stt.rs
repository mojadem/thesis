use crate::core::stt::{self, Stt};
use godot::{classes::ProjectSettings, prelude::*};

#[derive(GodotClass)]
#[class(init, base=Node)]
struct SttManager {
    stt: Option<Stt>,
    base: Base<Node>,
}

#[godot_api]
impl INode for SttManager {
    fn process(&mut self, _delta: f64) {
        let stt = match &self.stt {
            Some(stt) => stt,
            None => return,
        };

        let transcription = match stt.check_transcribe_result() {
            Some(transcription) => transcription,
            None => return,
        };

        self.base_mut()
            .emit_signal("transcribed", &[Variant::from(transcription)]);
    }
}

#[godot_api]
impl SttManager {
    #[signal]
    fn transcribed(transcription: String);

    #[func]
    fn setup(&mut self, model_path: GString) {
        let project_settings = ProjectSettings::singleton();
        let model_path: String = project_settings.globalize_path(&model_path).into();

        self.stt = Some(Stt::new(&model_path));
        godot_print!("SttManager::setup complete");
    }

    #[func]
    fn start_transcribe(&self, samples: PackedFloat32Array, sample_rate: f64) {
        let stt = match &self.stt {
            Some(stt) => stt,
            None => return,
        };

        let whisper_sample_rate = 16000;
        let samples = stt::resample(samples.to_vec(), sample_rate as usize, whisper_sample_rate);

        stt.start_transcribe(samples)
    }

    #[func]
    fn stereo_to_mono(samples: PackedVector2Array) -> PackedFloat32Array {
        samples.as_slice().iter().map(|vec| vec.x).collect()
    }
}
