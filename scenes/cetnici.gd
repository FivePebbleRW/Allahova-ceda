extends Node2D

signal polja_za_kretanje_izracunata(polja: Array[Vector2i])
signal jedinica_se_pomerila(od_polja: Vector2i, na_polje: Vector2i)
signal borba_zavrsena(pobednik: Node2D, gubitnik: Node2D)

@onready var CRect: ColorRect = get_node_or_null("ColorRect")
@onready var Sprite: Node2D = _pronadji_vizuelni_cvor()
@onready var anim_sprite: AnimatedSprite2D = _pronadji_anim_cvor()

const VELICINA_POLJA: int = 16
const SIRINA_MAPE: int = 15
const VISINA_MAPE: int = 10

var maxrange: int = 15
var minrange: int = 1
var domet_hodanja: int = 5

@export var broj_unita: int = 10
@export var pocetni_broj_unita: int = 10
@export var min_skidanje_po_udarcu: float = 0.25
@export var max_skidanje_po_udarcu: float = 0.60
@export var naziv_animacije_napada: String = "napad"
@export var naziv_animacije_idle: String = "default"
@export var dozvoli_isto_polje: bool = true

var selected: bool = false
var je_igraceva: bool = true
var grid_pozicija: Vector2i = Vector2i.ZERO
var grid1 = Globals.make_grid(SIRINA_MAPE, VISINA_MAPE, 0)
var grid2: Array[Array] = []
var borba_u_toku: bool = false

func _pronadji_vizuelni_cvor() -> Node2D:
	for putanja in ["Cetnici", "Sprite2D", "AnimatedSprite2D"]:
		var cvor := get_node_or_null(putanja)
		if cvor is Node2D:
			return cvor
	return null

func _pronadji_anim_cvor() -> AnimatedSprite2D:
	for putanja in ["AnimatedSprite2D", "AnimacijaNapada", "SpriteAnimacija"]:
		var cvor := get_node_or_null(putanja)
		if cvor is AnimatedSprite2D:
			return cvor
	return null

func _uzmi_poziciju_jedinice() -> Vector2:
	if Sprite != null:
		return Sprite.global_position
	return global_position

func _postavi_poziciju_jedinice(pos: Vector2) -> void:
	if Sprite != null:
		Sprite.global_position = pos
	else:
		global_position = pos

func _ready() -> void:
	if pocetni_broj_unita <= 0:
		pocetni_broj_unita = max(broj_unita, 1)
	grid_pozicija = _svet_u_polje(_uzmi_poziciju_jedinice())
	_postavi_poziciju_jedinice(_polje_u_svet(grid_pozicija))
	grid2 = Globals.make_grid(SIRINA_MAPE, VISINA_MAPE, 0)
	if CRect != null:
		CRect.visible = false
	_pusti_idle()

func _svet_u_polje(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / VELICINA_POLJA), floori(pos.y / VELICINA_POLJA))

func _polje_u_svet(polje: Vector2i) -> Vector2:
	return Vector2(
		polje.x * VELICINA_POLJA + VELICINA_POLJA * 0.5,
		polje.y * VELICINA_POLJA + VELICINA_POLJA * 0.5
	)

func _unutar_mape(polje: Vector2i) -> bool:
	return polje.x >= 0 and polje.x < SIRINA_MAPE and polje.y >= 0 and polje.y < VISINA_MAPE

func _menhetn_udaljenost(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)

func select(mouse_pos: Vector2) -> void:
	if borba_u_toku or not Input.is_action_just_pressed("LC"):
		return

	var kliknuto_polje = _svet_u_polje(mouse_pos)
	if not _unutar_mape(kliknuto_polje):
		return

	if not selected:
		if kliknuto_polje == grid_pozicija:
			selected = true
			if CRect != null:
				CRect.visible = true
			_osvezi_grid_kretanja()
			polja_za_kretanje_izracunata.emit(dobavi_polja_za_kretanje())
		return

	if kliknuto_polje == grid_pozicija:
		selected = false
		if CRect != null:
			CRect.visible = false
		return

	var dist = _menhetn_udaljenost(grid_pozicija, kliknuto_polje)
	if dist > 0 and dist <= domet_hodanja:
		var staro_polje = grid_pozicija
		grid_pozicija = kliknuto_polje
		_postavi_poziciju_jedinice(_polje_u_svet(kliknuto_polje))
		selected = false
		if CRect != null:
			CRect.visible = false
		_osvezi_grid_kretanja()
		jedinica_se_pomerila.emit(staro_polje, grid_pozicija)

