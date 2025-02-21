mod core;
mod map;
mod stt;
mod tts;

use godot::{classes::ProjectSettings, prelude::*};

struct ThesisExtension;

#[gdextension]
unsafe impl ExtensionLibrary for ThesisExtension {}
