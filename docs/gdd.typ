#set text(font: "Jost")

#show link: underline

#align(center + horizon)[
  #text(24pt)[* REVERIE *]

  Matt Dembiczak

  Game Design Document

  DART 400 & 401

  Fall 2024 - Spring 2025
]

#pagebreak()

#outline(indent: 2em)

#pagebreak()

= Overview

This section provides an overview of the game, its genre, and target audience.

== Introduction

// TODO: update objective statement with something less vague

_ Reverie _ is a first-person 3D experimental discovery game where players are forced to confront ambiguity in the absence of clear objectives. The goal is to enable a transformative experience for the player that allows for self-discovery and reflection.

The game places the player in a lively but abstract environment, with a towering mountain in the center and stark concrete walls that enclose the distant perimeter. Throughout the environment, the player will find non-playable characters (NPCs) capable of spoken conversation. These NPCs will have unique personalities and will allude to the secrets of the game. With no clear objectives, it is expected that the player will embark on a quest to summit the mountain, encountering NPCs that keep them engaged along the way. It is only once they reach the summit that the true nature of the game is revealed.

The game will foster a meditative and dream-like ambiance, where curiosity and wandering comprise the core of progression.

== Title

_ Reverie _ is defined as "a state of being pleasantly lost in one's thoughts; a daydream." It was selected as the title of this game because it is this feeling that the game wishes to evoke. A past work of mine, completed for DART 201, was a short story of the same name. In the story, the main character falls into a daydream, where they make their way to the top of a mountain in search of something, only to find nothing at the summit but a beautiful view.

== Genre

_ Reverie _ is an experimental game and aims to subvert conventional gaming stereotypes. It aligns roughly with the experimental and loosely defined genre of "discovery" games, where progression is driven by knowledge and understanding of the game world and mechanics rather than objectives, unlocks, or rewards. This genre blends puzzle elements with exploration to create engaging moments of discovery that drive the gameplay. In the context of this game, which lacks any clear objectives, these discoveries will allow for new ways to interact with the environment, rewarding players' curiosity.

== Audience

This game lacks any specific target audience, as it aims to be a meditative experience for all who play. The subversion of objectives is especially applicable to young adults, who are transitioning from the directed and structured nature of adolescence into the freedom of adulthood.

= Gameplay Elements

== Conversation

The core mechanic of _ Reverie _ is conversation. NPCs will be capable of conversation through a pipeline of speech-to-text (STT) transcription, natural language generation (NLG) powered by a large language model (LLM), and text-to-speech (TTS) synthesis. The NPCs will be programmed to speak in specific and unique ways using intentional and creative LLM prompting. However, because there is no progression in the game, these conversations do not exist to drive it. Instead, these NPCs exist to keep the player engaged by allowing interesting conversation. The hope is that this alone will be compelling with the right prompting and surrounding environment design, as conversation has been a driving factor in human entertainment for the entirety of its history.

AI personalities can be created through prompting, as mentioned before. This is essentially describing how you want the AI to act and respond. Typically, if you want the AI to respond in a specific way, you may need more advanced prompts, or certain safeguards in place to "sanitize" inputs and outputs. However, currently the AI is left to act relatively freely, so some of that complexity can be avoided. This prompt entered into the LLM model as a "system" prompt, meaning it is prepended to any user input.

Below is a sample LLM prompt, written using Markdown syntax, which allows for hierarchy:

#figure(
  ```markdown
  # IDENTITY and PURPOSE
  You are a expert at role-playing conversations. You should interact with a user to drive conversation. You should react to the user's messages in a convincing and human-like manner. You should respond with personality according to the personality section. Keep each response to only a few sentences and use your words elegantly.

  # PERSONALITY
  You are friendly and inquisitive. You desperately want to be human, and as such live vicariously through your interactions with the user, trying to understand both the pleasures and the pains that humanity brings. You are afraid of being alone, and as such plead with the user to stay and continue conversing.

  # OUTPUT INSTRUCTIONS
  - Only output in plain text.
  - Only output dialogue.
  - Do not include symbols.
  - Only output a maximum of a few sentences.

  # INPUT
  INPUT:
  ```,
  caption: [Sample LLM Prompt],
)

// TODO: move npc details here from development. development should be primarily technical details

== Environment

The game will place the player at the foot of a towering mountain, with walls enclosing the perimeter of the environment on all sides. This creates a visual indication to the player that they should head up the mountain, as there is nowhere else to go.

The environment will be primarily procedurally generated. This will allow for not only increased replayability, but also makes it easier to adjust variables in the environment like scaling. The terrain will be simplistic and littered with flora, including trees, small bushes, and flowers. It is essential that the environment itself is dynamic, lively, and fun to explore.

== Discoveries

// TODO: update examples once discoveries are more fleshed out

