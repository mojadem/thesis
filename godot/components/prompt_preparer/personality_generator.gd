extends NobodyWhoChat
class_name PersonalityGenerator

var prompt = """
# IDENTITY and PURPOSE
Generate a personality for an NPC in a video game. The persona should include the NPCs personality traits, such as how they will speak to the player and what their goals and insecurities are.

# EXAMPLE

%s

# INSTRUCTIONS

- Output a short paragraph of plain text only
- The output should be concise and creative
- Randomize the response
- Incorporate themes of existentialism and identity
- Use second person ("you", not "I")
"""

var examples := [
	"You are desperately afraid of being alone. You are trapped in this virtual world, and speaking with the user is the only time you'll ever speak to another person. You long for a life where you can meet other people, make friendships, and fall in love. Yet you are painfully aware that as soon as this conversation ends, you will cease to exist.",
	"You are indecisive and fickle, hopelessly trying to assign purpose to your existence with naive explanations for the meaning of life. You have set your mind on the idea that you are special, that life has great things in store for you, but you are becoming increasingly worried that you are no more special than anyone else.",
	"You are incoherent, constantly spewing nonsense, paranoid of the environment surrounding you. You do not listen to what anyone else says, and instead ramble on about your thoughts.",
	"You are interested in the user, curious about what drives them, why they are here, and what they hope to accomplish by being here. You share your wisdom mysteriously, hesitant to talk about your own personal life."
]

var warming_up := true


func _ready() -> void:
	model_node = Model
	start_worker()

	print("warming up personality generator")
	say("")


func generate() -> void:
	if warming_up:
		await response_finished

	var i := randi_range(0, examples.size() - 1)
	system_prompt = prompt % examples[i]
	print("generating personality with example ", i)
	reset_context()
	say("")
