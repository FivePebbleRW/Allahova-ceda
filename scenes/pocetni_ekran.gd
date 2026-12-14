extends CanvasLayer

@export var mapa_bosne: CanvasItem
@export var krediti_ekran: Node

@export var root_ui_putanja: NodePath = NodePath("RootUI")
@export var label_putanja: NodePath = NodePath("RootUI/Label")
@export var play_dugme: BaseButton
@export var credits_dugme: BaseButton
@export var nazad_krediti: BaseButton
@export var nazad_mapa: BaseButton

@export var hover_scale: float = 1.15
@export var hover_brzina: float = 16.0

const UVODNI_OPIS := "Bosnu su zauzeli zli jinnovi. Allah vas je podario sa artiljerijom iz buducnosti da je osvojite nazad. Sve je na vama!"

var _dugmad: Array[BaseButton] = []
var _hover_aktivno: Dictionary = {}

func _ready() -> void:
	var label_cvor := _pronadji_label()
	if label_cvor != null:
		label_cvor.text = UVODNI_OPIS
		label_cvor.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_osvezi_reference_dugmadi()
	_povezi_sva_dugmad()
	prikazi_pocetni_ekran()

func _osvezi_reference_dugmadi() -> void:
	if play_dugme == null:
		play_dugme = find_child("playbutton", true, false) as BaseButton
	if credits_dugme == null:
		credits_dugme = find_child("credits", true, false) as BaseButton

	if nazad_krediti == null and krediti_ekran != null:
		nazad_krediti = _pronadji_prvo_nazad(krediti_ekran)

	if nazad_mapa == null and mapa_bosne != null:
		nazad_mapa = _pronadji_prvo_nazad(mapa_bosne)

func _pronadji_prvo_nazad(cvor: Node) -> BaseButton:
	if cvor == null:
		return null
	if cvor is BaseButton and cvor.name.to_lower().begins_with("nazad"):
		return cvor
	for dete in cvor.get_children():
		var res := _pronadji_prvo_nazad(dete)
		if res != null:
			return res
	return null

func _povezi_sva_dugmad() -> void:
	_dugmad.clear()
	_hover_aktivno.clear()

	_povezi_jedno_dugme(play_dugme, _on_play_pressed, "playbutton")
	_povezi_jedno_dugme(credits_dugme, _on_credits_pressed, "credits")
	_povezi_jedno_dugme(nazad_krediti, _on_nazad_pressed, "nazad_krediti")
	_povezi_jedno_dugme(nazad_mapa, _on_nazad_pressed, "nazad_mapa")

func _povezi_jedno_dugme(btn: BaseButton, callback: Callable, oznaka: String) -> void:
	if btn == null:
		push_warning("Nije pronadjeno dugme: " + oznaka)
		return

	btn.disabled = false
	btn.mouse_filter = Control.MOUSE_FILTER_STOP

	if not btn.pressed.is_connected(callback):
		btn.pressed.connect(callback)

	var on_enter := _na_hover_ulaz.bind(btn)
	var on_exit := _na_hover_izlaz.bind(btn)

	if not btn.mouse_entered.is_connected(on_enter):
		btn.mouse_entered.connect(on_enter)
	if not btn.mouse_exited.is_connected(on_exit):
		btn.mouse_exited.connect(on_exit)

	if btn is Control:
		var ctrl := btn as Control
		ctrl.scale = Vector2.ONE
		if ctrl.size.x > 0.0 and ctrl.size.y > 0.0:
			ctrl.pivot_offset = ctrl.size * 0.5

	_dugmad.append(btn)
	_hover_aktivno[btn.get_instance_id()] = false

func _na_hover_ulaz(btn: BaseButton) -> void:
	if btn == null or btn.disabled:
		return
	if btn is Control:
		var ctrl := btn as Control
		if ctrl.size.x > 0.0 and ctrl.size.y > 0.0:
			ctrl.pivot_offset = ctrl.size * 0.5
	_hover_aktivno[btn.get_instance_id()] = true

