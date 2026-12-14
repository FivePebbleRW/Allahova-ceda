extends Node2D

@export var region_id: int = 1
@export var naziv_regiona: String = "Region"
@export var automatski_generisi_na_startu: bool = true
@export var broj_prepreka: int = 6

@export_group("TileSet Atlas Koordinate")
@export var source_id: int = 0
@export var atlas_osnova_1: Vector2i = Vector2i(0, 0)
@export var atlas_osnova_2: Vector2i = Vector2i(1, 0)
@export var atlas_prepreka: Vector2i = Vector2i(2, 0)

const SIRINA_MAPE: int = 15
const VISINA_MAPE: int = 10

@onready var tile_map_layer: TileMapLayer = _pronadji_tilemap_layer()

# 0 = prohodno, 1 = prepreka/zauzeto
var mapa_podataka: Array[Array] = []

func _pronadji_tilemap_layer() -> TileMapLayer:
	var cvor_kao_node: Node = self
	if cvor_kao_node is TileMapLayer:
		return cvor_kao_node as TileMapLayer
	for child in cvor_kao_node.get_children():
		if child is TileMapLayer:
			return child as TileMapLayer
		for subchild in child.get_children():
			if subchild is TileMapLayer:
				return subchild as TileMapLayer
	return null

func _ready() -> void:
	mapa_podataka = Globals.make_grid(VISINA_MAPE, SIRINA_MAPE, 0)
	if automatski_generisi_na_startu:
		generisi_bojno_polje()

func pokreni_nivo() -> void:
	if tile_map_layer:
		tile_map_layer.visible = true
		tile_map_layer.enabled = true
	if mapa_podataka.is_empty():
		generisi_bojno_polje()
	if "izabrani_region_id" in Globals:
		Globals.izabrani_region_id = region_id

func generisi_bojno_polje() -> void:
	mapa_podataka = Globals.make_grid(VISINA_MAPE, SIRINA_MAPE, 0)
	if tile_map_layer == null:
		push_warning("Nema TileMapLayer čvora u nivou " + str(region_id))
		return

	tile_map_layer.clear()

	# Popuni 15x10 mrežu podlogom specifičnom za region
	for y in range(VISINA_MAPE):
		for x in range(SIRINA_MAPE):
			var coords := Vector2i(x, y)
			var koristi_drugu = ((x + y + region_id) % 2 == 0)
			var atlas_pos := atlas_osnova_2 if koristi_drugu else atlas_osnova_1
			tile_map_layer.set_cell(coords, source_id, atlas_pos)

	# Postavi nekoliko prepreka u sredini mape (ne dirajući leve i desne ivice gde stoje vojske)
	var rng := RandomNumberGenerator.new()
	rng.seed = region_id * 1009 + 77
	var postavljeno := 0
	var pokusaji := 0

	while postavljeno < broj_prepreka and pokusaji < 100:
		pokusaji += 1
		var rx := rng.randi_range(3, SIRINA_MAPE - 4)
		var ry := rng.randi_range(1, VISINA_MAPE - 2)
		if mapa_podataka[ry][rx] == 0:
			mapa_podataka[ry][rx] = 1
			tile_map_layer.set_cell(Vector2i(rx, ry), source_id, atlas_prepreka)
			postavljeno += 1

func je_polje_prohodno(polje: Vector2i) -> bool:
	if polje.x < 0 or polje.x >= SIRINA_MAPE or polje.y < 0 or polje.y >= VISINA_MAPE:
		return false
	return mapa_podataka[polje.y][polje.x] == 0
