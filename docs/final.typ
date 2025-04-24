#set page(fill: black)
#set text(fill: white, font: "Jost", size: 12pt)

#let logo = context {
  let text = text(size: 48pt)[* REVERIE *]
  let text-size = measure(text)
  let logo-width = text-size.width / 1.618

  stack(
    dir: ttb,
    spacing: 5pt,
    image("assets/reverie-logo.png", width: logo-width),
    text,
  )
}

#align(center + horizon)[
  #stack(
    dir: ttb,
    spacing: 48pt,
    logo,
    text(size: 18pt)[Thesis Documentation],
  )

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

#outline()

#pagebreak()


= Abstract

*REVERIE* is a first-person 3D video game that challenges players to navigate ambiguity in the absence of clear objectives and mechanics. Incorporating themes of identity and existentialism, it

= Introduction

= Rationale

- exploring the use of emerging AI technology in game development
- creating a game void of objective in a world where addictive games are prevalent
- exploring themes of meaning and purpose as i leave school and enter my life
-

= Background

- idea came to me as i was walking aimlessly through a park and observing people having conversations
- also have been becoming conscious of conversation, how the mind thinks of what to say, and the effects technology is having on conversation
- did work at khan academy on conversational AI that became the basis for the conversation pipeline

- existing works of inspiration


= Objectives

- Create a meditative and engaging space for players to drop in and out of
- Force players to question their expectations of goals and outcomes
- Experiment in the intersection of AI and procedural generation and their application to nondeterministic game design


= Gameplay

- the game is experimental and open ended in nature
- the game spawns players in a procedurally generated world, with a towering mountain in the middle and stark concrete walls surrounding the horizon
- they encounter an initial NPC who is self aware and confused on why they are in that world
- with no clear objective, the player is expected to head to the summit following the initial conversation
- they will encounter NPCs capable of conversation (LLM NLG, STT, TTS) that engage with the player, initiating conversations, each have their own idea on what their purpose is
- eventually, they reach the summit, and encounter the initial NPC (TODO: what does it say)


= Concept

- the core concept of the game revolves around the conversation the player has with NPCs
- NPCs are self aware so that they are Dasein, which creates authenticity in the conversation
- explores existentialist themes explored in the myth of sisyphus (climbing the mountain is a parallel)

= Development

- this section goes into detail on all aspects of development

== Branding

- logo
- typeface

== Engine

- godot is used
- it is what i'm familiar with
- it is FOSS
- it has gdextension which was key to development
- typically developers write game logic in gdscript, but gdextension allows other languages to bind directly to engine functionality
- this is important for the project because it integrates with many third party code libraries, most notably llama.cpp for text generation (plus stt and tts libraries)
- godot has official c++ gdextension bindings, which is what i set out to use initially
- after experiencing trouble with lack of documentation, complicated build system setup, and overall language complexity, i was seeing little progree
- switched to rust, a language growing in popularity for game development, with bindings to llama cpp

== Conversation Pipeline

- conversation pipeline consists of these steps
  - audio recording (get samples)
  - speech transcription (samples -> text)
  - text generation (text -> text)
  - speech synthesis (text -> samples)
- everything runs locally on the computer
- all components run in separate threads
- input is sent over mpsc channel, return is checked in process, and signal is emitted when response is returned

=== Natural Language Generation

- using llama-cpp-rs, rust bindings to llama cpp under the hood
- uses an LLM for text generation (Llama 3.2 3b)
- uses nobodywho, a godot plugin for text generation
- i implemented the ability to reset system prompt
- links

=== Speech to Text

- using whisper-rs, rust bindings to whisper.cpp
- uses the OPENAI speech transcription model whisper
- links

=== Text to Speech

- uses piper-rs, rust implementation of piper model and espeak-ng
- uses piper models
- models support different voices (904)
- i completed implementation of voice support

== Prompting

- forms the basis of the NPC personality
- prompting is done specifically to provide the NPC with context on what it is and a description of the environment without instructing it too specifically on how to act
- loosely follows prompt format utlized by fabric

=== Format

- format example
- personality section is filled in by personality generator

=== Personality Generation

- prompt example
- provides NPCs with unique and varied personalities in real time
- seed is randomized before each input so that the output varies

=== Conversation Manager

- game component that manages the conversation mechanisms
- TODO: update based on changes
- runs two threads (soon to be three), one for NPC chat responses, and one for personality generation
- personalities are generated in advance (capacity of 2) and assigned to NPCs when player gets close to them
- TODO: NPCs begin the conversation, so it also buffers an initial question (TODO: and synthesized speech?)
- handles the pipeline and logistics like what NPC the player is talking to
- when the player leaves the conversation radius, the NPC is despawned and a new personality is generated while the player walks to the next NPC

== Procedural Generation

- the environment is procedurally generated for a few reasons
  - once the generation code is completed it can be parameterized which was essential for tweaking things like map size, mountain height, etc. for ensuring pacing is good
  - building the map with code makes it easy to implement functions on the map, such as height queries
  - it was fun and let me practice cool algorithms

=== Mesh Generation

