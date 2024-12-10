#set text(font: "Outfit")

#align(center + horizon)[
  #text(24pt)[*REVERIE*]

  Matt Dembiczak

  Thesis Prototype Progress Report

  DART 400

  Fall 2024
]

#pagebreak()

= Introduction

This document briefly details the revisions I have made to my concept as well as the progress I have made since the thesis proposal presentations.


= Revisions

My concept for the thesis presentation has remained largely the same. Most of the concern and feedback I received regarded the balance of procedural generation and hand-crafted game elements. I have chosen to place less emphasis on the exploration of replayability in my game, instead opting for a more hand-crafted experience. This includes redefining the genre of the game as a "discovery" game, where progression is driven by understanding the game world. The game still lacks true progression by design, but these secrets offer something to explore for the player.

= Progress

During thesis proposal presentations, I listed my deliverables for the end of the semester as a functional prototype of conversational NPCs as a proof of concept, as well as a game design document that begins fleshing out my game concepts. I was able to meet my goals.

Development of the prototype is primarily what I spent my time on. Much of this was rather technical work, which unfortunately left me a bit short on visual developments to show off in the prototype presentation, but it was essential that I had this technological backbone in place before my project could begin taking shape.

My game is developed using the Godot game engine. The engine itself is written in C++, but typically developers write game logic in a scripting language called GDScript. This is enough for most use cases, but was not enough for my project. If I wanted to incorporate technologies like NLG, STT, and TTS, I needed to rely on coding libraries that were not usable with GDScript.

Godot has a powerful feature called GDExtension. This essentially allows you to extend game code using other programming languages. It does this by exposing core functionality through a C API, which could be bound to from other languages.

My initial plan was to use Godot's official C++ GDExtension bindings. I could then incorporate with the necessary code libraries to provide my advanced functionality, specifically `llama.cpp` for LLM inference, `whisper.cpp` for STT, and `piper` for TTS.

After a few weeks of messing around with C++, I was seeing frustratingly little progress. This stemmed from a few different reasons: complicated build systems, lack of documentation and overall language complexity.

To start, C++ does not have a built-in build system, which is what is responsible for compiling your code so that it is runnable by the computer. A few popular options exist, such as CMake, which is basically a programming language of its own. I spent a week or two learning it until I was relatively proficient with it; however, since it is not an official build system, other projects may use other build systems. Godot specifically uses SCons, and while it is possible to combine different build systems, it increases the complexity. This made it difficult to integrate with the Godot C++ GDExtension library.

I also found the documentation for most of the C++ libraries I was using, including Godot's C++ GDExtension bindings, to be lacking. This decreased the velocity I was able to develop at as I would routinely run into scenarios where I'm digging through the library source code itself to try to find out how to use it.

C++ is an old language. As it's been updated, it needed to remain compatible with older versions. This results in a pretty bloated language where there often are five different ways of doing something, and four of them are not considered correct. As someone who is not already proficient in C++, it really felt like I was fighting an uphill battle, where I was learning the language, the build system, and also the complicated technology I was trying to incorporate all at once.

Around three weeks in, I began to look into alternatives for development. I was not having fun using C++. Another low level programming language that is rising in popularity, especially for game development, is Rust. It is a language that, although I haven't used too much before, I was pretty familiar with and have been wanting to use for quite some time. It would address all three issues I was having with C++, as it has a built-in build system, built-in documentation system, and a strong online community that makes it straightforward to learn. It also has third-party GDExtension bindings that are relatively mature and are actually more popular than the official C++ bindings.

However, I still had to find alternatives to all the C++ libraries I was planning on using for the project. Luckily, since Rust is also a low-level language like C++, most of the these libraries had Rust bindings. I was able to incorporate them all to build out this core functionality much quicker than I would have been able to by C++ (if I would have been able to at all). Specifically, I settled on `nobodywho` for LLM inference, `whisper-rs` for STT, and `piper-rs` for TTS. I go into more detail about them all in my game design document. The cool thing is, because they are all relatively small projects, I can get involved with them and contribute back features that I need for my own project. I have already contributed code to `piper-rs` and plan on contributing a new feature soon to support multi-speaker TTS models. I also have joined a small community that manages the development of `nobodywho`, which I hope to contribute to soon as well. This is my first foray into open source contribution, and as someone who is passionate about open source software, I'm looking forward to it.

The prototype is now fully functional. I also had time to compile my concepts into a game design document to flesh out the project. I do wish I was a bit farther ahead in terms of visual development, but as discussed before, that will have to wait until early next semester.

= Open source projects referenced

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
