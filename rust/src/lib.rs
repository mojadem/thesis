mod common;
mod map;
mod spawn;
mod stt;
mod tts;
mod worker;

use godot::prelude::*;

struct ThesisExtension;

#[gdextension]
unsafe impl ExtensionLibrary for ThesisExtension {}
