# Playful bilingual frustration-responsive replies for unknown parser inputs.
class_name FrustrationResponses
extends RefCounted

const INSULT_WORDS := [
	"IMBECIL", "IDIOTA", "TONTO", "TONTA", "ESTUPIDO", "ESTUPIDA",
	"INUTIL", "BOBO", "BOBA", "GILIPOLLAS", "CAPULLO", "CRETINO",
	"TORPE", "MEMO", "PAYASO",
	"IDIOT", "MORON", "STUPID", "DUMB", "USELESS", "FOOL", "JERK", "NUMBSKULL",
]

const CURSE_WORDS := [
	"MIERDA", "JODER", "CONO", "HOSTIA", "OSTIA", "MALDITA", "MALDITO",
	"CARAJO", "DEMONIOS", "DIABLOS", "PUTO", "PUTA", "CAGO", "CABRON",
	"DAMN", "SHIT", "CRAP", "HELL", "BOLLOCKS", "BLOODY", "BASTARD", "WTF",
]

const STUCK_WORDS := [
	"HARTO", "HARTA", "ABURRIDO", "ABURRIDA", "ODIO", "IMPOSIBLE",
	"INJUSTO", "ROTO", "BUG", "BASURA", "PORQUERIA", "DESESPERO",
	"ATASCO", "ATASCADO", "ATASCADA",
	"STUCK", "HATE", "BORING", "IMPOSSIBLE", "UNFAIR", "BROKEN",
	"TRASH", "GARBAGE", "UGH", "ARGH", "GRRR",
]

const DRAMA_WORDS := [
	"PORFAVOR", "SUPLICO", "RINDO", "RENDIRSE", "LLORO", "LLORAR",
	"GRITO", "GRITAR", "PATADA", "PATEAR", "DESINSTALO", "DESINSTALAR",
	"PLEASE", "CRY", "SCREAM", "RAGEQUIT", "UNINSTALL", "KICK",
]

const META_WORDS := [
	"GEMI", "GEMINI", "BOT", "PROGRAMADOR", "TRAMPA", "TRAMPAS",
	"TRUCOS", "CHEAT", "CHEATS", "IDDQD", "IDKFA", "GODMODE",
]

const INSULT_ES := [
	"¡Le dijo la sartén al cazo!",
	"¿Yo? Llevo desde 1976 guiando aventureros por esta cueva y sigo teniendo más paciencia que tú.",
	"Los enanos toman nota de tu vocabulario. No esperes que te ayuden con el hacha.",
	"Insultar al parser no suma puntos, aunque admito que desahoga.",
	"Elegante. Eso seguro que impresiona al dragón cuando te lo encuentres.",
]

const INSULT_EN := [
	"Look who's talking — said the pot to the kettle!",
	"I've been guiding spelunkers since 1976 and still have more patience than you.",
	"Careful. The dwarves are taking notes on your vocabulary.",
	"Insulting the parser won't earn any of those 430 points, though it is cathartic.",
]

const CURSE_ES := [
	"¡Eh, esa boquita! Que hay un pajarillo sensible en la cueva.",
	"Respira hondo, enciende la lámpara y prueba con VERBO + OBJETO.",
	"Si el pirata te oye jurar así, te roba hasta las botas.",
	"Las maldiciones no mueven rocas, pero la barra de salidas de la izquierda sí.",
]

const CURSE_EN := [
	"Watch your language — there is a nervous little bird somewhere down here.",
	"Take a breath, check your lamp, and try a crisp VERB + NOUN.",
	"Swear any louder and the pirate will steal your boots too.",
	"Cursing doesn't shift boulders, though the exit buttons on the left might help.",
]

const STUCK_ES := [
	"¿Fiebre de las cavernas? Si el laberinto te marea, deja algo en el suelo para marcar la sala.",
	"En 1976 tampoco había brújula ni autoguardado... y mírate, aquí sigues.",
	"¿Atascado? Prueba PISTA (HINT) o echa un ojo al mapa lateral antes de rendirte.",
	"Culpar a la cueva es tradición oficial desde Crowther y Woods.",
]

