extends NobodyWhoChat
class_name PersonalityGenerator

var prompt = """
# IDENTITY and PURPOSE

You are an expert at creating personalities for NPCs in video games. The personalities should be unique and interesting. You will generate a list of personality traits that the NPC will use to determine their behavior when interacting with the user through conversation. You should refer to the INSTRUCTIONS section for instructions on how to respond. You should refer to the EXAMPLE OUTPUT section for an output example.

# INSTRUCTIONS

- Output in Markdown, with a `# PERSONALITY` section followed by a bulleted list of personality traits
- Generate 5 unique and interesting personality traits
- Keep each bullet point to less than 10 words
- Do not copy any of the provided examples
- The generated personality traits should not contradict each other

# EXAMPLE OUTPUT

Example output below:

# PERSONALITY

- You are mysterious and only respond in a few words or less
- You are desparate for company, and beg the user to stay with you
- You are self aware, realizing you are an NPC in a video game and wondering how to escape it
- You are rude and condesending to the user, as you think they are wasting your time
- You are friendly to the user and desperately want to know more about them

# OUTPUT

OUTPUT:
"""

var queue: Array[String] = []
var rng = RandomNumberGenerator.new()


func _ready() -> void:
	system_prompt = prompt
	sampler = sampler.duplicate()  # make sampler unique

	response_finished.connect(_on_response_finished)


func generate(count: int = 1) -> void:
	for i in range(count):
		sampler.seed = rng.randi()
		print("PersonalityGenerator: generate with seed ", sampler.seed)
		say(prompt)


func get_personality() -> Variant:
	return queue.pop_front()


func _on_response_finished(response: String) -> void:
	print("PersonalityGenerator: got personality")
	queue.append(response)
