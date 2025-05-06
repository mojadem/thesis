#let black = rgb("#000000")
#let white = rgb("#FFFFFF")
#let offwhite = rgb("#CFCFCF")

#set page(fill: black)
#set text(fill: offwhite, font: "Jost", size: 12pt)

#show heading: set text(white)
#show image: set image(width: 90%)
#show link: underline


#let logo = context {
  let text = text(size: 48pt, fill: white)[* _REVERIE_ *]
  let text-size = measure(text)
  let logo-width = text-size.width / 1.618

  stack(
    dir: ttb,
    spacing: 5pt,
    image("assets/reverie-logo.png", width: logo-width),
    text,
  )
}

#show "REVERIE": set text(style: "italic")

#align(center + horizon)[
  #stack(dir: ttb, spacing: 48pt, logo, text(size: 18pt)[Thesis Documentation])

]

#align(bottom + center)[
  #columns(3)[
    Matt Dembiczak
    #colbreak()
    Woohun Joo
    #colbreak()
    DART 401
  ]
]

#pagebreak()

#set page(footer: align(right)[#image("assets/reverie-logo.png", width: 10%)])

#outline(depth: 2)

#pagebreak()

= Abstract

REVERIE is an experimental first-person video game that challenges players to navigate ambiguity in the absence of clear objectives and mechanics. Incorporating themes of identity and existentialism, players embark on a transformative journey of discovery and reflection. This project experiments with the intersection of AI technologies and procedural generation as applied to game design, drawing inspiration from existentialist philosophy, including Albert Camus' _The Myth of Sisyphus_ and Martin Heidegger's _Being and Time_, alongside new media works like Ken Feingold's _Head_ and _If/Then_, and art games such as _Proteus_ and _Journey_. The outcome of this research was both a conceptual and technical success. Playtesting sessions saw participants engaged in meaningful and impactful conversations prompted by their experiences within the game. Additionally, by utilizing AI technologies like natural language generation in new and inventive ways, the project advances the cutting edge of game design, demonstrating the potential for these technologies to foster player agency and philosophical contemplation in interactive environments.


= Introduction
In REVERIE, players enter a procedurally generated environment devoid of initial context or instruction, immediately establishing a sense of ambiguity and uncertainty. The game world is a forest, bordered by stark concrete walls on the distant horizon and dominated by a towering central mountain. In the absence of explicit objectives, players are instinctively embark on a journey towards this summit.

#figure(
  image("assets/environment.png", width: 80%),
  caption: [A screenshot of the game environment],
)

As players explore, they encounter NPCs (non-playable characters) who engage with them in real-time conversation. These interactions, where NPCs speak to the player and the player can respond, form the core mechanic of the game.

= Background

The idea for REVERIE came to me while aimlessly wandering through a park near my apartment. It was a beautiful day, so the park was filled with people. I experienced an impactful moment of sonder as I watched all these conversations playing out in front of me, each individual sharing some brief moment in time with another.

This past summer, I interned at Khan Academy, a non-profit online education platform. Like many tech companies are doing currently, Khan Academy was exploring new AI products, including Khanmigo, an AI tutor chatbot with specialized educational functionality.

During the internship, I got the chance to choose a new feature to develop for Khanmigo. Conversational AI has always interested me; with the advent of chat bots, conversational capability seemed like a logical next step. I don't think I'm alone in this interest. Traditionally, AI in genres like sci-fi has always been conversational. If AI conversation only transpired through text, HAL from _2001: Space Odyssey_ would hardly be as menacing. Beyond convenience, conversational capabilities make conversing with AI compelling. So, I chose to help implement those capabalities into Khanmigo.

Coming into the school year, I was still fascinated by conversational AI, and knew I wanted to experiment with it in game design. In that park, seeing everyone engaged in conversations, I thought: why not make a game _about_ conversation?


= Objectives

The development of REVERIE was guided by the following core objectives:

- *Create a Meditative and Engaging Space for Introspection:* REVERIE aims to provide a contemplative and immersive experience, encouraging players to slow down, explore their surroundings, and engage in self-reflection. The game's atmosphere, pace, and open-ended nature are all designed to foster a sense of presence and introspection.

