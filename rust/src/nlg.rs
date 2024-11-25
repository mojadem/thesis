use std::sync::Arc;

use anyhow::Result;
use mistralrs::{
    DefaultSchedulerMethod, DeviceMapMetadata, GGUFLoaderBuilder, GGUFSpecificConfig, MistralRs,
    MistralRsBuilder, ModelDType, SchedulerConfig, TokenSource,
};

pub struct NlgRunner {
    runner: Arc<MistralRs>,
}

impl NlgRunner {
    // TODO: add model path as parameter
    pub fn new() -> Result<Self> {
        let loader = GGUFLoaderBuilder::new(
            None,
            None,
            "bin/".to_string(),
            vec!["model.gguf".to_string()],
            GGUFSpecificConfig {
                prompt_batchsize: None,
                topology: None,
            },
        )
        .build();

        let pipeline = loader.load_model_from_hf(
            None,
            TokenSource::CacheToken,
            &ModelDType::Auto,
            &mistralrs::best_device(false).unwrap(),
            true,
            DeviceMapMetadata::dummy(),
            None,
            None,
        )?;

        let runner = MistralRsBuilder::new(
            pipeline,
            SchedulerConfig::DefaultScheduler {
                method: DefaultSchedulerMethod::Fixed(5.try_into().unwrap()),
            },
        )
        .build();

        Ok(Self { runner })
    }
}