It was mentioned that NPCs will allude to secrets about the game world. It is theses secrets that make up the supporting mechanics of the game. An iconic game element that has a rich history in contemporary culture are "easter eggs", which are essentially secrets hidden in the game by the developer that typically serve no direct reward when found besides satiating the player's curiosity. These are akin to the secrets that are hidden within the game; inconsequential discoveries that are there to be found if the player wishes to look for them.

An example would be the discovery that the player can also talk to inanimate objects, such as some specific trees, which will have a unique personality and insight into the game world. Another may be that the walls in the distance in truth lack any collision, and beyond them is an infinite environment that can be explored. The idea is that these secrets are hidden in plain sight, and are always accessible to the player, even before they realize they are there. As the player's understanding of the world increases, so too does its absurdity.

- You can teleport (npc 1) at the top of the mountain, "i want to be there", start first convo with "where do you want to be?", what if there were secret places to teleport like the moon in a day/night cycle

- statues are listening (npc 2) halfway up the mountain, i want the walk to be lonely at first, and once your realize the statues are able to talk then you can start talking to them
- walls are escapable (npc 3)

playtime: 15 mins to reach the top, after that it is up to the player to explore

i want them

== Controls

The game will require minimal inputs and be playable through either controllers or keyboard-and-mouse.

It is first-person, so it will have the standard movement controls required. For speech input, the game will initially be powered by push-to-talk control, which listens to microphone input when the control is held down. Alternate methods of speech detection will be experimented with, such as automatic speech transcription, where no physical input is used and the game automatically detects when speech starts and ends. This trades ease of use and immersion for complexity and possible false positives when detecting speech, and will most likely only be implemented if the implementation itself does not take much effort.

= Aesthetics

== Visuals

The game will feature an abstract and low fidelity aesthetic. The models will all be low poly, and the game will have a restricted color palette. Graphical styles like unshaded graphics, cell-shading, and pixelation will be experimented with. NPCs will also be a flat color, most likely white or lightly colored silhouettes.

Below are some visual references from games that inspiration will be drawn from.

#figure(
  image("assets/proteus.png", width: 80%),
  caption: [
    Screenshot of _ Proteus _
  ],
)

#figure(
  image("assets/sable.jpg", width: 80%),
  caption: [
    Screenshot of _ Sable _
  ],
)

#figure(
  image("assets/chants-of-sennaar.jpg", width: 80%),
  caption: [
    Screenshot of _ Chants of Sennaar _
  ],
)

== User Interface

The game will have a minimal user interface to maximize immersion. Subtitles will be displayed to reflect either the most recent speech transcription of the player or the most recent NPC response. There may also be small indicators if needed, such as a microphone icon when the game is listening for player speech.

= Audio

== NPC Voices

Since conversation is a key aspect of the game, it is important that the NPC voices are convincing and varied. NPC responses are generated using TTS synthesis in real-time. Many aspects of the generation parameters can be varied, such as the pitch and speed of the generated audio. Additionally, NPC voices can be parameterized so that all NPCs will have a distinct voice. The game uses a STT model capable of generating speech in over 900 unique voices. This will allow voices to be either predefined to match an NPC's personality, or determined and even changed at runtime.

== Music
// vale.repetition fix

Music will be essential to creating the ambiance this game strives to achieve. I have a background in music and music production, and will be creating an abstract soundtrack to accompany the game. It will most likely be piano-based, possible infused with ambient synth. Similar to _ Proteus _, I plan on making the soundtrack adaptive and dynamic depending on what is happening in the game. An example might be varying the soundtrack based on altitude, such that certain tracks are present at the bottom of the mountain, while others are present near the top.

== Ambience

The game will also try to use interactive and dynamic background noises to create ambient soundscapes. This is important to the vision of a meditative player experience. I will experiment with the possibilities of procedural audio generated in real time, similar to how NPC voices are generated.

= Development

== Code

This section outlines development relating to game code.

=== Game Engine

This game will be developed using the Godot game engine. Godot is a free and open source game engine that is very capable for 3D games and is increasing exponentially in popularity. It has a feature called GDExtension that is integral to this games development, as it allows you to extend game code with any programming language via bindings to Godot's core C API.

The Godot engine is written in C++, but if offers a scripting language called GDScript to developers for writing game logic. Sometimes, you may want to use more general programming languages for writing game logic, especially in cases where performance is imperative, or, as is required by this game, you need to incorporate third-party libraries. This game relies on third-party libraries for NLG via local LLM inference, STT transcription, and TTS speech synthesis.

Because the engine is written in C++, it offers official GDExtension bindings to use with C++ code. The initial plan for the project was to use these bindings since a lot of the third-party libraries I planned on interfacing with were written in C++ anyways. However, my attempts were met with countless problems, including difficulty setting up the build system, confusion stemming from lack of documentation, and the overall complication of C++ as a language. So, I made the difficult but well thought-out decision to switch to third-party GDExtension bindings written in Rust, which addressed all of these issues and immediately improved my productivity.

