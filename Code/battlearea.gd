extends Node2D

@onready var kontejner_terena: Node2D = $KontejnerTerena # Prilagodi naziv čvora u sceni borbe

const SIRINA_MAPE: int = 15
const VISINA_MAPE: int = 10

func _ready() -> void:
	Globals.borba = true
	_ucitaj_teren_regiona()

func _ucitaj_teren_regiona() -> void:
	if kontejner_terena == null:
		return
		
	# Očisti prethodni teren ako postoji
	for dete in kontejner_terena.get_children():
		dete.queue_free()
		
	if Globals.mapa_borbe_putanja != "" and ResourceLoader.exists(Globals.mapa_borbe_putanja):
		var scena_terena = load(Globals.mapa_borbe_putanja)
		if scena_terena:
			var instanca_terena = scena_terena.instantiate()
			kontejner_terena.add_child(instanca_terena)