const STUCK_EN := [
	"Cave fever setting in? Try dropping an item to mark twisty maze rooms.",
	"In 1976 there was no compass and no map sidebar — you actually have it luxury-grade.",
	"Stuck? Try HINT or check the side map before blaming the limestone.",
	"Blaming the cave is an honored tradition dating back to 1976.",
]

const DRAMA_ES := [
	"¡Ánimo, explorador! Ni se te ocurra cerrar el cuaderno todavía.",
	"Si gritas en el cañón solo te responde el eco... y algún enano curioso.",
	"Patear la pantalla no abre rejas cerradas. Prueba con las llaves.",
	"Llorar está permitido, pero el tesoro no se va a recoger solo.",
]

const DRAMA_EN := [
	"Hold on, adventurer! Don't close the field notebook just yet.",
	"Screaming into the chasm mostly wakes up curious dwarves.",
	"Kicking the monitor won't unlock steel grates. Keys work better.",
	"Crying is allowed, though treasures still expect to be carried home.",
]

const META_ES := [
	"¿Trucos? Aquí el único código secreto es XYZZY... y quizá PLUGH.",
	"Modo dios desactivado por decreto de Will Crowther y Don Woods.",
	"¿IDDQD en una cueva de 1976? Ni siquiera hay escopeta, solo una vara negra y mucha fe.",
	"El narrador finge no haber oído eso y sigue sujetando la linterna.",
]

const META_EN := [
	"Cheats? The only cheat codes down here are XYZZY and PLUGH.",
	"God mode denied by decree of Will Crowther and Don Woods.",
	"IDDQD in a 1976 cave? No shotgun here — just a black rod and grit.",
	"The narrator pretends not to have heard that and keeps holding the lantern.",
]


static func _clean_token(raw: String) -> String:
	var upper := raw.strip_edges().to_upper()
	var cleaned := ""
	for i in range(upper.length()):
		var ch := upper[i]
		match ch:
			"Á", "À", "Ä", "Â":
				cleaned += "A"
			"É", "È", "Ë", "Ê":
				cleaned += "E"
			"Í", "Ì", "Ï", "Î":
				cleaned += "I"
			"Ó", "Ò", "Ö", "Ô":
				cleaned += "O"
			"Ú", "Ù", "Ü", "Û":
				cleaned += "U"
			"Ñ":
				cleaned += "N"
			"Ç":
				cleaned += "C"
			"¡", "!", "¿", "?", ".", ",", ";", ":", "\"", "'", "(", ")", "-", "_":
				pass
			_:
				cleaned += ch
	return cleaned


static func match_response(raw_line: String, is_es: bool, hit_index: int) -> String:
	var tokens: Array[String] = []
	for part in raw_line.strip_edges().split(" ", false):
		var tok := _clean_token(String(part))
		if not tok.is_empty():
			tokens.append(tok)
	if tokens.is_empty():
		return ""

	var category := ""
	var has_imbecil := false
	for tok in tokens:
		if tok == "IMBECIL":
			has_imbecil = true
			category = "insult"
			break
		if tok in INSULT_WORDS:
			category = "insult"
			break
		if tok in CURSE_WORDS and category.is_empty():
			category = "curse"
		elif tok in STUCK_WORDS and category.is_empty():
			category = "stuck"
		elif tok in DRAMA_WORDS and category.is_empty():
			category = "drama"
		elif tok in META_WORDS and category.is_empty():
			category = "meta"

	if category.is_empty():
		return ""

	var reply := ""
	if has_imbecil and hit_index == 0:
		reply = INSULT_ES[0] if is_es else INSULT_EN[0]
	else:
		var pool: Array = []
		match category:
			"insult":
				pool = INSULT_ES if is_es else INSULT_EN
			"curse":
				pool = CURSE_ES if is_es else CURSE_EN
			"stuck":
				pool = STUCK_ES if is_es else STUCK_EN
			"drama":
				pool = DRAMA_ES if is_es else DRAMA_EN
			"meta":
				pool = META_ES if is_es else META_EN
		reply = String(pool[hit_index % pool.size()])

	if (hit_index + 1) % 5 == 0:
		reply += (
			"\n(Nivel de paciencia del narrador: sospechosamente zen.)"
			if is_es
			else "\n(Narrator patience level: suspiciously zen.)"
		)
	return reply