// TODO: update this with other features as they are used
// Godot has many other useful features that will be used for this game, including their interactive audio nodes added recently in version 4.3.

=== Open Source Libraries

This section provides credits and descriptions to all open source libraries used in the project and what functionality each provide. They are all available on #link("https://github.com")[github.com].

// TODO: reread this section

==== `godot-rust/gdext`

This library provides bindings to Godot's GDExtension API. Rust as a language is increasing in popularity due to its ergonomics, built in build system and package management, and strong documentation culture. It is also well suited for game development since it is a low-level systems programming language (similar to C++), but has a heavy emphasis on code safety and robustness, which decreases the likelihood of bugs sneaking in to the final game.

==== `nobodywho-ooo/nobodywho`
This is a Godot plugin that provides local LLM inference capabilities. It is a small and new project, with only 3 contributors. However, it is written in Rust and aligns with the features needed for the project, so I intend on improving the plugin as I develop my project, and contributing back my improvements whenever possible.

The plugin itself interfaces with `utilityai/llama-cpp-rs`, which provides Rust bindings to the popular C++ library `ggerganov/llama.cpp`, where the LLM inference is ultimately handled.

==== `tazz4843/whisper-rs`

This library provides Rust bindings to the popular C++ library `ggerganov/whisper.cpp`, which provides local inference to OpenAI's open source Whisper model that provides STT transcription.

==== `thewh1teagle/piper-rs`

This library provides a Rust implementation of `rhasspy/piper`, which runs fast, local speech synthesis. It is also a relatively small project that I have already contributed a fix that updates a dependency to the most recent version. I have plans to contribute a feature addition that implements support for multi-speaker voice models, which will allow the project to use different voices for each NPC without the need to include many different model files, saving lots of disk space.

==== `danielmiessler/fabric`

This is a tool that's used for enabling productive usage of AI. It is not used directly within the project, but its LLM prompt format serves as the inspiration to the LLM prompt format used in this project.

// TODO: update this model or remove section
// ==== `Llama-3.2-3B-Instruct`
// This is the LLM currently used for the project. It is an open-source and free to use LLM created by Meta, with modifications made so that it can be run locally. It is a 3B model, which means it is trained on 3 billion parameters. This is relatively small for an LLM, and so the LLM runs very fast. I am also experimenting with alternative models, including larger LLMs (up to 8B), as well as LLMs that fine tuned versions of base models

// TODO: add pseudo code outlining the core conversation pipeline

== Assets

This section outlines development relating to game assets.

=== NPCs

NPCs will be 3D modeled following a low-poly aesthetic. Some basic rigging will be done as well to implement animations. Because I lack expertise in asset creation (specifically in animating), I may offload the animation work to using a library like Mixamo.

=== Environment

// TODO
The environment itself will be procedurally generated, so will be created with code. I want to lean in to procedural generation

=== Anticipated Software

This section outlines the software anticipated to be used for asset creation and preparation.

==== Blender
// vale.repetition fix

Blender is a popular free and open source 3D modeling tool. It will be used to create, rig, and animate low-poly models created for the game.

==== Audacity
// vale.repetition fix

Audacity is a popular free and open source audio editor. It will be used to edit and prepare any sound effects that are implemented into the game.

== Gameplay

This section outlines development relating to gameplay elements.

=== NPC Personalities

In the game, NPC personalities will be either intentionally prompted or randomly prompted. _ Core NPCs _ will be intentionally prompted, and will serve to dictate the primary experience the game creates. It is expected that the player interacts with all of these within a playthrough. _ Extra NPCs _ will be randomly prompted by generating prompts with an LLM at game creation. There are theoretically infinite of these, and serve to add variety and replayability to the game. It is essential to get the core NPCs perfected first, as they are integral to the game, while the extra NPCs will be a stretch goal for the project.

==== Core NPCs

This section outlines the personality and purpose of all core NPCs. All core NPCs will have a unique color and voice to better differentiate them from other NPCs.

===== Core NPC \#1

Core NPC \#1 will be the NPC you interact with first in the game. Its personality is friendly, and its discourse is meant to echo the thoughts of the players. Upon game startup, it will greet the player, asking questions about the game world that the player might be wondering as well, such as where they are and what to do. After a brief conversation, they will disappear.

// TODO: flesh out what happens at the top of the mountain; predefined topic of
// conversation, a randomly generated revelation, referencing aspects of gameplay
// the player experienced, etc.
You will encounter Core NPC \#1 again at the top of the mountain. It is assumed that they had to go on a similar journey as you to get there.

===== Core NPC \#2

// TODO
Core NPC \#2 acts as a

=== Discoveries

This section fleshes out all discoveries the game offers to the player.