func _na_hover_izlaz(btn: BaseButton) -> void:
	if btn == null:
		return
	_hover_aktivno[btn.get_instance_id()] = false

func _process(delta: float) -> void:
	for btn in _dugmad:
		if btn == null or not is_instance_valid(btn) or not (btn is Control):
			continue

		var ctrl := btn as Control
		var id := btn.get_instance_id()
		var hover := bool(_hover_aktivno.get(id, false)) and ctrl.is_visible_in_tree() and not btn.disabled

		if not hover:
			_hover_aktivno[id] = false

		if ctrl.size.x > 0.0 and ctrl.size.y > 0.0 and (ctrl.pivot_offset == Vector2.ZERO):
			ctrl.pivot_offset = ctrl.size * 0.5

		var ciljni_scale := Vector2.ONE * hover_scale if hover else Vector2.ONE
		ctrl.scale = ctrl.scale.lerp(ciljni_scale, clampf(hover_brzina * delta, 0.0, 1.0))

func _pronadji_label() -> Label:
	var lbl := get_node_or_null(label_putanja) as Label
	if lbl != null:
		return lbl
	return find_child("Label", true, false) as Label

func _postavi_mape_aktivnost(aktivna: bool) -> void:
	if mapa_bosne != null:
		mapa_bosne.visible = aktivna
		mapa_bosne.process_mode = Node.PROCESS_MODE_INHERIT if aktivna else Node.PROCESS_MODE_DISABLED

	var koren: Node = get_tree().current_scene if (get_tree() != null and get_tree().current_scene != null) else get_parent()
	if koren != null:
		_postavi_area2d_aktivnost(koren, aktivna)

func _postavi_area2d_aktivnost(cvor: Node, aktivno: bool) -> void:
	if cvor is Area2D:
		cvor.input_pickable = aktivno
		cvor.monitoring = aktivno
		cvor.monitorable = aktivno
	for dete in cvor.get_children():
		_postavi_area2d_aktivnost(dete, aktivno)

func _postavi_vidljivost_cvora(cvor: Node, aktivan: bool) -> void:
	if cvor == null:
		return
	if cvor is CanvasItem:
		cvor.visible = aktivan
	elif cvor is CanvasLayer:
		cvor.visible = aktivan
		for dete in cvor.get_children():
			if dete is CanvasItem:
				dete.visible = aktivan
	cvor.process_mode = Node.PROCESS_MODE_INHERIT if aktivan else Node.PROCESS_MODE_DISABLED

func _postavi_pocetni_vidljivim(aktivan: bool) -> void:
	var root_ui := get_node_or_null(root_ui_putanja) as CanvasItem
	if root_ui != null:
		root_ui.visible = aktivan
	for dete in get_children():
		if dete is CanvasItem:
			dete.visible = aktivan
	self.visible = aktivan
	self.process_mode = Node.PROCESS_MODE_INHERIT if aktivan else Node.PROCESS_MODE_DISABLED

func prikazi_pocetni_ekran() -> void:
	_postavi_pocetni_vidljivim(true)
	_postavi_vidljivost_cvora(krediti_ekran, false)
	_postavi_mape_aktivnost(false)

func _on_play_pressed() -> void:
	_postavi_pocetni_vidljivim(false)
	_postavi_vidljivost_cvora(krediti_ekran, false)
	_postavi_mape_aktivnost(true)
	_osvezi_reference_dugmadi()
	_povezi_sva_dugmad()

func _on_credits_pressed() -> void:
	_postavi_pocetni_vidljivim(false)
	_postavi_mape_aktivnost(false)
	_postavi_vidljivost_cvora(krediti_ekran, true)
	_osvezi_reference_dugmadi()
	_povezi_sva_dugmad()

func _on_nazad_pressed() -> void:
	prikazi_pocetni_ekran()
