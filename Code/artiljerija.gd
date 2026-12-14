extends Node2D

#signal polja_za_napad_izracunata(polja: Array[Vector2i])
#signal ispaljeno_na_polje(cilj: Vector2i)

const VELICINA_POLJA: int = 16
const SIRINA_MAPE: int = 15
const VISINA_MAPE: int = 10
const VELICINA_ARTILJERIJE_POLJA: int = 2 # 2x2 polja
var turn
var art
@export var tileset_cvor: Node2D
@export var naziv_animacije_idle: String = "default"
@export var naziv_animacije_napada: String = "napad"
@export var podrazumevano_gleda_levo: bool = true
@export var jin:Node2D
@onready var CRect: ColorRect = get_node_or_null("ColorRect")
#@onready var Sprite: Node2D = _pronadji_vizuelni_cvor()
#@onready var anim_sprite: AnimatedSprite2D = Sprite as AnimatedSprite2D
@onready var battlecam: Camera2D = get_node_or_null("battlecam") as Camera2D

var minrange: int = 1
var maxrange: int = 15
var goy: bool = false
var moze_da_se_krece: bool = false
var selected: bool = false
var u_napadu: bool = false
var grid_pozicija: Vector2i = Vector2i.ZERO
var grid1: Array = Globals.make_grid(SIRINA_MAPE, VISINA_MAPE, 0)
var grid2: Array = []
#var _borba_inicijalizovana: bool = false
@export var Bosanskavojska: Node
@export var artiljerija: Node
@export var cetnici: Node
@export var strelci: Node
@onready var layer1: TileMapLayer = $"leveli/1/TileMapLayer"
@onready var layer2: TileMapLayer = $"leveli/1/TileMapLayer2" # zameni tačnom putanjom
@onready var cl: ColorRect = $"ColorRect"
@onready var ll :Label = $"Label"
@onready var sound :AudioStreamPlayer = $"AudioStreamPlayer"
var map1: Array = []

func maposlav() -> void:
	map1.clear()
	for x in range(15):
		var kolona: Array[int] = []
		for y in range(10):
			kolona.append(0)
		map1.append(kolona)
func atak(x):
	if x==1:
		x=1
		
func _ready() -> void:
	goy = true
	grid2 = Globals.make_grid(SIRINA_MAPE, VISINA_MAPE, 0)
	turn = 1
	maposlav()
	map1[13][3]=1
	map1[14][3]=1
	map1[13][4]=1
	map1[14][4]=1
	map1[14][7]=2
var f

#offset je 8 za x
#za y 5
var hp
var g
func _process(_delta: float) -> void:
	
	var polje1 = $"leveli/1/TileMapLayer".local_to_map(get_global_mouse_position())
	var cellx = polje1.x-6
	var celly = polje1.y+6
	if g==true or f==true:
		cl.visible=true
	else:
		cl.visible=false
	if g == true:
		if cellx>=0 and cellx<15 and celly>=0 and celly<10:
			if map1[polje1.x-6][polje1.y+5]==0 or map1[polje1.x-6][polje1.y+5]>2:
				cl.position.x=6+cellx*16-112-16-4
				cl.position.y=6+celly*16-80-4+4
		if Input.is_action_just_pressed("LC"):
			#AnimatedSprite2D.new().play()
			cetnici.get_node("AnimatedSprite2D").play("napad")
			g=false
			turn=2
	if f == true:
		
		if cellx>=0 and cellx<15 and celly>=0 and celly<10:
			if map1[polje1.x-6][polje1.y+5]==0 or map1[polje1.x-6][polje1.y+5]>2:
				cl.position.x=6+cellx*16-112-16-4
				cl.position.y=6+celly*16-80-4+4
		if Input.is_action_just_pressed("LC"):
			#AnimatedSprite2D.new().play()
			if cellx<2 and celly<3:
				sound.volume_db += 6
				sound.play()
				$"Drazodragoljube(1)/ColorRect2".scale.x -= 0.2
				if $"Drazodragoljube(1)/ColorRect2".scale.x <= 0:
					ll.visible=true
					#await get_tree().create_timer(2).timeout
			artiljerija.get_node("AnimatedSprite2D").play("napad")
			turn=2
			f=false
	#print($"leveli/1/TileMapLayer".local_to_map(get_global_mouse_position()))
	#print($"leveli/1/TileMapLayer".local_to_map(artiljerija.position))
	#print($"leveli/1/TileMapLayer".local_to_map(cetnici.position))
	if Globals.borba == true:
		#_zapocni_borbu_jednom()
		if battlecam != null:
			battlecam.make_current()
			battlecam.position = Vector2(-8, 7)
			battlecam.enabled = true
		if goy == true:
			artiljerija.position.x=90
			artiljerija.position.y=10
			cetnici.position=Vector2(100,60)
			#jin.position.y+=65
			goy=false
		if turn==1:
			if Input.is_action_just_pressed("LC"):
				var polje = $"leveli/1/TileMapLayer".local_to_map(get_global_mouse_position())
				if polje.y+5<10:
					if(map1[polje.x-6][polje.y+5]==1):
						f = true
									
						
						print("HIT")
					if(map1[polje.x-6][polje.y+5]==2):
						g=true
						print("ker")
		if turn == 2:
			jin.position.x+=16
			turn=1
			print("nnn")
			jin.get_node("AnimatedSprite2D").play("default")
	
		#obradi_klik(get_global_mouse_position())
