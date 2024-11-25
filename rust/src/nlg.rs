use std::sync::Arc;

use anyhow::Result;
use either::Either;
use indexmap::IndexMap;
use mistralrs::{
    Constraint, DefaultSchedulerMethod, DeviceMapMetadata, GGUFLoaderBuilder, GGUFSpecificConfig,
    MistralRs, MistralRsBuilder, ModelDType, NormalRequest, Request, RequestMessage, ResponseOk,
    SamplingParams, SchedulerConfig, TokenSource,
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

    pub fn generate(&self, prompt: &str) -> String {
        let (tx, mut rx) = tokio::sync::mpsc::channel(10_000);

        let request = Request::Normal(NormalRequest {
            messages: RequestMessage::Chat(vec![IndexMap::from([
                ("role".to_string(), Either::Left("user".to_string())),
                ("content".to_string(), Either::Left(prompt.to_string())),
            ])]),
            sampling_params: SamplingParams::deterministic(),
            response: tx,
            return_logprobs: false,
            is_streaming: false,
            id: 0,
            constraint: Constraint::None,
            suffix: None,
            adapters: None,
            tools: None,
            tool_choice: None,
            logits_processors: None,
        });

        self.runner
            .get_sender()
            .unwrap()
            .blocking_send(request)
            .unwrap();

        let response = rx.blocking_recv().unwrap().as_result().unwrap();

        match response {
            ResponseOk::Done(c) => c.choices[0].message.content.as_ref().unwrap().to_string(),
            _ => unreachable!(),
        }
    }
}