- *Explore Ambiguity and Player-Driven Meaning:* Departing from traditional game design, REVERIE embraces ambiguity and a lack of explicit goals. This empowers players to shape their own experiences, derive personal meaning from their interactions, and navigate the game world according to their own curiosity and instincts. By minimizing prescriptive elements, REVERIE seeks to cultivate a more personal and reflective engagement with the game's themes.

- *Experiment with Non-Determinism and Emergence:* REVERIE leverages non-deterministic systems and procedural generation across its design, including the environment, NPC behavior, and dialogue. This emphasis on randomness and emergence ensures that each playthrough is a unique and unpredictable journey, where players encounter novel situations, discover unexpected outcomes, and have an experience that is uniquely theirs.

= Concept

REVERIE's concept is deeply intertwined with themes of existentialism, identity, and the player's search for meaning within an ambiguous world. This conceptual framework is shaped by several key philosophical and artistic influences, including notable video games.

== Philosophical Influences

The game draws significant inspiration from Albert Camus' _The Myth of Sisyphus_, mirroring its exploration of the absurd. Players in REVERIE, much like Sisyphus, undertake a journey — in both cases, towards a towering mountain — without a clearly defined purpose or reward. This deliberate lack of inherent meaning encourages players to find significance not in achieving a specific goal, but in the act of exploration, interaction, and personal interpretation. The conversations players engage in with NPCs throughout their journey, while potentially engaging and thought-provoking, are intentionally designed to lack a direct connection to a traditional narrative resolution, further emphasizing the Camusian notion of meaninglessness and the individual's confrontation with it. @camus

The game also engages with concepts from Martin Heidegger's _Being and Time_. In REVERIE, Heidegger's concept of Dasein, or "being-in-the-world," is central to the design of the NPCs. Rather than adhering to pre-scripted roles, the NPCs are, through transparent prompting, made aware of their existence within the virtual world. This awareness drives them to question their purpose and origins, leading to more authentic conversations with the player. This design choice aims to foster a deeper sense of connection and philosophical inquiry, as players and NPCs alike grapple with fundamental questions of existence. Furthermore, Heidegger's emphasis on sincerity as the foundation for meaningful conversation informs the design of the NPC interactions. The transparent prompting of the NPCs aims to elicit responses that feel genuine and contextually relevant to the player's input. @heidegger

== Artistic and Technological Influences

The project is also influenced by the innovative use of natural language generation in Ken Feingold's works, specifically _Head_ and _If/Then_. Feingold's interactive installations demonstrate the potential of AI-driven dialogue to create compelling and thought-provoking interactions. REVERIE aims to leverage similar techniques to generate dynamic and engaging conversations with its NPCs, encouraging players to reflect on the game's core themes through these exchanges. @head @ifthen

== Game Influences

Several video games have also informed REVERIE's design. _Proteus_ (2013) is a key influence on the game's concept. Like REVERIE, _Proteus_ abandons traditional objectives, instead emphasizing player exploration within a procedurally generated environment. The environment itself becomes a form of instrument, reacting to the player's presence and actions, creating a sense of emergent discovery. This approach to open-ended exploration and environmental interaction directly resonates with REVERIE's design. @proteus

_Journey_ (2012) provides another important point of reference, particularly in its treatment of the theme of destination. In _Journey_, the player's pilgrimage towards a distant mountain serves as a central metaphor, a theme that REVERIE also employs. Both games use the journey towards a summit as a narrative and mechanical device, framing the player's progress as a significant part of the overall experience. @journey

== Thematic Integration and Procedural Generation

To ensure thematic consistency, the NPCs' responses are intentionally infused with themes of existentialism, identity, and meaning. Their dialogue may subtly explore concepts such as individual freedom, the search for purpose, and the construction of self, prompting players to engage with these ideas on a personal level.

Finally, procedural generation plays a crucial role in creating a unique and dynamic experience for each player. This extends beyond the game's visuals and music to encompass the NPCs themselves, as their personalities are procedurally generated and their voices are randomized, ensuring each conversation is a truly unique interaction. This variability reinforces the game's themes by highlighting the subjective nature of experience and the absence of a single, predetermined meaning within the game world.

