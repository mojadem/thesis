mod core;
mod map;
mod stt;
mod tts;

use godot::prelude::*;

struct ThesisExtension;

#[gdextension]
unsafe impl ExtensionLibrary for ThesisExtension {}
