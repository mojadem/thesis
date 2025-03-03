use crate::core::stt::{self, Stt as SttCore};
use godot::{classes::ProjectSettings, prelude::*};

#[derive(GodotClass)]
#[class(no_init)]
struct Stt {
    stt: SttCore,
}

#[godot_api]
impl Stt {
    #[func]
    fn create(model_path: GString) -> Gd<Self> {
        let project_settings = ProjectSettings::singleton();
        let model_path: String = project_settings.globalize_path(&model_path).into();

        Gd::from_object(Self {
            stt: SttCore::new(&model_path),
        })
    }

    #[func]
    fn transcribe(&self, samples: PackedFloat32Array, sample_rate: f64) -> GString {
        let whisper_sample_rate = 16000;
        let samples = stt::resample(samples.to_vec(), sample_rate as usize, whisper_sample_rate);

        self.stt.transcribe(samples).into()
    }
}