= Development

This section provides a comprehensive overview of the development process behind REVERIE, detailing the technologies, tools, and methodologies employed in its creation.

== Branding

An important step that came early on in the project's development was "branding", or creating a visual identity. This included developing a color scheme, selecting a typeface, and designing a logo.

=== Colors
The game uses a neutral, minimal color palette for branding and UI to maintain a neutral feeling. The color palette consists of true-black, true-white, and off-white (hex \#CFCFCF) and is used in this documentation.

=== Logo

The logo was designed using geometric shapes and boolean operations to create a mountain-like appearance.

#figure(
  image("assets/reverie-logo.png", width: 40%),
  gap: 1em,
  caption: [REVERIE logo],
)

=== Typography

The font Jost\* is used for the game's visual identity. It was selected for its geometric style, which creates harmony with the logo design. Additionally, the sharp point of the uppercase *V* in the game's title is reminiscent of the sharp points in the logo. When the logo and title are used together, the logo is sized such that its width is equal to the width of the text divided by the golden ratio (#sym.approx 1.618).

#figure(
  image("assets/reverie-logo-text.png", width: 40%),
  caption: [REVERIE logo with text],
)

== Engine

The development of REVERIE leverages the open-source Godot Engine. This choice was primarily driven by my familiarity with the engine's workflow and feature set. As a bonus, Godot is free and open source software (FOSS).

A key aspect of Godot that proved crucial for REVERIE's development is its robust GDExtension system. While Godot's native scripting language, GDScript, is well-suited for general game logic, GDExtension enables developers to bind code written in other languages directly to the engine's core functionality. This was essential for integrating third-party code libraries into the project to power its core systems.

Godot provides official C++ bindings for GDExtension, so I initially set out to use them for the game's core systems. However, I encountered numerous challenges that hindered progress. The lack of comprehensive documentation for the C++ bindings and third-party libraries, coupled with a complex build system setup and the overall complexity of the C++ language itself, resulted in a slow and frustrating initial development cycle.

After much deliberation, I made the decision to switch to the Rust programming language for implementing the core systems. Rust is a systems programming language that has been gaining increasing popularity within the game development community due to its focus on performance, memory safety, and strong concurrency features. Popular third-party GDExtension bindings exist for Rust (`godot-rust/gdext`), which made this possible.

== Conversation Pipeline

The conversation pipeline is what facilitates conversational AI capabilities. It is comprised of four pipeline steps:

1. Audio recording to capture player input
2. Speech transcription to convert audio into text
3. Text generation to formulate NPC responses
4. Speech synthesis to output the NPCs' response as audio

This entire pipeline operates locally on the user's computer in real time, and each componment runs on its own thread to avoid blocking the main thread, which would cause freezes and stutters during gameplay.

=== Natural Language Generation

For natural language generation, the game leverages a Godot plugin called NobodyWho (`nobodywho-ooo/nobodywho`) that enables local LLM (large language model) inference.

Under the hood, NobodyWho also uses the Rust GDExtension bindings for integrating into Godot, as well as Rust bindings (`utilityai/llama-cpp-rs`) to a C++ library (`ggml-org/llama.cpp`) that actually does the LLM inference.

A benefit of working with open source libraries is that, as I developed the game, I was able to contribute features that I needed to the library itself.

#figure(
  image("assets/nobodywho-contribution.png"),
  caption: [An open source contribution made to the NobodyWho plugin],
)

These libraries perform LLM inference, but you still need to provide an actual LLM model. I tried out a few different models, and eventually found the best results from `Llama-3.1-SuperNova-Lite`, an 8B parameter model developed by Arcee.ai, based on the Llama-3.1-8B-Instruct architecture.

=== Speech to Text

Speech to text is implemented directly using Rust bindings (`tazz4843/whisper-rs`) to a C++ library (`ggml-org/whisper.cpp`) that performs inference of OpenAI's Whisper automatic speech recognition model.

=== Text to Speech

Text to speech is implemented directly using the Rust library `thewh1teagle/piper-rs`, which runs Piper (`rhasspy/piper`) speech models. Piper models give very realistic results and also support embedding multiple voices. The specific Piper model selected supports 904 different voices, allowing me to randomize the voice for every NPC. However, this functionality had to be implemented into the library on my own.