- the mesh itself is generated by creating a 2d distribution and creating a mesh over those points
- tho distribute the points so that they are evenly spaced out, poisson sampling is used, which is an efficient algorithm for generating points where no 2 points are within a specified radius from each other
- the points are triangulated using a Delaunay Triangulation which ensures that no point is inside a mesh triangle formed from 3 points
- initially was following a tutorial on map generation using a voronoi diagrams, which is derived from delaunay triangulations, until i realized all i needed was the triangulation

=== Heightmap Assignment

- in order to ensure the terrain forms a mountain, i select the peak of the mountain by querying the nearest point in the triangulation to the midpoint of the map
- then, using BFS, i assign the distance from that point to every other point in the triangulation
- wrote a height function that assigns height using formula (TODO: insert formula) such that further points from peak are lower in height
- put a lower bound on this height calculation by parameterizing the "base distance" of the mountain, i.e. how far the base of the mounain is from the peak

=== Noise Sampling

- a few problems with just using heightmap: terrain beyond base distance is just flat, and the shape of mountains looked too similar and boring
- originally i was using random jitter, but i knew of noise sampling
- noise (simplex) is common in terrain generation because it is less jarring than random jitter; nearby points will increase or decrease gradually
- i also ensure the noise generated is seamless, which allows map chunks to be tiled seamlessly

=== Environment Characteristics

- i also decorate the environment with two objects: trees and flowers

- flowers randomly instanced along the terrain ground, and randomly assigned one of three colors
- the flower vertex color is either assigned r, g, or b, which is then passed into a shader with the three color parameters and mapped to one of those colors
- this allows the colors to be changed (more details in palette generation)

- trees are more complicated as they require collision
- first, spawn points for the map are generated using poisson sampling (same as map generation)
- random points are then selected until a parameterized percent of the total spawn points are selected
- this ensures no two trees are spawned on top of each other, and leaves open spawn points for NPCs and the player
- tree leaves are also assigned a shader that varies the leaf color based on a random value (-0.1, 0.1), which is encoded into the vertex data at multimesh generation, and then read in a shader
- tree leaves also have a vertex shader that simulates wind movement by scrolling along a noise texture as time progresses

- both flowers and trees have scale and rotation randomly varied per instance

=== Optimization

- a few optimizations were made
- because everything is so low poly, i'm not required to do much optimization
- trees and flowers were both multimeshes which allows them to all be drawn in a single draw call
- shaders discussed before run per instance in parallel

- a problem was tree collision; because tree meshes weren't unique instances, it wasn't possible to assign collision shapes to them, and it would be extremely inefficient to generate individual collision shapes for all of them after the fact
- so, one tree collision shape is instanced and updated to the locatino of the nearest tree
- optimized this nearest tree query by building a spatial index over the tree positions

=== Map Parameters

- TODO: paste in complete map parameters

== Visuals

- the visuals were left minimalistic
- uses unshaded graphics and flat colors so that every object is conveyed simply by a color and its shape (silhouette)
- outline shader is used to create separation and line quality between colors

=== Colors

- the colors themselves are based on the gruvbox color palette
- a color palette is generated by randomly shifting the hue of each base color, keeping saturation and value the same
- this creates a consistent aesthetic across different color palettes
- paste in all color names

=== NPCs

- the npcs are displayed as floating white orbs
- they pulse when they talk
- this is meant to reflect traditional representations of AI (siri orb)
- this is done by using audio analyzer to analyze the magnitude of the NPC speech audio, normalizing that along a range of 0 to 1, using linear interpolation to smooth the change between magnitudes, and passing this into a vertex shader for the orb mesh to increase in radius
- understanding comics talks about the use of detail, specifically little detail if you want viewers to project more into that representation
- this allows the player to project more into these NPCs, which is a core concept of the game, projecting lift into theses orbs based on the conversation they have with them

=== Outlines

- as mentioned before, outlines help add contrast between the flat colors and shapes of the environment objects
- this is done using a screenspace compute shader that is inserted into the godot rendering pipeline (compositor effect)
- adapted from youtube tutorial (todo: insert github link), but the distance threshold was modified to be dynamic (the threshold increases as the distance from camera increases)

== Audio

- audio is important to creating ambience
- dont want it to take over as i want the feeling of anticipation in between conversations

=== Music

- the music is based on a free domain recording of a performance of reverie by debussy
- serves as main title music
- phrases of the song are chopped up in a daw (REAPER) and exported as individual audio clips
- play through a godot audio bus with reverb

=== Ambience

- TODO

= Reflection / Outcomes

- TODO

= Future Plans

= Inspirations

== Proteus

- main reference and inspiration
- visual and gameplay reference
- the player wanders around, music changes based on what the player is near / what is happening
- also lacks any real objective

== Sable

- visual reference

== Journey

- ambiguous objective, also uses the metaphor of climbing a mountain to convey objective

== Kentucky Route Zero

- meaningless conversation, player makes arbitrary decisions that drive an abstract conversation

= Acknowledgements


= Bibliography

== Open Source Libraries

- TODO

== Audio

- TODO

== Research

- The Myth of Sisyphus

- Heidegger on conversation








