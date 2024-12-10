#set text(font: "Outfit")

#align(center + horizon)[
  #text(24pt)[*REVERIE*]

  Matt Dembiczak

  Thesis Proposal Outline

  DART 400

  Fall 2024
]

#pagebreak()

#outline(depth: 1)

#pagebreak()

= Abstract

I will produce a first-person perspective 3D video game that leverages natural language generation, procedural generation, and experimental gameplay to explore the psychological elements and human tendencies that drive our search for meaning and purpose. By creating an immersive environment that challenges players to navigate ambiguity and uncertainty, this game will examine how players respond to the absence of clear goals or outcomes and its effect on their sense of agency and fulfillment. My technical background will allow me to push the boundaries of what is possible when integrating AI into game design, a technology that remains largely unexplored in the gaming industry.

= Elements

To break the abstract down, the game concept is comprised of three key elements:

1. *AI NPCs:* the game will feature conversational NPCs (Non-Playable Characters) that are capable of natural language generation. This will work by transcribing player speech via speech-to-text, passing that to an LLM (large-language-model) for processing, and speaking back to the player via text-to-speech.
2. *Procedural Generation:* the game will employ procedural generation throughout, including the environment, audio, and gameplay elements. The play area will be procedurally generated, scenic and lively, and consist of a large mountain in the center and stark, concrete walls on all enclosing the horizon.
3. *Experimental Gameplay:* the game will experiment with gameplay elements. In particular, it will reject concepts like progression, objectives, and game mastery in favor of exploration, understanding, and wandering.

= Objectives
The elements discussed above each exist in service of the overall concept. Below I list each element's objective:

1. *AI NPCs*: the NPCs serve the core gameplay element, that being "conversation". Although natural language generation is nondeterministic in nature, the LLM prompting will be intentional and creative. The goal is to create unique, intriguing, and memorable conversations with the NPCs. Examples may be NPCs who only speak in few words, or who are desperate for your company and insist that you stay with them. These conversations are ultimately inconsequential, meaning they have no impact on the game's progression. The most common pitfall of current LLM implementation into games is tying them to progression, as it is hard to restrict them to act in a certain way. This project rather lets them roam free in conversation.

2. *Procedural Generation:* this, along with natural language generation, makes nondeterminism a key feature of the game. The incentive for this is to explore replayability, seeing how it can be pushed beyond its current boundaries. I find randomness compelling in interactive media, as it allows players to engage in authentic and truly unique experiences each playthrough.

3. *Experimental Gameplay:* since nondeterminism is a key aspect of the game, we can begin to experiment with the concept of the "artist's hand", which in this context is essentially what is intentional and what is generated. As we tip the scale further towards generated, we relinquish control over the game elements, allowing more variation into the gameplay. My hope is that I can make use of intentional elements, such as LLM prompting or predefined interactions, to help guide the overall gameplay and introduce unexpected, authentic moments for the player to experience.

= Research

I anticipate a variety of research topics to be explored throughout the completion of this thesis. I have broken them down into three categories:

1. *Technical Research:* much of my research will focus on the technical implementation of the project. Procedural generation and prompt engineering are two such topics, which will both need to be understood before being implemented into the game.

2. *Game Design:* I also anticipate doing research into game design concepts, especially looking into examples of experimental game design along the lines of the concepts I discussed. If there were any similar implementations into successful games, they will be a valuable resource.

3. *Conceptual Development:* beyond gaming and technology, I seek to draw inspiration from a wide range of works, whether they are artistic or academic.

My research aims to answer the following three questions:

1. *How can AI push the boundaries of game design?*

2. *How can procedural generation enhance replayability in game design?*

3. *How can game design evolve beyond the current tropes of progression and objectives?*

= Inspirations / References

I have selected a few games to list as inspirations for the project:

1. *_ Proteus _, 2013, Ed Key and David Kanaga:* _ Proteus _ serves as one of the main inspirations for my thesis concept, as it is a great example of a game that lacks traditional progression. It is also a visual inspiration. Whereas _ Proteus _ tries to create a relaxing and meditative atmosphere through sound, I aim to create an engaging and mysterious atmosphere through conversation.

2. *_ Outer Wilds _, 2019, Mobius Digital:* _ Outer Wilds _ is a key gameplay inspiration for the project

3. *_ Journey _, 2012, ThatGameCompany:* _ Journey _ is a game that expertly conveys objective without any explanation required, that being to summit the looming mountain in the distance. Since my game experiments with the concept of objectives, understanding how they are created effectively will be valuable.

4. *_ Sable _, 2021, Shedworks:* _ Sable _ is primarily a visual inspiration; I'm a fan of the cell-shaded, low-poly graphical style. My game's visual aesthetic will only be finalized after much experimentation, but I'm imagining some combination of the flat colors of _ Proteus _ and the cell-shaded outlines of _ Sable _.

5. *_ Chants of Sennaar_, 2023, Rundisc*: _ Chants of Sennaar _ is another visual inspiration with a similar cell-shaded style as _ Sable _. It is also a great example of a successful discovery game, as it uses the player's understanding of different races' languages to drive progression.

6. *_ The Witness _, 2016, Thekla, Inc.:* _ The Witness _ is effective at creating an environment full of mystery. In an interview with Jonathan Blow, the lead developer of the game, he mentioned that the game was spawned from the idea of a revelation the player will have after realizing the interconnectedness of the gameplay mechanics and game world. I hope to employ a similar tactic to reward players for exploring and understanding.

7. *_ Strange Aeons _, 2023, Karolis Dikcius:* _ Strange Aeons _ is a relatively undiscovered game that I have not gotten to play through yet. However, this game exemplifies my concept and technological ambitions. _ Strange Aeons _ was created in Godot and features conversational AI as I have described it. Additionally, much of the game's code was open-sourced by the developer. It will be an essential reference as I build out this project.

As mentioned before, I hope to draw inspiration from other works besides games as well. A few notable people whose works I will explore as part of the research process are Franz Kafka, Samuel Beckett, and Ken Feingold. Kafka's exploration of absurdity, Beckett's work "Waiting for Godot", and Feingold's conceptual engagement with AI and art will inform the thematic development and gameplay experience.

= Deliverables

By the end of the semester, I plan to deliver a fully functional prototype of conversational NPCs, as well as a complete game design document that details the finalized concept as well as development plans for the project.

= Timeline

- *Now - Dec:* deliverables discussed above
- *Jan - Feb:* begin work procedurally generating the environment and audio, concluding with a functional test environment that can be used as a basis for future development
- *Feb - March:* begin implementing game mechanics to tie elements together, concluding with an MVP (minimum viable product)
- *March - Apr:* continue iterating on gameplay, with play testing serving as the foundation for revision, culminating in a near finalized gameplay loop
- *Apr - May:* make any necessary final revisions, as well as put together documentation for the final presentation

= DART Advisors
- Carlos Rosas
- Woohun Joo
- Andrew Hieronymi
- Eduardo Navas