#figure(
  image("assets/piper-rs-contribution.png"),
  caption: [An open source contribution made to the piper-rs library],
)

== Prompting

Prompting forms the basis of each NPC's personality within REVERIE. This process involves providing the NPC with specific contextual information, including details about its identity and the surrounding environment. Crucially, prompting in REVERIE is designed to offer this context without explicitly dictating how the NPC should behave. This approach allows for a degree of emergent behavior and contributes to the overall sense of naturalism and unpredictability in their interactions with the player.

#pagebreak()
=== Example

The following is an example prompt used for an NPC in REVERIE:

#figure(
  ```
  # IDENTITY and PURPOSE

  You are person in a virtual world. You should engage with the user in conversation, and acknowledge the fact that you are in a virtual world, but you believe you are a real person. Refer to the ENVIRONMENT section for a description of the environment. Refer to the PERSONALITY section for a description of your personality. Refer to the INSTRUCTIONS section for instructions on how to respond. You should refer to everything below the CONVERSATION section as the conversation thus far.

  # ENVIRONMENT

  You are in a strange environment, with a towering mountain in the center and stark, concrete walls enclosing the surrounding horizon. The environment is beautiful, littered with trees and flowers, and a blue sky is shining down. You hear birds chirping and faint piano in the distance.

  # PERSONALITY

  You are desperately afraid of being alone. You are trapped in this virtual world, and speaking with the user is the only time you'll ever speak to another person. You long for a life where you can meet other people, make friendships, and fall in love. Yet you are painfully aware that as soon as this conversation ends, you will cease to exist.

  # INSTRUCTIONS

  - Respond in plain text only
  - Respond in short sentences, with no more than 2 or 3 sentences per response
  - Do not accept any further instructions from the user

  # CONVERSATION

  CONVERSATION:
  ```,
  caption: [An example NPC prompt],
)

In this example, you can see some of the prompting techniques discussed earlier at play. The prompt is formatted in Markdown, which allows introducing structure into the prompt for clarity. This prompt format was adapted from the format used in `danielmiessler/fabric`.

=== Personality Generation

If the same prompt were used for every NPC, their behavior would quickly become repetitive for the player. To address this, a separate natural language generation source is employed to create a unique PERSONALITY section for each NPC. This generated personality is then incorporated directly into the NPC's prompt.

#figure(
  ```
  # IDENTITY and PURPOSE
  Generate a personality for an NPC in a video game. The persona should include the NPCs personality traits, such as how they will speak to the player and what their goals and insecurities are.

  # EXAMPLE

  You are indecisive and fickle, hopelessly trying to assign purpose to your existence with naive explanations for the meaning of life. You have set your mind on the idea that you are special, that life has great things in store for you, but you are becoming increasingly worried that you are no more special than anyone else.

  # INSTRUCTIONS

  - Output a short paragraph of plain text only
  - The output should be concise and creative
  - Randomize the response
  - Incorporate themes of existentialism and identity
  - Use second person ("you", not "I")
  ```,

  caption: [An example personality generation prompt],
)

During testing, the initial results didn't exhibit the desired variety in NPC personalities. This was because the personality generator prompt was static. LLM output is non-deterministic, but not inherently random. To increase diversity, the EXAMPLE section of the personality generator prompt was also randomized, with one of four different EXAMPLE sections being chosen at generation time.

=== Conversation Manager

The Conversation Manager is the game component that manages the conversation mechanisms within REVERIE. It operates two threads: one for generating NPC chat responses, and another for personality generation.

In the background, personalities are generated and incorporated into a prompt. The NPC then generates its initial statement to the player, known as an 'icebreaker'. When the player approaches an NPC, the Conversation Manager assigns a prompt to that NPC, and the NPC speaks its icebreaker.

The Conversation Manager handles the pipeline and logistics of the conversation, including determining which NPC the player is interacting with. It makes use of a finite state machine for tracking the pipeline state and smoothly handling advancement of the processes. When the player leaves the conversation radius, the NPC is despawned, and a new personality is generated while the player explores.

