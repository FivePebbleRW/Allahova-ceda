extends Node2D

signal polja_za_kretanje_izracunata(polja: Array[Vector2i])
signal polja_za_strelu_izracunata(polja: Array[Vector2i])
signal strelac_se_pomerio(od_polja: Vector2i, na_polje: Vector2i)
signal strela_ispaljena(cilj: Vector2i)

@onready var CRect: ColorRect = $ColorRect
@onready var Sprite: Node2D = $Strelci # Proveri da li se čvor u sceni zove tačno Strelci

const VELICINA_POLJA: int = 16
const SIRINA_MAPE: int = 15
const VISINA_MAPE: int = 10

@export_group("Kretanje i strela")
@export var domet_kretanja: int = 2     # Do 2 polja
@export var min_domet_strele: int = 1  # Ne gađa sopstveno polje (stavi 0 ako želiš i to)
@export var max_domet_strele: int = 10 # Krug od 10 polja oko sebe

@export_group("Statistike strelaca")
@export var broj_unita: int = 8
@export var municija: int = 15

var selected: bool = false
var je_igraceva: bool = true
var grid_pozicija: Vector2i = Vector2i.ZERO
var grid1 = Globals.make_grid(SIRINA_MAPE, VISINA_MAPE, 0)
var grid2: Array[Array] = []

func _ready() -> void:
	grid2 = Globals.make_grid(SIRINA_MAPE, VISINA_MAPE, 0)
	if Sprite:
		grid_pozicija = _svet_u_polje(Sprite.global_position)
		Sprite.global_position = _polje_u_svet(grid_pozicija)
	if CRect:
		CRect.visible = false

func _svet_u_polje(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / VELICINA_POLJA), floori(pos.y / VELICINA_POLJA))

func _polje_u_svet(polje: Vector2i) -> Vector2:
	return Vector2(
		polje.x * VELICINA_POLJA + VELICINA_POLJA * 0.5,
		polje.y * VELICINA_POLJA + VELICINA_POLJA * 0.5
	)

func _unutar_mape(polje: Vector2i) -> bool:
	return polje.x >= 0 and polje.x < SIRINA_MAPE and polje.y >= 0 and polje.y < VISINA_MAPE

# Kretanje: |dx| + |dy|
func _menhetn_udaljenost(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)

# Krug od N polja oko sebe: max(|dx|, |dy|)
func _udaljenost_oko_sebe(a: Vector2i, b: Vector2i) -> int:
	return max(abs(a.x - b.x), abs(a.y - b.y))

func dobavi_polja_za_kretanje(zauzeta_polja: Array[Vector2i] = []) -> Array[Vector2i]:
	var validna: Array[Vector2i] = []
	for x in range(SIRINA_MAPE):
		for y in range(VISINA_MAPE):
			var p = Vector2i(x, y)
			if p in zauzeta_polja:
				continue
			var dist = _menhetn_udaljenost(grid_pozicija, p)
			if dist > 0 and dist <= domet_kretanja:
				validna.append(p)
	return validna

func dobavi_polja_za_strelu() -> Array[Vector2i]:
	var validna: Array[Vector2i] = []
	if municija <= 0:
		return validna
	for x in range(SIRINA_MAPE):
		for y in range(VISINA_MAPE):
			var p = Vector2i(x, y)
			var dist = _udaljenost_oko_sebe(grid_pozicija, p)
			if dist >= min_domet_strele and dist <= max_domet_strele:
				validna.append(p)
	return validna

func moze_da_se_pomeri_na(cilj: Vector2i, zauzeta_polja: Array[Vector2i] = []) -> bool:
	if not _unutar_mape(cilj) or cilj in zauzeta_polja:
		return false
	var dist = _menhetn_udaljenost(grid_pozicija, cilj)
	return dist > 0 and dist <= domet_kretanja

func moze_da_gadja_strelom(cilj: Vector2i) -> bool:
	if municija <= 0 or not _unutar_mape(cilj):
		return false
	var dist = _udaljenost_oko_sebe(grid_pozicija, cilj)
	return dist >= min_domet_strele and dist <= max_domet_strele

func pomeri_na_polje(cilj: Vector2i, zauzeta_polja: Array[Vector2i] = []) -> bool:
	if not moze_da_se_pomeri_na(cilj, zauzeta_polja):
		return false
	grid_pozicija = cilj
	if Sprite:
		Sprite.global_position = _polje_u_svet(cilj)
	_osvezi_grid()
	strelac_se_pomerio.emit(grid_pozicija, cilj)
	return true

func pucaj_strelu(cilj: Vector2i) -> bool:
	if not moze_da_gadja_strelom(cilj):
		return false
	municija -= 1
	# Ovdje kasnije možeš dodati animaciju/projektil strele ka cilju
	strela_ispaljena.emit(cilj)
	return true

func _osvezi_grid() -> void:
	# 0 = prazno, 2 = domet strele (do 10), 3 = kretanje (do 2)
	grid1 = Globals.make_grid(SIRINA_MAPE, VISINA_MAPE, 0)
	if not selected:
		return
	for p in dobavi_polja_za_strelu():
		grid1[p.x][p.y] = 2
	for p in dobavi_polja_za_kretanje():
		grid1[p.x][p.y] = 3

func selektuj(stanje: bool) -> void:
	selected = stanje
	if CRect:
		CRect.visible = selected
	_osvezi_grid()
	if selected:
		polja_za_kretanje_izracunata.emit(dobavi_polja_za_kretanje())
		polja_za_strelu_izracunata.emit(dobavi_polja_za_strelu())

func obradi_klik(mouse_pos: Vector2, zauzeta_polja: Array[Vector2i] = [], neprijateljska_polja: Array[Vector2i] = []) -> void:
	if not Globals.borba or not Input.is_action_just_pressed("LC"):
		return

	var kliknuto = _svet_u_polje(mouse_pos)
	if not _unutar_mape(kliknuto):
		return

	if not selected:
		if kliknuto == grid_pozicija:
			selektuj(true)
		return

	if kliknuto == grid_pozicija:
		selektuj(false)
		return

	# Ako na kliknutom polju ima neprijatelja i u dometu je strele (<= 10), pucaj strelu
	if kliknuto in neprijateljska_polja and moze_da_gadja_strelom(kliknuto):
		if pucaj_strelu(kliknuto):
			selektuj(false)
		return

	# Inače probaj kretanje u krugu od 2 polja
	if moze_da_se_pomeri_na(kliknuto, zauzeta_polja):
		if pomeri_na_polje(kliknuto, zauzeta_polja):
			selektuj(false)

func _process(_delta: float) -> void:
	if Globals.borba == true:
		obradi_klik(get_global_mouse_position())
