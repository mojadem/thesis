extends Node

signal world_generated
signal player_spawned(instance: Player)

signal prompt_requested
signal prompt_prepared(prompt: String)
signal conversation_started(npc: Npc)
signal conversation_ended