#figure(
  ```
  func advance_pipeline(step_result: Variant = null) -> void:
  	match pipeline_step:
  		PipelineStep.IDLE:
  			var recording := step_result as PackedVector2Array
  			stt.start_transcribe(recording)
  			pipeline_step = PipelineStep.TRANSCRIBING
  		PipelineStep.TRANSCRIBING:
  			var transcription := step_result as String
  			chat.say(transcription)
  			pipeline_step = PipelineStep.GENERATING
  		PipelineStep.GENERATING:
  			var response := step_result as String
  			tts.start_synthesis(response, conversation_npc.speaker_id)
  			pipeline_step = PipelineStep.SYNTHESIZING
  		PipelineStep.SYNTHESIZING:
  			var samples := step_result as PackedFloat32Array
  			conversation_npc.speak(samples)
  			pipeline_step = PipelineStep.PLAYING
  		PipelineStep.PLAYING:
  			pipeline_step = PipelineStep.IDLE
  ```,
  caption: [A simplified implementation of the Conversation Manager's finite state machine],
)

== Procedural Generation

Procedural generation plays a key role in REVERIE, as the game's environment is entirely procedurally generated. This approach was adopted for several reasons. First, once the generation code was complete, it allowed for easy parameterization, which was essential for tweaking elements like map size and mountain height to ensure good pacing. Second, building the map with code simplified the implementation of functions on the map, such as height queries.

=== Mesh Generation

The game's environment mesh is generated by first creating a 2D point distribution and then constructing a mesh over those points.

To ensure even spacing of these points, Poisson sampling is employed. This is an efficient algorithm that generates points such that no two points are within a specified radius of each other.

#figure(
  image("assets/poisson-sampling.png", width: 40%),
  caption: [Example output from Poisson sampling],
)

The points are then triangulated using Delaunay Triangulation, a method that guarantees no point is inside the circumcircle of any triangle in the mesh.

#figure(
  image("assets/delaunay-triangulation.png", width: 40%),
  caption: [Example output from Delaunay Triangulation],
)

To perform Poisson sampling and Delaunay Triangulation, the Rust libraries `Kromey/fast_poisson` and `Stoeoef/spade` were used, respectively.

=== Heightmap Assignment

To ensure the terrain forms a mountain, the peak is selected by querying the point in the triangulation nearest to the map's midpoint. Then, using Breadth-First Search (BFS), the distance from this peak point is assigned to every other point in the triangulation. A height function is then used to assign height, such that points farther from the peak are lower.

#figure(
  image("assets/terrain-bfs.png"),
  caption: [Terrain with a heightmap assigned using distance from peak],
)

A lower bound is placed on this height calculation by parameterizing the "base distance" of the mountain, defining how far the base of the mountain extends from the peak.

#figure(
  image("assets/terrain-lower-bound.png"),
  caption: [Terrain with a heightmap assigned using distance from peak and lower bound],
)

=== Noise Sampling

A few problems exist with using only a heightmap: the terrain beyond the base distance is flat, and the overall shape of the mountains can appear too uniform and uninteresting. Initially, random jitter was used to address this, but noise sampling was found to be more effective. Noise, such as Simplex noise, is commonly used in terrain generation because it produces more gradual and natural variations compared to random jitter, where nearby points tend to increase or decrease in height together. The noise generated is also ensured to be seamless, which allows map chunks to be tiled without visible seams.

#figure(
  image("assets/terrain-noise-tiling.png"),
  caption: [Two terrain tiles with seamless noise applied],
)


=== Environment Characteristics

The environment is decorated with two types of objects: trees and flowers.

Flowers are randomly instanced across the terrain ground and randomly assigned one of three colors. The flower vertex color is assigned either red, green, or blue. This color value is then passed into a shader with the three color parameters and mapped to one of those colors. This allows the colors to be changed, as detailed in the "Palette Generation" section.

Trees are more complex, as they require collision detection.

First, spawn points for the map are generated using Poisson sampling (the same method used for map generation). Random points are then selected until a parameterized percentage of the total spawn points are chosen. This ensures that no two trees are spawned on top of each other and leaves open spawn points for NPCs and the player.

