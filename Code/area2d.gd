extends Area2D

@export var region_name: String = "Region"
@export var region_id: int = 1
@export var target_level_path: NodePath = NodePath("../leveli/1")
@export var glow_color: Color = Color(1.0, 0.88, 0.35, 0.45)

@onready var bosna = $"../65MapBosniaAndHerzegovinaPolitical"
@onready var poly: Polygon2D = get_node_or_null("Polygon2D")
@onready var collision_poly: CollisionPolygon2D = get_node_or_null("CollisionPolygon2D")

func _ready() -> void:
	_sync_collision_from_polygon()
	_set_glow(false)
	Globals.borba = false
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)

func _sync_collision_from_polygon() -> void:
	if not poly or not collision_poly:
		return
	if poly.polygon.size() >= 3:
		collision_poly.position = poly.position
		collision_poly.rotation = poly.rotation
		collision_poly.scale = poly.scale
		collision_poly.polygon = poly.polygon
		collision_poly.disabled = false

func _set_glow(active: bool) -> void:
	if not poly:
		return
	if active:
		poly.color = glow_color
	else:
		poly.color = Color(glow_color.r, glow_color.g, glow_color.b, 0.0)

func _turn_off_siblings() -> void:
	var parent := get_parent()
	if not parent:
		return
	for child in parent.get_children():
		if child != self and child is Area2D and child.has_method("_set_glow"):
			child._set_glow(false)

func _on_mouse_entered() -> void:
	_turn_off_siblings()
	_set_glow(true)

func _on_mouse_exited() -> void:
	_set_glow(false)

func _disable_other_regions() -> void:
	input_pickable = false
	_set_glow(false)
	var parent := get_parent()
	if not parent:
		return
	for child in parent.get_children():
		if child != self and child is Area2D:
			if child.has_method("_set_glow"):
				child._set_glow(false)
			child.input_pickable = false

func _aktiviraj_tilemap_u_nivou(level_node: Node) -> void:
	# Pronalazi prvi TileMapLayer unutar izabranog nivoa i osigurava da je aktivan
	var tilemap := _pronadji_tilemap_layer(level_node)
	if tilemap:
		tilemap.visible = true
		tilemap.enabled = true
		if "izabrani_region_id" in Globals:
			Globals.izabrani_region_id = region_id

func _pronadji_tilemap_layer(root: Node) -> TileMapLayer:
	if root is TileMapLayer:
		return root
	for child in root.get_children():
		var pronadjen := _pronadji_tilemap_layer(child)
		if pronadjen != null:
			return pronadjen
	return null

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Globals.borba == false:
		if event is InputEventMouseButton and event.pressed and not event.is_echo() and event.button_index == MOUSE_BUTTON_LEFT:
			var level_node := get_node_or_null(target_level_path)
			if level_node == null:
				push_warning("Nije pronađen čvor nivoa za " + region_name + " na putanji: " + str(target_level_path))
				return

			if bosna and bosna is CanvasItem:
				bosna.visible = false

			Globals.borba = true
			_disable_other_regions()

			# Ugasi sve ostale nivoe (osim izabranog)
			var levels_parent := level_node.get_parent()
			if levels_parent:
				for lvl in levels_parent.get_children():
					if lvl == level_node:
						continue
					if lvl is CanvasItem:
						lvl.visible = false
					lvl.process_mode = Node.PROCESS_MODE_DISABLED

			# Upali samo izabrani nivo i njegov TileMapLayer
			if level_node is CanvasItem:
				level_node.visible = true
			level_node.process_mode = Node.PROCESS_MODE_INHERIT
			_aktiviraj_tilemap_u_nivou(level_node)

			if level_node.has_method("pokreni_nivo"):
				level_node.pokreni_nivo()