func dobavi_polja_za_kretanje(zauzeta_polja: Array[Vector2i] = []) -> Array[Vector2i]:
	var validna_polja: Array[Vector2i] = []
	for x in range(SIRINA_MAPE):
		for y in range(VISINA_MAPE):
			var p = Vector2i(x, y)
			if p in zauzeta_polja:
				continue
			var dist = _menhetn_udaljenost(grid_pozicija, p)
			if dist > 0 and dist <= domet_hodanja:
				validna_polja.append(p)
	return validna_polja

func dodiruje_neprijatelja(neprijatelj: Node2D) -> bool:
	if neprijatelj == null or not is_instance_valid(neprijatelj):
		return false
	if not ("grid_pozicija" in neprijatelj):
		return false
	var dist = _menhetn_udaljenost(grid_pozicija, neprijatelj.grid_pozicija)
	if dist == 1:
		return true
	if dozvoli_isto_polje and dist == 0:
		return true
	return false

func izracunaj_skinute_unite() -> int:
	if broj_unita <= 0:
		return 0
	var faktor_snage = float(broj_unita) / float(max(pocetni_broj_unita, 1))
	var skid_po_unitu = randf_range(min_skidanje_po_udarcu, max_skidanje_po_udarcu)
	var skinuto = roundi(float(broj_unita) * skid_po_unitu * faktor_snage)
	return max(skinuto, 1)

func ukloni_unite(broj: int) -> void:
	broj_unita = max(broj_unita - broj, 0)

func je_ziv() -> bool:
	return broj_unita > 0

func _okreni_ka_meti(meta: Node2D) -> void:
	if anim_sprite == null or meta == null or not is_instance_valid(meta):
		return
	if "grid_pozicija" in meta:
		if meta.grid_pozicija.x < grid_pozicija.x:
			anim_sprite.flip_h = true
		elif meta.grid_pozicija.x > grid_pozicija.x:
			anim_sprite.flip_h = false

func _pusti_idle() -> void:
	if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation(naziv_animacije_idle):
		anim_sprite.play(naziv_animacije_idle)

func _pusti_animaciju_udarca(meta: Node2D) -> void:
	_okreni_ka_meti(meta)
	if anim_sprite and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation(naziv_animacije_napada):
		anim_sprite.play(naziv_animacije_napada)
		await anim_sprite.animation_finished
		_pusti_idle()
	else:
		await get_tree().create_timer(0.25).timeout

func bori_se_do_kraja(neprijatelj: Node2D) -> Node2D:
	if borba_u_toku or neprijatelj == null or not is_instance_valid(neprijatelj):
		return self

	borba_u_toku = true
	var napadac: Node2D = self
	var branilac: Node2D = neprijatelj

	while je_ziv() and _neprijatelj_je_ziv(neprijatelj):
		if napadac.has_method("_pusti_animaciju_udarca"):
			await napadac._pusti_animaciju_udarca(branilac)
		else:
			await _pusti_animaciju_udarca(branilac)

		if napadac.has_method("izracunaj_skinute_unite") and branilac.has_method("ukloni_unite"):
			var skinuto = napadac.izracunaj_skinute_unite()
			branilac.ukloni_unite(skinuto)

		if not _neprijatelj_je_ziv(branilac):
			break

		var temp = napadac
		napadac = branilac
		branilac = temp

	var pobednik: Node2D = self if je_ziv() else neprijatelj
	var gubitnik: Node2D = neprijatelj if pobednik == self else self

	if not je_ziv():
		queue_free()
	elif neprijatelj.has_method("je_ziv") and not neprijatelj.je_ziv():
		neprijatelj.queue_free()

	borba_u_toku = false
	borba_zavrsena.emit(pobednik, gubitnik)
	return pobednik

func _neprijatelj_je_ziv(neprijatelj: Node2D) -> bool:
	if neprijatelj == null or not is_instance_valid(neprijatelj):
		return false
	if neprijatelj.has_method("je_ziv"):
		return neprijatelj.je_ziv()
	if "broj_unita" in neprijatelj:
		return neprijatelj.broj_unita > 0
	return false

func _osvezi_grid_kretanja() -> void:
	grid1 = Globals.make_grid(SIRINA_MAPE, VISINA_MAPE, 0)
	if not selected:
		return
	for x in range(SIRINA_MAPE):
		for y in range(VISINA_MAPE):
			var dist = _menhetn_udaljenost(grid_pozicija, Vector2i(x, y))
			if dist > 0 and dist <= domet_hodanja:
				grid1[x][y] = 3

func _process(_delta: float) -> void:
	if Globals.borba == true:
		select(get_global_mouse_position())