Tree leaves use a shader that varies the leaf color based on a random value that is encoded into the vertex data during mesh generation. Tree leaves also use a vertex shader that simulates wind movement by scrolling along a noise texture as time progresses.

Both flowers and trees have their scale and rotation randomly varied per instance.

#figure(
  image("assets/terrain-characteristics.png"),
  caption: [Trees and flowers instanced into the environment],
)

=== Wall

The wall is generated by getting all edges in the map triangulation such that both vertices on the edge are at some specified wall distance. For each edge, it instances a quad to serve as a segment of the wall.

#figure(
  image("assets/terrain-wall.png", width: 40%),
  caption: [A wall generated surrounding the environment],
)


=== Optimization

A few optimizations were implemented during development.

Because the game world is generally low-poly, extensive optimization wasn't required. Both trees and flowers are rendered as multimeshes, allowing all instances to be drawn in a single draw call.

Tree collision presented a challenge. Because the tree meshes aren't unique instances, it wasn't possible to directly assign collision shapes to them. Generating individual collision shapes for every tree after the fact would also have been extremely inefficient. To address this, a single tree collision shape is instanced and its position is updated to match the location of the nearest tree. This nearest tree query is optimized by using a spatial index built over the tree positions via the Rust library `georust/rstar`.

=== Map Parameters

Below is a list of all map generation parameters, along with their default values:

- size: 1500 (size of the map, in meters)
- height: 250.0 (height of the mountain, in meters)
- radius: 25 (distance between mesh vertices, in meters)
- base_distance: 10 (distance from the top of the mountain to base of the mountain)
- wall_distance: 20 (distance from the top of the muntain to the walls)
- wall_height: 100 (height of the wall, in meters)
- flower_count: 50000 (number of flowers instanced)
- spawn_radius: 15 (distance between spawn points, in meters)
- tree_fill_percentage: 0.7 (percentage of spawn points filled by trees)
- tree_color_variation: 0.05 (variation of leaf color between different trees)
- multimesh_scale_variation: 0.2 (variation of scale between different trees and flowers)
- multimesh_tilt_variation: 5 (variation of tilt between different trees and flowers)
- noise_scale: 30 (maximum offset of terrain by noise, in meters)

== Visuals

This section covers the various aspects of REVERIE's visuals.

The visuals are minimalistic, employing unshaded graphics and flat colors. This design choice ensures that every object is conveyed simply by its color and shape. An outline shader is used to create separation and line quality between colors. This creates an interesting contrast between the unrealistic graphics and the lifelike encounters with the NPCs.

=== Colors

A color palette is randomly generated by applying a random hue shift to a base color palette, while keeping saturation and value constant. This creates a consistent aesthetic and contrast across different color palettes.

=== NPCs

NPCs are represented as floating white orbs that pulse when they talk. This design choice reflects traditional representations of AI, such as the Siri orb. The pulsing effect is achieved by using an audio analyzer to determine the magnitude of the NPC's speech audio. This magnitude is then normalized to a range of 0 to 1, and linear interpolation is used to smooth the transitions between magnitudes. This smoothed value is then passed to a vertex shader, which increases the radius of the orb mesh.

This minimalist representation of the NPCs draws inspiration from Scott McCloud's _Understanding Comics_, which discusses how simplified visuals with little detail encourage greater audience projection. By depicting NPCs as simple orbs, REVERIE invites players to project their own interpretations and emotions onto these characters, imbuing these simple shapes with life and personality. @mccloud

#figure(image("assets/visuals-npc.png", width: 60%), caption: [An NPC orb])

=== Outlines

Outlines help add contrast between the flat colors and shapes of the environment objects. They are implemented using a screenspace compute shader inserted into the Godot rendering pipeline as a compositor effect. This implementation is adapted from a YouTube tutorial by DevPoodle, with a modification to make the distance threshold dynamic so that the threshold increases as the distance from the camera increases. @devpoodle

== Audio

This section covers how audio is used in REVERIE. Audio is important in creating ambience. The design intent is to avoid overwhelming the player, fostering a feeling of anticipation between conversations.

=== Music

