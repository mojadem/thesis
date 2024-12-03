use std::{
    sync::{
        mpsc::{self, Receiver, Sender},
        Arc,
    },
    thread,
};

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
    tx: Sender<String>,
    rx: Receiver<String>,
}

fn generate(runner: &Arc<MistralRs>, prompt: &str) -> String {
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

    runner.get_sender().unwrap().blocking_send(request).unwrap();

    let response = rx.blocking_recv().unwrap().as_result().unwrap();

    match response {
        ResponseOk::Done(c) => c.choices[0].message.content.as_ref().unwrap().to_string(),
        _ => unreachable!(),
    }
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

        let (tx, rx) = mpsc::channel();

        Ok(Self { runner, tx, rx })
    }

    pub fn start_generation(&self, prompt: String) {
        let runner = self.runner.clone();
        let tx = self.tx.clone();

        thread::spawn(move || {
            let response = generate(&runner, prompt.as_str());
            tx.send(response).unwrap();
        });
    }

    pub fn check_generation(&self) -> Option<String> {
        match self.rx.try_recv() {
            Ok(text) => Some(text),
            Err(mpsc::TryRecvError::Empty) => None,
            Err(mpsc::TryRecvError::Disconnected) => panic!(),
        }
    }
}
