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

*REVERIE* is a first-person 3D video game that challenges players to navigate ambiguity in the absence of clear objectives and mechanics. Incoporating themes of identity and existentialism, it

= Rationale

= Personal Statement

= Objectives

= Concept

== Themes

== Research

= Gameplay

== Conversation

== Environment

== Audio

= Development

== Engine

== Conversation Pipeline

=== Natural Language Generation

=== Speech to Text

=== Text to Speech

== Prompting

=== Format

=== Personality Generation

== Procedural Generation

=== Mesh Generation

=== Heightmap Assignment

=== Environment Characteristics

=== Terrain Tiling

=== Optimization

// TODO: mention tree collision

== Visuals

=== Colors

=== NPCs

=== Outlines

== Audio

=== Music

=== Ambience

= Reflection

= References

== Proteus

== Sable

== Journey

== Kentucky Route Zero


= Bibliography

== Open Source Libraries

== Audio

== Research

- The Myth of Sisyphus

- Heidegger on conversation

= Appendix / Terminology