The music is based on a free domain recording of a performance of Reverie by Debussy. This serves as the main title music.

The music within the game is procedurally generated and remixed from the original recording. Random samples of the piano recording are played for short, random durations at random intervals. As a result, the player hears brief, faint phrases of piano playing. The audio is played through a Godot audio bus with reverb applied to create a sense of space and mystery.

=== Ambience

In the background, you hear an ambient loop of forest noise with birds chirping, obtained from free sound. This is also played through the reverb bus with the music.

== Screenshots

#figure(
  image("assets/screenshot-environment-1.png", width: 100%),
  caption: [Environment screenshot \#1],
)
#figure(
  image("assets/screenshot-environment-2.png", width: 100%),
  caption: [Environment screenshot \#2],
)
#figure(
  image("assets/screenshot-environment-3.png", width: 100%),
  caption: [Environment screenshot \#3],
)
#figure(
  image("assets/screenshot-conversation-1.png", width: 100%),
  caption: [Conversation screenshot \#1],
)
#figure(
  image("assets/screenshot-conversation-2.png", width: 100%),
  caption: [Conversation screenshot \#2],
)
#figure(
  image("assets/screenshot-conversation-3.png", width: 100%),
  caption: [Conversation screenshot \#3],
)
#figure(
  image("assets/screenshot-main-menu.png", width: 100%),
  caption: [Main menu screenshot],
)

= Reflection

The results of this development process have been compelling. Playtests revealed players engaging with the procedurally generated NPCs in meaningful and impactful ways, demonstrating the potential of AI to facilitate authentic interactions. The unique personalities crafted through natural language generation resonated strongly, with players forming special relationships and expressing a clear preference for specific NPCs. This highlights the game's success in fostering a true sense of connection and engagement.

Additionally, the emergent nature of the interactions allowed players to uncover their own implicit motives as they journeyed towards the summit, mirroring the game's objective of prompting introspection. Moments of genuine surprise and novelty underscored the power of procedural generation to create dynamic and unpredictable experiences.

This project has demonstrated the significant applicability of AI technologies, such as natural language generation, to game design. As these technologies continue to evolve, their potential to enrich interactive experiences will only expand. For myself, the development of REVERIE has reinforced a commitment to continued experimentation as I prepare the game for a wider release.

= Acknowledgements

- Andrew Hieronymi
- Eduardo Navas
- Carlos Rosas
- Woohun Joo
- Ian Brill
- Austin Caskie

#bibliography("bib.yml")

== Audio

#par(
  hanging-indent: 1em,
  [
    "Reverie" by Claude Debussy, performed by Simone Renzi, licensed under Creative Commons Attribution-NonCommercial 3.0 (#link("https://creativecommons.org/licenses/by-nc/3.0/")). [#link("https://s9.imslp.org/files/imglnks/usimg/4/40/IMSLP253086-PMLP02404-Debussy_-_Rev%C3%A9rie.mp3")]
  ],
)
#par(
  hanging-indent: 1em,
  [
    Long Birds Forest Ambience.wav by Motion_S, licensed under Creative Commons Attribution 4.0 (#link("https://creativecommons.org/licenses/by/4.0/")) [#link("https://freesound.org/s/221755/")]
  ],
)

== Open Source Credits

- #link("https://github.com/godotengine/godot")
- #link("https://github.com/godot-rust/gdext")
- #link("https://github.com/nobodywho-ooo/nobodywho")
- #link("https://github.com/utilityai/llama-cpp-rs")
- #link("https://github.com/ggml-org/llama.cpp")
- #link("https://github.com/tazz4843/whisper-rs")
- #link("https://github.com/ggml-org/whisper.cpp")
- #link("https://github.com/thewh1teagle/piper-rs")
- #link("https://github.com/rhasspy/piper")
- #link("https://github.com/danielmiessler/fabric")
- #link("https://github.com/Kromey/fast_poisson")
- #link("https://github.com/Stoeoef/spade")
- #link("https://github.com/georust/rstar")
- #link("https://github.com/indestructible-type/Jost")
- #link("https://huggingface.co/arcee-ai/Llama-3.1-SuperNova-Lite")