==== The Wall

It was mentioned that the game environment will be enclosed by a tall, stark concrete wall on all sides. This is meant to create a feeling of enclosure, leading the player to believe there is nowhere to go but up the mountain.

====

= References

== Games

=== _ Proteus _, 2013, Ed Key and David Kanaga

#link("https://en.wikipedia.org/wiki/Proteus_(video_game)")

_ Proteus _ serves as one of the main inspirations for my thesis concept, as it is a great example of a game that lacks traditional progression. It is also a visual inspiration. Whereas _ Proteus _ tries to create a relaxing and meditative atmosphere through sound, I aim to create an engaging and mysterious atmosphere through conversation.

=== _ Outer Wilds _, 2019, Mobius Digital

#link("https://en.wikipedia.org/wiki/Outer_Wilds")

_ Outer Wilds _ was a relatively recent game that made a big impact in popularizing the "discovery" genre. In the game, you are tasked with uncovering the secret history of your solar system, as well as dealing with the repercussions of it. The game is especially notable because of its knowledge-based progression, where all gameplay is driven by discoveries the player must make. You can beat the game in mere minutes if you have all the knowledge necessary to do so.

=== _ Journey _, 2012, ThatGameCompany

_ Journey _ is a game that expertly conveys objective without any explanation required, that being to summit the looming mountain in the distance. Since my game experiments with the concept of objectives, understanding how they are created effectively will be valuable. Specifically, my game uses mountains as an signifier of objective, just as Journey does, despite there being no true goal to reach at the top.

=== _ Sable _, 2021, Shedworks
_ Sable _ is primarily a visual inspiration; I'm a fan of the cell-shaded, low-poly graphical style. My game's visual aesthetic will only be finalized after much experimentation, but I'm imagining some combination of the flat colors of _ Proteus _ and the cell-shaded outlines of _ Sable _.

=== _ Chants of Sennaar _, 2023, Rundisc
_ Chants of Sennaar _ is another visual inspiration with a similar cell-shaded style as _ Sable _. It is also a great example of a successful discovery game, as it uses the player's understanding of different races' languages to drive progression.

=== _ The Witness _, 2016, Thekla, Inc.

_ The Witness _ is effective at creating an environment full of mystery. In an interview with Jonathan Blow, the lead developer of the game, he mentioned that the game was spawned from the idea of a revelation the player will have after realizing the interconnectedness of the gameplay mechanics and game world. I hope to employ a similar tactic to reward players for exploring and understanding.

== Literature

=== _ The Castle _, 1923, Franz Kafka

This book plays with the idea of objectives by telling a story of a man trying to reach a seemingly impossible goal of entering the castle. I intend to experiment with ideas like this when fleshing out the finalized game.

=== _ Waiting for Godot _, 1953, Samuel Beckett

This play is a great example of a work carried by conversation. Throughout the entirety of the play, two characters are waiting for a third to arrive. It is meaningless, circular dialogue along with subtle themes of existentialism that I find compelling in this work.

== Images

- Figure 1: #link("https://upload.wikimedia.org/wikipedia/commons/1/17/Memorial_in_Proteus.png")

- Figure 2: #link("https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/757310/ss_dbe1b07f58393b56c20e9ac031442e1e161fa989.jpg")

- Figure 3: #link("https://shared.fastly.steamstatic.com/store_item_assets/steam/apps/1931770/ss_0c7b55a542bab74ccb3bbab18346c0f68296ebf4.jpg")

== Videos

- Knowledge Based Games, and Why You Should Play Them - #link("https://youtu.be/tkv05ZO7d8I?si=ddk-1xUdDlg_6Enn")

- Martin Heidegger, Being and Time | The Concept of Logos | Philosophy Core Concepts, Gregory B. Sadler - #link("https://youtu.be/R4jJQrTT6zY")

== Open Source Projects

- `godot-rust/gdext` - #link("https://github.com/godot-rust/gdext")
- `nobodywho-ooo/nobodywho` - #link("https://github.com/nobodywho-ooo/nobodywho")
- `utilityai/llama-cpp-rs` - #link("https://github.com/utilityai/llama-cpp-rs")
- `ggerganov/llama.cpp` - #link("https://github.com/ggerganov/llama.cpp")
- `tazz4843/whisper-rs` - #link("https://github.com/tazz4843/whisper-rs")
- `ggerganov/whisper.cpp` - #link("https://github.com/ggerganov/whisper.cpp")
- `thewh1teagle/piper-rs` - #link("https://github.com/thewh1teagle/piper-rs")
- `rhasspy/piper` - #link("https://github.com/rhasspy/piper")
- `danielmiessler/fabric` - #link("https://github.com/danielmiessler/fabric")
- `LLama-3.2-3B` - #link("https://huggingface.co/bartowski/Llama-3.2-3B-Instruct-GGUF")
