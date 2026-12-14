extends Node

@export var borba: bool = false
@export var sirina_mape: int = 15
@export var visina_mape: int = 10
@onready var battlecam = $battlecam
# ID ili naziv izabranog regiona (npr. "region_1" .. "region_7" ili 1..7)
var izabrani_region_id: int = 1
var mapa_borbe_putanja: String = ""

# Mapiranje 7 regiona na različite scene/mape bojnog polja
var mape_regiona: Dictionary = {
	1: "res://scenes/borba_region_1.tscn",
	2: "res://scenes/borba_region_2.tscn",
	3: "res://scenes/borba_region_3.tscn",
	4: "res://scenes/borba_region_4.tscn",
	5: "res://scenes/borba_region_5.tscn",
	6: "res://scenes/borba_region_6.tscn",
	7: "res://scenes/borba_region_7.tscn",
}

var grid: Array[Array] = []

func _ready() -> void:
	resetuj_grid()

func make_grid(rows: int, cols: int, podrazumevana_vrednost = 0) -> Array[Array]:
	var result: Array[Array] = []
	for r in range(rows):
		var row: Array = []
		row.resize(cols)
		row.fill(podrazumevana_vrednost)
		result.append(row)
	return result

func resetuj_grid(podrazumevana_vrednost = 0) -> void:
	grid = make_grid(visina_mape, sirina_mape, podrazumevana_vrednost)

func pokreni_borbu_u_regionu(region_id: int, scena_borbe: String = "res://scenes/battlearea.tscn") -> void:
	izabrani_region_id = region_id
	mapa_borbe_putanja = mape_regiona.get(region_id, "")
	borba = true
	resetuj_grid(0)
	get_tree().change_scene_to_file(scena_borbe)
