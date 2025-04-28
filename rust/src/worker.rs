use std::{sync::mpsc, thread};

pub struct Worker<S, R>
where
    S: Send,
    R: Send,
{
    tx: mpsc::Sender<S>,
    rx: mpsc::Receiver<R>,
}

impl<S, R> Worker<S, R>
where
    S: Send + 'static,
    R: Send + 'static,
{
    pub fn new<F>(computation: F) -> Self
    where
        F: Fn(S) -> R + Send + 'static,
    {
        let (s_tx, s_rx) = mpsc::channel::<S>();
        let (r_tx, r_rx) = mpsc::channel::<R>();

        thread::spawn(move || {
            while let Ok(request) = s_rx.recv() {
                let result = computation(request);
                r_tx.send(result).unwrap();
            }
        });

        Self { tx: s_tx, rx: r_rx }
    }

    pub fn start(&self, input: S) {
        self.tx.send(input).unwrap();
    }

    pub fn check_for_result(&self) -> Option<R> {
        match self.rx.try_recv() {
            Ok(result) => Some(result),
            Err(mpsc::TryRecvError::Empty) => None,
            Err(mpsc::TryRecvError::Disconnected) => panic!(),
        }
    }
}
