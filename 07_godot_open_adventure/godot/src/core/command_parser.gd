# Turns a typed line into a [Command].
#
# The source compares vocabulary by five-letter stems (`DOWNS` matches
# "downstream", `INWAR` matches "inwards"), so the parser does the same: only
# the first five letters of a word take part in the match.
class_name CommandParser
extends RefCounted

const STEM_LENGTH := 5

var _motion_lookup: Dictionary = {}
var _action_lookup: Dictionary = {}


func _init(world: WorldData) -> void:
	for word in world.motion_verbs.keys():
		_motion_lookup[normalize_word(String(word))] = String(world.motion_verbs[word])
	for word in world.action_verbs.keys():
		_action_lookup[normalize_word(String(word))] = String(world.action_verbs[word])
	for word in world.l10n_parser_motions.keys():
		var key := normalize_word(String(word))
		if not _motion_lookup.has(key):
			_motion_lookup[key] = String(world.l10n_parser_motions[word])
	for word in world.l10n_parser_actions.keys():
		var key := normalize_word(String(word))
		if not _action_lookup.has(key):
			_action_lookup[key] = String(world.l10n_parser_actions[word])


static func normalize_word(word: String) -> String:
	var s := word.strip_edges().to_upper()
	var folded := ""
	for i in range(s.length()):
		var ch := s[i]
		match ch:
			"Á", "À", "Ä", "Â":
				folded += "A"
			"É", "È", "Ë", "Ê":
				folded += "E"
			"Í", "Ì", "Ï", "Î":
				folded += "I"
			"Ó", "Ò", "Ö", "Ô":
				folded += "O"
			"Ú", "Ù", "Ü", "Û":
				folded += "U"
			"Ñ":
				folded += "N"
			"Ç":
				folded += "C"
			_:
				folded += ch
	return folded


static func stem(word: String) -> String:
	var trimmed := normalize_word(word)
	if trimmed.length() <= STEM_LENGTH:
		return trimmed
	return trimmed.substr(0, STEM_LENGTH)


## Parse one input line.  `motion_first` is true when the word is both a
## motion and an action, so the caller can fall back to the action if no
## travel rule matches the motion.
func parse(line: String) -> Command:
	var command := Command.new()
	command.raw = line.strip_edges()

	var tokens := tokenize(command.raw)
	if tokens.is_empty():
		return command

	command.verb_stem = stem(tokens[0])
	if tokens.size() > 1:
		command.noun_text = " ".join(tokens.slice(1))
		command.noun_stem = stem(tokens[1])

	var motion := String(_motion_lookup.get(command.verb_stem, ""))
	var action := String(_action_lookup.get(command.verb_stem, ""))

	if motion != "":
		command.kind = Command.Kind.MOTION
		command.motion = motion
		command.action = action
	elif action != "":
		command.kind = Command.Kind.ACTION
		command.action = action
	else:
		command.kind = Command.Kind.UNKNOWN
	return command


## True when the word is both a motion and an action: the interpreter then
## retries as an action when no travel rule matched.
func has_action_fallback(command: Command) -> bool:
	return command.is_motion() and command.action != ""


## Split a raw line into upper-case tokens, stripping punctuation.  Public so
## the preprocessor can re-examine the typed words before dispatch.
func tokenize(line: String) -> PackedStringArray:
	var tokens := PackedStringArray()
	var cleaned := line.to_upper()
	for separator in [".", ",", "!", "?", "¡", "¿", ";", ":", "\"", "'"]:
		cleaned = cleaned.replace(separator, " ")
	for token in cleaned.split(" ", false):
		tokens.append(token)
	return tokens


## Report what vocabulary entries a stem matches.  Returns a dictionary with
## `motion` and `action` set to the resolved names, or empty strings.
func classify(stem: String) -> Dictionary:
	return {
		"motion": String(_motion_lookup.get(stem, "")),
		"action": String(_action_lookup.get(stem, "")),
	}
