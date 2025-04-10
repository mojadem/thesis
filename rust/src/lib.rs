mod common;
mod core;
mod map;
mod map_params;
mod spawn;
mod stt;
mod tts;

use godot::prelude::*;

struct ThesisExtension;

#[gdextension]
unsafe impl ExtensionLibrary for ThesisExtension {}
