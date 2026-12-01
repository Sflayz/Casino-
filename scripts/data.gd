extends Node
# Paramètres du jeu (params.json) + utilitaires.
var P: Dictionary = {}
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	var f := FileAccess.open("res://params.json", FileAccess.READ)
	P = JSON.parse_string(f.get_as_text())
	rng.randomize()

func g(path: String, default: Variant = null) -> Variant:
	var d: Variant = P
	for k in path.split("."):
		if typeof(d) != TYPE_DICTIONARY or not d.has(k):
			return default
		d = d[k]
	return d

func money(v: float) -> String:
	var n := int(round(v))
	var s := str(abs(n))
	var out := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += " "
		out += s[i]
	return ("-" if n < 0 else "") + out + " €"
