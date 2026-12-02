extends Node3D
## The Hunt — playable Godot 4 migration foundation.
## All game state, HUD screens and stage models are native Godot nodes.

const IMPORTER_SCRIPT = preload("res://ui/entrance_theme_importer.gd")
const DIRECTOR_SCRIPT = preload("res://audio/entrance_music_director.gd")
const ANSWER_CUES_SCRIPT = preload("res://audio/answer_cues.gd")
const HUNTERS = ["The Professor", "The Red Raider", "El Jefe", "The Jet", "The Warden", "The Girl Genius", "The Raven"]
const LINES = {
 "The Professor":"Class is in session.",
 "The Red Raider":"Wreck 'Em! Let's see what you've got.",
 "El Jefe":"You're in my house now.",
 "The Jet":"Try and keep up!",
 "The Warden":"All rise. The Warden is now in session.",
 "The Girl Genius":"Player two has entered the game.",
 "The Raven":"Welcome to the Wolfpack."
}
# Original, playful Arianna introductions; no borrowed TV scripts.
const ARIANNA_HUNTER_BANTER = {
 "The Professor":[
  "This next Hunter knows everything. Except, apparently, when to stop correcting people.",
  "She calls herself The Professor. Her students call her the reason they need a holiday.",
  "She has more facts in her head than the rest of us have excuses. Unfortunately, she shares all of them."
 ],
 "The Red Raider":[
  "They say she never backs down from a challenge. I asked her to try being quiet. No luck.",
  "Here comes The Red Raider. The only person who treats a quiz like an away game.",
  "She brings plenty of attitude to the studio. Now we just need a few correct answers."
 ],
 "El Jefe":[
  "He insists he's the boss. Nobody's been brave enough to show him the job description.",
  "El Jefe has entered the building. The ego arrived about twenty minutes ago.",
  "He calls the shots, allegedly. The questions might have other ideas."
 ],
 "The Jet":[
  "He says he's the fastest mind in the room. He also finished the warm-up before we started it.",
  "Our next Hunter moves at the speed of light. His jokes, sadly, take the scenic route.",
  "Here comes The Jet. Good luck keeping up with him—or getting him to slow down and listen."
 ],
 "The Warden":[
  "She runs a very strict operation. Even the studio clock asked permission to tick.",
  "The Warden is here. I hope everyone's revised; she doesn't accept late homework or excuses.",
  "She's all about rules and discipline. A pity nobody told her this is supposed to be fun."
 ],
 "The Girl Genius":[
  "She can solve almost anything. Getting her away from her games is another matter.",
  "The Girl Genius is here. She says this should be easy mode. We shall see about that.",
  "She's clever, confident, and convinced she's the main character. Let's test that theory."
 ]
}
const ARIANNA_RAVEN_BANTER = [
 "And now, the one who thinks he owns the entire studio. To be fair, he may have the keys.",
 "It's The Raven. He asked for dramatic lighting. We gave him a desk lamp and a challenge.",
 "The Wolfpack's final boss has arrived. Try not to encourage the entrance music."
]
const QUESTIONS = [
 ["What is the capital of Canada?", ["Ottawa", "Toronto", "Vancouver", "Montreal"], 0],
 ["Which planet is called the Red Planet?", ["Jupiter", "Mars", "Mercury", "Venus"], 1],
 ["How many sides does a hexagon have?", ["Five", "Seven", "Six", "Eight"], 2],
 ["Which element has symbol Au?", ["Gold", "Silver", "Argon", "Iron"], 0],
 ["What is 12 times 8?", ["86", "88", "96", "108"], 2],
 ["Which ocean is the largest?", ["Indian", "Pacific", "Atlantic", "Arctic"], 1],
 ["What is the square root of 144?", ["11", "14", "12", "16"], 2],
 ["Who painted the Mona Lisa?", ["Raphael", "Leonardo da Vinci", "Van Gogh", "Michelangelo"], 1],
 ["Which country contains Kyoto?", ["Japan", "China", "Thailand", "South Korea"], 0],
 ["What does CPU stand for?", ["Central Power Unit", "Computer Processing User", "Central Processing Unit", "Core Peripheral Unit"], 2],
 ["Which sport traditionally uses a puck?", ["Soccer", "Hockey", "Baseball", "Tennis"], 1],
 ["How many degrees are in a right angle?", ["45", "180", "90", "360"], 2],
 ["Which gas do plants absorb?", ["Oxygen", "Hydrogen", "Carbon dioxide", "Helium"], 2],
 ["Which musical instrument has black and white keys?", ["Piano", "Trumpet", "Violin", "Trombone"], 0],
 ["What is the capital of Australia?", ["Sydney", "Melbourne", "Canberra", "Brisbane"], 2],
 ["How many months are in a year?", ["10", "11", "12", "13"], 2],
 ["What is the fastest land animal?", ["Lion", "Cheetah", "Horse", "Greyhound"], 1],
 ["What is water's chemical formula?", ["CO2", "H2O", "O2", "NaCl"], 1],
 ["What year did people first land on the Moon?", ["1972", "1959", "1969", "1981"], 2],
 ["Which country is Rome in?", ["Spain", "Italy", "Greece", "France"], 1]
]
const RED = Color("#c92035")
const ORANGE = Color("#e17830")
const DARK = Color("#0c101a")
const BLUE = Color("#163c56")
const WHITE = Color("#edf4fb")
const SKIN = Color("#d9a17b")
const SLOGANS = {
 "opening":"Let the Hunt Begin!",
 "builder":"The Hunt Starts Here!",
 "entrance":"You're in Their Territory Now!",
 "pressure":"The Pack Is Closing In!",
 "offers":"Run With the Pack… or Fall Behind!",
 "btw":"Time to Face the Pack!",
 "raven":"The Raven Awaits!",
 "final":"There's Nowhere Left to Hide!"
}

const HUNTER_SHOW_LOOKS = {
 "The Professor":{"name":"KARLI-RAE GOMEZ","tagline":"CLASS IS IN SESSION","primary":Color("#8c1234"),"accent":Color("#eab55c"),"tempo":2.3},
 "The Red Raider":{"name":"SCARLETT RAINES","tagline":"WRECK 'EM!","primary":Color("#df1028"),"accent":Color("#f3f4f6"),"tempo":5.8},
 "El Jefe":{"name":"ERIC HERRERA","tagline":"YOU'RE IN MY HOUSE","primary":Color("#21476b"),"accent":Color("#e8bb72"),"tempo":3.1},
 "The Jet":{"name":"JUSTIN SILVA","tagline":"TRY AND KEEP UP","primary":Color("#116ca2"),"accent":Color("#bce9fb"),"tempo":5.2},
 "The Warden":{"name":"ABBY WARREN","tagline":"ALL RISE","primary":Color("#393a48"),"accent":Color("#df6f5c"),"tempo":2.7},
 "The Girl Genius":{"name":"JENNY KAY","tagline":"PLAYER TWO HAS ENTERED","primary":Color("#e7439a"),"accent":Color("#f4d287"),"tempo":4.1},
 "The Raven":{"name":"THE WOLFPACK LEADER","tagline":"WELCOME TO THE WOLFPACK","primary":Color("#171825"),"accent":Color("#fd791c"),"tempo":3.9}
}

var mode := "hunt"
var phase := "menu"
var question_index := 0
var answer_number := 0
var right_answers := 0
var time_remaining := 60.0
var individual_money := 0
var team_money := 0
var surviving := 0
var contestant_index := 0
var contestant_names: Array = ["Contestant 1", "Contestant 2", "Contestant 3", "Contestant 4"]
var contestant_styles: Array = []
var round_results: Array = []
var perfect_rounds := 0
var offered_money := 0
var perfect_bonus := 0
var current_hunter := "The Professor"
var available_round_hunters: Array[String] = []
var btw_lineup: Array[String] = []
var used_intro_banter: Dictionary = {}
var last_intro_joke := ""
var player_steps := 2
var hunter_steps := 0
var final_score := 0
var raven_score := 0
var final_stage := "team"
var double_or_nothing := false
var btw_hunters := 2
var btw_clock := 75.0
var btw_turn := "player"
var btw_ai_seconds := 0
var btw_cash_failed := false
var head_player_answer := -1
var head_hunter_answer := -1
var final_target := 0
var raven_ai_seconds := 0
var raven_accuracy := 0.73
var total_elapsed := 0.0
var walking := false
var entrance_light: OmniLight3D
var entrance_banner: Label3D
var warning_light: OmniLight3D
var show_camera: Camera3D
var board_marks: Array[Label3D] = []
var hunt_board_cells: Array[MeshInstance3D] = []
var btw_actors: Array[Node3D] = []
var btw_spotlights: Array[OmniLight3D] = []
var btw_clock_display: Label3D
var btw_hunter_clock_display: Label3D
var btw_selection_banner: Label3D
var btw_player_actor: Node3D
var studio_camera_shot := "wide"
var host_avatar: Node3D
var bridge_lights: Array[MeshInstance3D] = []
var hunter_tron: Node3D
var tron_title: Label3D
var tron_real_name: Label3D
var tron_tagline: Label3D
var tron_backdrop: MeshInstance3D
var tron_frames: Array[MeshInstance3D] = []
var tron_side_lights: Array[OmniLight3D] = []
var tron_glow_strips: Array[MeshInstance3D] = []
var tron_primary: Color = RED
var tron_accent: Color = ORANGE
var tron_active := false
var host_rear_screen: Node3D
var host_rear_title: Label3D
var uk_led_banks: Array[MeshInstance3D] = []
var entrance_waypoints: Array[Vector3] = []
var tilt_table: Node3D
var walkway_phase := 0.0
var marquee_lamps: Array[OmniLight3D] = []
var marquee_tiles: Array[MeshInstance3D] = []
var studio_fx_clock := 0.0
var studio_burst := 0.0
var walk_elapsed := 0.0
var hunter_avatar: Node3D
var hunter_target: Vector3
var contestant_avatar: Node3D
var studio: Node3D
var camera: Camera3D
var animation_player: AnimationPlayer
var light_main: DirectionalLight3D
var dialogue_panel: PanelContainer
var dialogue_speaker: Label
var dialogue_line: Label
var dialogue_advance: Button
var dialogue_queue: Array[String] = []
var dialogue_active := false
var question_panel: PanelContainer
var question_column: VBoxContainer
var question_title: Label
var broadcast_clock: Label
var answer_grid: GridContainer
var question_buttons: Array[Button] = []
var question_mode := false
var ui: CanvasLayer
var panel: PanelContainer
var content: VBoxContainer
var prize_label: Label3D
var table_prize: Label3D
var stage_clock: Label3D
var status_label: Label
var timer_label: Label
var cash_label: Label
var headline: Label
var victory_confetti: Node3D
var raven_defeated_celebration := false
var answer_cues: Node
var music_director: Node
var music_importer: Control
var entrance_video_overlay: Control
var entrance_video_player: VideoStreamPlayer
var video_import_dialog: FileDialog
var intro_video_hunter := ""
var countdown: Timer
var message := ""
var rng := RandomNumberGenerator.new()

func _ready() -> void:
 rng.randomize()
 for i in range(4):
  contestant_styles.append({"name":"Contestant %d" % [i+1],"skin":"Medium","hair":"Brown","hairStyle":"Short","outfit":"Red","glasses":"No","braces":"No","gender":"Female","height_inches":66})
 _load_contestants()
 _setup_world()
 _setup_ui()
 answer_cues=ANSWER_CUES_SCRIPT.new()
 add_child(answer_cues)
 music_director = DIRECTOR_SCRIPT.new()
 add_child(music_director)
 music_importer = IMPORTER_SCRIPT.new()
 music_importer.visible = false
 music_importer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 ui.add_child(music_importer)
 music_importer.entrance_theme_changed.connect(_on_theme_changed)
 music_importer.music_volume_changed.connect(_on_music_volume_changed)
 _setup_entrance_video()
 countdown = Timer.new()
 countdown.wait_time = 1.0
 countdown.timeout.connect(_tick)
 add_child(countdown)
 _main_menu()

func _setup_world() -> void:
 camera = Camera3D.new()
 camera.position = Vector3(0, 7.0, 15.0)
 camera.fov=61.0
 camera.fov = 73.0
 add_child(camera)
 camera.look_at(Vector3(0, 1.8, -2.1))
 camera.current = true
 var sun := DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-60,-30,0)
 sun.light_energy = 1.3
 add_child(sun)
 var world_env := WorldEnvironment.new()
 var env := Environment.new()
 env.background_mode = Environment.BG_COLOR
 env.background_color = Color("#070910")
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color("#8e9baa")
 env.ambient_light_energy = 0.75
 world_env.environment = env
 add_child(world_env)
 _rebuild_studio()

func _mat(color: Color, glowing := false) -> StandardMaterial3D:
 var result := StandardMaterial3D.new()
 result.albedo_color = color
 result.metallic = 0.4 if not glowing else 0.05
 result.roughness = 0.34
 if glowing:
  result.emission_enabled = true
  result.emission = color
  result.emission_energy_multiplier = 1.2
 return result

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, glowing := false) -> MeshInstance3D:
 var mesh := MeshInstance3D.new()
 var cube := BoxMesh.new()
 cube.size = size
 mesh.mesh = cube
 mesh.material_override = _mat(color, glowing)
 mesh.position = pos
 parent.add_child(mesh)
 return mesh

func _text(parent: Node3D, words: String, pos: Vector3, font_size: int = 72, scale_factor := 0.008, color: Color = WHITE) -> Label3D:
 var label := Label3D.new()
 label.text = words
 label.font_size = font_size
 label.pixel_size = scale_factor
 label.modulate = color
 label.outline_size = 10
 label.outline_modulate = Color.BLACK
 label.position = pos
 label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 label.no_depth_test = true
 parent.add_child(label)
 return label

func _arch(parent: Node3D, x: float, z: float) -> void:
 _box(parent,Vector3(3.7,5.0,1.0),Vector3(x,2.5,z),Color("#302b31"))
 _box(parent,Vector3(2.6,4.05,1.08),Vector3(x,2.1,z+0.06),Color("#080809"))
 _box(parent,Vector3(3.8,0.17,1.2),Vector3(x,4.95,z),ORANGE,true)
 _box(parent,Vector3(0.14,4.5,1.3),Vector3(x-1.45,2.3,z),RED,true)
 _box(parent,Vector3(0.14,4.5,1.3),Vector3(x+1.45,2.3,z),RED,true)
 for i in range(4):
  _box(parent,Vector3(3.6-float(i)*0.3,0.18,1.1),Vector3(x,4.5-float(i)*0.5,z-0.08),Color("#24232b"))
 _text(parent,"HUNTER'S LAIR",Vector3(x,5.55,z+0.65),50,0.006,ORANGE)

func _ellipsoid(parent: Node3D, part_name: String, center: Vector3, radii: Vector3, color: Color) -> MeshInstance3D:
 var part:=MeshInstance3D.new()
 part.name=part_name
 var shape:=SphereMesh.new()
 shape.radius=1.0
 shape.height=2.0
 shape.radial_segments=20
 shape.rings=12
 part.mesh=shape
 part.position=center
 part.scale=radii
 part.material_override=_mat(color)
 parent.add_child(part)
 return part

func _rounded_limb(parent: Node3D, part_name: String, center: Vector3, radius: float, length: float, color: Color, angle_degrees: float=0.0) -> MeshInstance3D:
 var part:=MeshInstance3D.new()
 part.name=part_name
 var shape:=CapsuleMesh.new()
 shape.radius=radius
 shape.height=length
 shape.radial_segments=14
 shape.rings=6
 part.mesh=shape
 part.material_override=_mat(color)
 part.position=center
 part.rotation_degrees.z=angle_degrees
 parent.add_child(part)
 return part

func _hair_shape(actor: Node3D, hair: Color, style: String="Short") -> void:
 if style=="Bald":
  return
 _ellipsoid(actor,"HairCrown",Vector3(0,2.40,-0.035),Vector3(0.36,0.18,0.32),hair)
 _ellipsoid(actor,"HairFringe",Vector3(-0.09,2.35,0.21),Vector3(0.26,0.10,0.12),hair)
 if style in ["Long","Curly"]:
  for side in [-1.0,1.0]:
   var lock:=_rounded_limb(actor,"HairLock",Vector3(side*0.30,2.13,-0.13),0.11,0.58,hair)
   if style=="Curly":
    lock.scale=Vector3(1.2,0.85,1.2)
 if style=="Curly":
  for i in range(5):
   _ellipsoid(actor,"Curl",Vector3(-0.28+float(i)*0.14,2.48,0.0),Vector3(0.13,0.14,0.14),hair)

func _avatar(parent: Node3D, body_color: Color, face: Color, glasses := false, braces := false) -> Node3D:
 # Original smooth-shaded broadcast character. All parts are editable meshes,
 # with face details facing positive Z toward the studio's principal camera.
 var actor:=Node3D.new()
 actor.name="BroadcastCharacter"
 parent.add_child(actor)
 # Anatomical volumes in place of the old stacked rectangular prisms.
 var pants:=Color("#20222d")
 var shirt:=Color("#ded7cf")
 var shoe:=Color("#13131c")
 _ellipsoid(actor,"JacketTorso",Vector3(0,1.36,-0.02),Vector3(0.47,0.59,0.30),body_color)
 _ellipsoid(actor,"ShirtFront",Vector3(0,1.49,0.245),Vector3(0.20,0.38,0.080),shirt)
 _ellipsoid(actor,"Neck",Vector3(0,1.96,0),Vector3(0.16,0.17,0.16),face)
 for side in [-1.0,1.0]:
  _rounded_limb(actor,"Leg",Vector3(side*0.205,0.55,-0.03),0.145,0.97,pants,side*2.0)
  _ellipsoid(actor,"Shoe",Vector3(side*0.205,0.12,0.13),Vector3(0.19,0.12,0.31),shoe)
  _rounded_limb(actor,"RightArm" if side>0.0 else "LeftArm",Vector3(side*0.53,1.36,0),0.145,0.75,body_color,side*12.0)
  _ellipsoid(actor,"Hand",Vector3(side*0.61,0.96,0.10),Vector3(0.12,0.16,0.11),face)
  var lapel:=_ellipsoid(actor,"Lapel",Vector3(side*0.21,1.68,0.255),Vector3(0.13,0.30,0.065),body_color.lightened(0.12))
  lapel.rotation_degrees.z=-side*26.0
 _ellipsoid(actor,"Head",Vector3(0,2.22,0),Vector3(0.33,0.41,0.31),face)
 for side in [-1.0,1.0]:
  _ellipsoid(actor,"Ear",Vector3(side*0.335,2.19,0),Vector3(0.065,0.115,0.07),face)
  _ellipsoid(actor,"EyeWhite",Vector3(side*0.14,2.23,0.285),Vector3(0.094,0.060,0.038),Color("#f5f3ec"))
  _ellipsoid(actor,"Iris",Vector3(side*0.14,2.23,0.323),Vector3(0.037,0.045,0.015),Color("#443b38"))
  _ellipsoid(actor,"Brow",Vector3(side*0.14,2.335,0.283),Vector3(0.11,0.022,0.024),Color("#593c35"))
 _ellipsoid(actor,"Nose",Vector3(0,2.115,0.314),Vector3(0.066,0.105,0.078),face.lightened(0.06))
 _ellipsoid(actor,"Mouth",Vector3(0,1.988,0.285),Vector3(0.145,0.032,0.025),Color("#723f43"))
 if glasses:
  # Three-dimensional rims and bridge, not solid rectangular glasses.
  for side in [-1.0,1.0]:
   var lens:=MeshInstance3D.new()
   lens.name="GlassesFrame"
   var ring:=TorusMesh.new()
   ring.inner_radius=0.115
   ring.outer_radius=0.131
   ring.rings=8
   ring.ring_segments=24
   lens.mesh=ring
   lens.rotation_degrees.x=90.0
   lens.position=Vector3(side*0.152,2.23,0.348)
   lens.material_override=_mat(RED)
   actor.add_child(lens)
  _ellipsoid(actor,"GlassesBridge",Vector3(0,2.23,0.35),Vector3(0.049,0.018,0.022),RED)
 if braces:
  _ellipsoid(actor,"BracesSmile",Vector3(0,1.99,0.312),Vector3(0.145,0.034,0.018),Color("#f9f5ec"))
  for i in range(5):
   _ellipsoid(actor,"Bracket",Vector3(-0.098+float(i)*0.049,1.99,0.331),Vector3(0.016,0.022,0.008),Color("#b4c6d1"))
 return actor


func _cylinder(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color, glowing := false) -> MeshInstance3D:
 var instance := MeshInstance3D.new()
 var mesh := CylinderMesh.new()
 mesh.top_radius=radius
 mesh.bottom_radius=radius
 mesh.height=height
 instance.mesh=mesh
 instance.material_override=_mat(color,glowing)
 instance.position=pos
 parent.add_child(instance)
 return instance

func _ring(parent: Node3D, radius: float, pos: Vector3, color: Color) -> void:
 var instance := MeshInstance3D.new()
 var ring := TorusMesh.new()
 ring.inner_radius=radius-0.08
 ring.outer_radius=radius+0.08
 instance.mesh=ring
 instance.material_override=_mat(color,true)
 instance.position=pos
 parent.add_child(instance)

func _featured_hunter(name: String) -> Node3D:
 var jacket := Color("#202536")
 var hair := Color("#392c34")
 var glasses := false
 var braces := false
 match name:
  "The Professor":
   jacket=Color("#b6233e")
   hair=Color("#edc878")
   glasses=true
   # Adult Karli-Rae Gomez: retain her glasses, no orthodontic braces.
   braces=false
  "The Girl Genius":
   jacket=Color("#663b86")
   hair=Color("#f044ae")
   glasses=true
   braces=true
  "The Red Raider":
   jacket=Color("#b5222b")
   hair=Color("#a13833")
  "El Jefe":
   jacket=Color("#304568")
  "The Jet":
   jacket=Color("#2854a1")
  "The Warden":
   jacket=Color("#48404e")
   hair=Color("#95714e")
 var model := _avatar(studio,jacket,SKIN,glasses,braces)
 model.name=name.replace(" ","")
 _hair_shape(model,hair,"Long" if name in ["The Professor","The Girl Genius","The Warden","The Red Raider"] else "Short")
 if name=="The Professor":
  # Adult Karli-Rae's distinctive warm gold glasses chain.
  for side in [-1.0,1.0]:
   var chain:=_rounded_limb(model,"GlassesChain",Vector3(side*0.34,1.94,0.17),0.016,0.57,Color("#edbf83"))
   chain.rotation_degrees.z=side*8.0
 if name=="The Girl Genius":
  _rounded_limb(model,"BlondeStreak",Vector3(-0.27,2.29,0.13),0.055,0.34,Color("#f5dc9d"))
 if name=="The Red Raider":
  _ellipsoid(model,"RedRaiderPin",Vector3(0,1.48,0.31),Vector3(0.12,0.13,0.02),WHITE)
 if name=="The Raven":
  _ellipsoid(model,"RavenLapelPin",Vector3(0.27,1.66,0.32),Vector3(0.065,0.12,0.025),ORANGE)
 return model

func _featured_contestant(index: int) -> Node3D:
 var look: Dictionary=contestant_styles[clampi(index,0,contestant_styles.size()-1)]
 var jackets: Dictionary={"Purple":Color("#693b85"),"Red":Color("#a92839"),"Blue":Color("#31569b"),"Green":Color("#257957"),"Gold":Color("#be9e4c"),"Black":Color("#252531")}
 var skins: Dictionary={"Light":Color("#efc7a7"),"Medium":Color("#d9a17b"),"Tan":Color("#b77b55"),"Dark":Color("#7b4d38")}
 var hairs: Dictionary={"Brown":Color("#5a3b2d"),"Black":Color("#27222a"),"Blonde":Color("#e6c271"),"Red":Color("#b24a38"),"Gray":Color("#999aa6")}
 var coat: Color=jackets.get(str(look.get("outfit","Red")),RED)
 var complexion: Color=skins.get(str(look.get("skin","Medium")),SKIN)
 var hair: Color=hairs.get(str(look.get("hair","Brown")),Color("#5a3b2d"))
 var has_glasses: bool=str(look.get("glasses","No"))=="Yes"
 var has_braces: bool=str(look.get("braces","No"))=="Yes"
 var model:=_avatar(studio,coat,complexion,has_glasses,has_braces)
 _hair_shape(model,hair,str(look.get("hairStyle","Short")))
 model.scale.y=clampf(float(look.get("height_inches",66))/66.0,0.84,1.18)
 return model

func _add_stage_spectacle() -> void:
 # Sweeping ring of practical bulbs and staggered animated red/gold LED tiles.
 # Mesh light bars are inexpensive and animate independently of the quiz HUD.
 for i in range(20):
  var angle := float(i)*TAU/20.0
  var x := sin(angle)*9.3
  var z := cos(angle)*6.5-0.4
  var tile:=_box(studio,Vector3(0.58,0.085,0.86),Vector3(x,0.065,z),RED if i%2==0 else ORANGE,true)
  tile.rotation.y=angle
  marquee_tiles.append(tile)
 for i in range(12):
  var x := (float(i)-5.5)*1.8
  var strip:=_box(studio,Vector3(0.95,0.18,0.16),Vector3(x,6.0,-7.66),RED if i%2==0 else ORANGE,true)
  marquee_tiles.append(strip)
 for i in range(6):
  var pod:=OmniLight3D.new()
  var angle:=float(i)*TAU/6.0
  pod.position=Vector3(sin(angle)*6.2,5.4,cos(angle)*4.7-0.8)
  pod.light_color=RED if i%2==0 else ORANGE
  pod.light_energy=1.6
  pod.omni_range=7.0
  studio.add_child(pod)
  marquee_lamps.append(pod)
 # Illuminated side wings and layered tunnel surround.
 for side in [-1.0,1.0]:
  for height in [0.85,2.1,3.4,4.7]:
   _box(studio,Vector3(0.24,0.12,2.5),Vector3(side*10.6,height,-4.8),ORANGE if height>3.0 else RED,true)
 for index in range(5):
  var y:=0.68+float(index)*0.63
  _box(studio,Vector3(0.12,0.085,1.5),Vector3(5.96,y,-6.3),RED,true)
  _box(studio,Vector3(0.12,0.085,1.5),Vector3(9.44,y,-6.3),ORANGE,true)

func _animate_stage_lights(delta: float) -> void:
 studio_fx_clock+=delta
 studio_burst=maxf(0.0,studio_burst-delta*1.5)
 walkway_phase+=delta
 for i in range(bridge_lights.size()):
  var bar:=bridge_lights[i]
  if is_instance_valid(bar):
   var lit:bool=walking and int(floor(walkway_phase*7.0))%maxi(1,bridge_lights.size())==i
   bar.scale.y=1.65 if lit else 1.0
 var entrance_mode:=walking or phase=="entrance" or phase=="btw_intro"
 var pressure_mode:=phase=="head_to_head" and hunter_steps>=player_steps-1
 var period:=0.18 if entrance_mode else 0.42 if pressure_mode else 0.8
 var sequence:=int(floor(studio_fx_clock/period))
 for i in range(marquee_tiles.size()):
  var tile:=marquee_tiles[i]
  if is_instance_valid(tile):
   var active: bool=(i+sequence)%4<=1
   tile.scale.y=1.25 if active else 0.65
   tile.visible=active or studio_burst>0.05
 for i in range(marquee_lamps.size()):
  var lamp:=marquee_lamps[i]
  if is_instance_valid(lamp):
   var strength:=0.75+0.5*(1.0+sin(studio_fx_clock*(7.0 if entrance_mode else 2.0)+float(i)*1.2))
   lamp.light_energy=strength+studio_burst*2.4
 if entrance_light != null and is_instance_valid(entrance_light) and not walking:
  entrance_light.light_energy=(3.5+1.2*sin(studio_fx_clock*1.8)) if entrance_mode else 2.2

func _build_ravens_lair_architecture() -> void:
 # Original Raven's Lair: asymmetric architectural wings frame a clear
 # rear cave entrance. No copied television set pieces or licensed assets.
 var root:=Node3D.new()
 root.name="RavensLairArchitecture"
 studio.add_child(root)
 var stone:=Color("#141019")
 var shadow:=Color("#241724")
 var gold:=Color("#ed9a48")
 _box(root,Vector3(33.0,0.14,28.0),Vector3(0,-0.055,-3.2),Color("#101014"))
 # The central -Z lane is reserved for the cave, bridge, and raised chair.
 for side in [-1.0,1.0]:
  for i in range(4):
   var spread:float=float(i)*1.55
   var x:float=side*(4.6+spread)
   var z:float=-13.7+float(i)*1.5
   var wing:=_box(root,Vector3(0.65,5.8-spread*0.40,2.8),Vector3(x,3.0-spread*0.18,z),stone)
   wing.rotation_degrees.z=-side*(10.0+float(i)*4.0)
   var edge:=_box(root,Vector3(0.13,4.4-spread*0.26,2.90),Vector3(x-side*0.37,3.02-spread*0.20,z+0.03),RED,true)
   edge.rotation_degrees.z=wing.rotation_degrees.z
   _box(root,Vector3(0.75,0.19,2.65),Vector3(x,5.8-spread*0.40,z),gold,true)
  # Keep tall stone sidewalls outside the play lanes.
  _box(root,Vector3(0.8,5.8,13.5),Vector3(side*12.25,2.8,-5.4),shadow)
  for n in range(7):
   var zstrip:float=-11.0+float(n)*1.65
   _box(root,Vector3(0.23,0.12,1.05),Vector3(side*11.75,4.4,zstrip),RED if n%2==0 else gold,true)
 # Twin chevrons produce an original raven-wing silhouette above the cave.
 for side in [-1.0,1.0]:
  for n in range(4):
   var beam:=_box(root,Vector3(2.7,0.22,0.30),Vector3(side*(2.6+float(n)*1.65),6.40-float(n)*0.48,-13.9),gold if n==0 else RED,true)
   beam.rotation_degrees.z=-side*18.0
 _text(root,"THE RAVEN'S LAIR",Vector3(0,6.50,-14.22),66,0.0048,WHITE)

func _build_wolfpack_coliseum_architecture() -> void:
 # A wide, geometric wolf-head-inspired arch and overhead gallery.
 # Clearances preserve seven Hunter podiums, both clocks, and the player.
 var root:=Node3D.new()
 root.name="WolfpackColiseumArchitecture"
 studio.add_child(root)
 var graphite:=Color("#191722")
 var chrome:=Color("#51505f")
 var amber:=Color("#ffb24a")
 _box(root,Vector3(32.0,0.16,27.5),Vector3(0,-0.045,-3.4),Color("#15131d"))
 # Split faceted arch: ears at the outer corners, no centre leg over rostrums.
 for side in [-1.0,1.0]:
  var upright:=_box(root,Vector3(0.75,6.45,0.75),Vector3(side*12.0,3.2,-7.8),graphite)
  upright.rotation_degrees.z=-side*8.0
  var led:=_box(root,Vector3(0.16,5.7,0.84),Vector3(side*11.70,3.0,-7.75),RED,true)
  led.rotation_degrees.z=-side*8.0
  var ear:=_box(root,Vector3(3.4,0.65,0.80),Vector3(side*9.6,6.5,-8.0),chrome)
  ear.rotation_degrees.z=side*24.0
  var ear_led:=_box(root,Vector3(3.25,0.12,0.87),Vector3(side*9.55,6.82,-7.95),amber,true)
  ear_led.rotation_degrees.z=side*24.0
  for i in range(8):
   _box(root,Vector3(0.22,0.20,0.9),Vector3(side*14.1,0.65+float(i)*0.70,-5.6),amber if i%2==0 else RED,true)
 # The entire arch stays above and behind the existing Hunter gallery.
 _box(root,Vector3(18.0,0.7,0.75),Vector3(0,6.25,-8.0),graphite)
 _box(root,Vector3(18.2,0.15,0.81),Vector3(0,6.67,-7.96),amber,true)
 for n in range(9):
  _box(root,Vector3(0.12,0.45,0.84),Vector3(-7.6+float(n)*1.9,6.2,-7.96),RED,true)
 # Original central wolf insignia, geometric rather than borrowed logos.
 for side in [-1.0,1.0]:
  var cheek:=_box(root,Vector3(1.6,0.23,0.22),Vector3(side*1.0,6.00,-7.45),amber,true)
  cheek.rotation_degrees.z=-side*27.0
 _text(root,"WOLFPACK COLISEUM",Vector3(0,7.10,-8.18),60,0.005,WHITE)
 # Runway lighting leads to the central contestant station, off the clock faces.
 for i in range(6):
  var z:float=6.1+float(i)*1.2
  for side in [-1.0,1.0]:
   _box(root,Vector3(0.18,0.07,0.74),Vector3(side*2.9,0.045,z),RED if i%2==0 else amber,true)

func _build_studio_production_details() -> void:
 # Scenic polish and practical light fixtures, outside gameplay collisions.
 var details:=Node3D.new()
 details.name="StudioProductionDetails"
 studio.add_child(details)
 var edge:Color=Color("#ffaf56") if mode=="btw" else Color("#bf3944")
 var charcoal:=Color("#25212c")
 # Floating truss, ceiling beams and color-coded broadcast lamps.
 for z in [-11.8,-8.0,-4.4,0.0,4.6]:
  _box(details,Vector3(29.0,0.19,0.21),Vector3(0,7.8,z),charcoal)
  for side in [-1.0,1.0]:
   _box(details,Vector3(0.2,0.2,0.9),Vector3(side*13.8,7.75,z),edge,true)
 for side in [-1.0,1.0]:
  for i in range(9):
   var z:float=-10.2+float(i)*2.15
   _box(details,Vector3(0.30,0.14,1.16),Vector3(side*15.2,0.10,z),edge if i%2==0 else RED,true)
   # Side audience seating, outside the 3D camera/gameplay centre lane.
   for rank in range(3):
    var row_z:float=-6.5+float(i)*1.32
    if i<7:
     _box(details,Vector3(1.1,0.34,0.76),Vector3(side*(15.1+float(rank)*0.32),0.35+float(rank)*0.38,row_z),charcoal)
 # Array of floor seams catches studio lights without covering the play zones.
 for i in range(9):
  var z:float=-11.0+float(i)*2.45
  for side in [-1.0,1.0]:
   _box(details,Vector3(2.1,0.035,0.045),Vector3(side*10.1,0.015,z),edge,true)

func _build_hunter_entrance_graphics() -> void:
 # Procedural animated titantron accents continue to work without videos.
 var graphics:=Node3D.new()
 graphics.name="HunterEntranceMotionGraphics"
 studio.add_child(graphics)
 for side in [-1.0,1.0]:
  for i in range(5):
   var slash:=_box(graphics,Vector3(0.21,0.72,0.10),Vector3(side*(5.2+float(i)*0.87),5.95-float(i)*0.21,-13.95),RED if i%2==0 else ORANGE,true)
   slash.rotation_degrees.z=side*27.0
   marquee_tiles.append(slash)

func _rebuild_studio() -> void:
 board_marks.clear()
 hunt_board_cells.clear()
 btw_actors.clear()
 btw_spotlights.clear()
 btw_clock_display=null
 btw_hunter_clock_display=null
 btw_selection_banner=null
 btw_player_actor=null
 bridge_lights.clear()
 tron_frames.clear()
 tron_side_lights.clear()
 tron_glow_strips.clear()
 uk_led_banks.clear()
 tron_active=false
 marquee_lamps.clear()
 marquee_tiles.clear()
 studio_fx_clock=0.0
 if studio != null:
  studio.queue_free()
 studio = Node3D.new()
 studio.name = "WolfpackStudio_%s" % mode
 add_child(studio)
 _box(studio,Vector3(34,0.35,32),Vector3(0,-0.3,-3.4),Color("#131b27"))
 _box(studio,Vector3(34,8,0.35),Vector3(0,3.4,-15.0),Color("#111723"))
 if mode=="hunt":
  _build_ravens_lair_architecture()
 else:
  _build_wolfpack_coliseum_architecture()
 _build_studio_production_details()
 _build_uk_side_led_banks()
 if mode=="hunt":
  _build_lair_bridge()
  _build_hunter_entrance_graphics()
  _build_hunter_titantron()
  _build_host_rear_screen()
 else:
  # Coliseum's own elevated arch replaces the old generic entrance arch.
  pass
 entrance_banner=_text(studio,"",Vector3(0.0,5.3,-11.0) if mode=="hunt" else Vector3(7.7,4.45,-6.52),42,0.005,WHITE)
 entrance_light=OmniLight3D.new()
 entrance_light.position=Vector3(0.0,4.0,-11.0) if mode=="hunt" else Vector3(7.7,3.0,-6.2)
 entrance_light.light_color=RED
 entrance_light.light_energy=4.5
 entrance_light.omni_range=8
 studio.add_child(entrance_light)
 warning_light=OmniLight3D.new()
 warning_light.position=Vector3(0,3.5,1.2)
 warning_light.light_color=RED
 warning_light.light_energy=0.0
 warning_light.omni_range=7
 studio.add_child(warning_light)
 # UK-style vertical banks now frame the outside of the set.
 for side in [-1.0,1.0]:
  var spotlight := OmniLight3D.new()
  spotlight.position=Vector3(12.8*side,5.2,-0.6)
  spotlight.light_color=ORANGE if side>0.0 else RED
  spotlight.light_energy=3.4
  spotlight.omni_range=14
  studio.add_child(spotlight)
 if mode == "hunt":
  _build_hunt_table()
 else:
  _build_btw_stage()
 # Arianna Dawson holds the host side of the stage.
 host_avatar=_avatar(studio,Color("#25212b"),SKIN,true,true)
 host_avatar.name="AriannaDawson"
 host_avatar.position=Vector3(-9.8,0,-3.4)
 _hair_shape(host_avatar,Color("#bd543c"),"Long")
 _ellipsoid(host_avatar,"HostRedScarf",Vector3(0,1.58,0.32),Vector3(0.12,0.27,0.04),RED)
 _text(studio,"ARIANNA DAWSON",Vector3(-9.8,3.0,-3.3),42,0.004,WHITE)
 hunter_avatar = _featured_hunter("The Professor")
 hunter_avatar.position=entrance_waypoints[0] if mode=="hunt" else Vector3(7.7,0,-6.8)
 hunter_avatar.visible=false
 contestant_avatar = _avatar(studio,Color("#a41e31"),SKIN)
 contestant_avatar.position=Vector3(0,0,6.3)
 contestant_avatar.visible=false
 _update_3d_screens()

func _build_uk_side_led_banks() -> void:
 # Each slim vertical lighting bank echoes the UK studio's framing.
 # Keep the center and the bridge completely unobstructed.
 for side in [-1.0,1.0]:
  for column in range(3):
   var x:float=side*(15.0+float(column)*0.47)
   var base:=_box(studio,Vector3(0.20,5.7,0.23),Vector3(x,2.85,-1.0),Color("#1d1926"))
   base.name="UKSideLEDColumn"
   for j in range(12):
    var y:float=0.52+float(j)*0.43
    var segment:=_box(studio,Vector3(0.14,0.28,0.30),Vector3(x,y,-0.72),RED if (j+column)%2==0 else ORANGE,true)
    uk_led_banks.append(segment)

func _build_host_rear_screen() -> void:
 # Dedicated broadcast panel behind Arianna rather than behind the chase desk.
 host_rear_screen=Node3D.new()
 host_rear_screen.name="AriannaBackdropScreen"
 host_rear_screen.position=Vector3(-10.15,0,-7.65)
 host_rear_screen.rotation_degrees.y=18.0
 studio.add_child(host_rear_screen)
 _box(host_rear_screen,Vector3(5.55,3.3,0.32),Vector3(0,3.1,-0.12),Color("#13131c"))
 _box(host_rear_screen,Vector3(5.18,2.9,0.12),Vector3(0,3.12,0.15),Color("#541b2a"),true)
 for y in [1.55,4.70]:
  _box(host_rear_screen,Vector3(5.7,0.1,0.25),Vector3(0,y,0.20),ORANGE,true)
 for x in [-2.72,2.72]:
  _box(host_rear_screen,Vector3(0.11,3.25,0.22),Vector3(x,3.13,0.20),RED,true)
 host_rear_title=_text(host_rear_screen,"THE HUNT",Vector3(0,3.58,0.35),99,0.0061,WHITE)
 _text(host_rear_screen,"WOLFPACK STUDIOS",Vector3(0,2.53,0.38),50,0.0041,Color("#ffcc80"))

func _build_hunter_titantron() -> void:
 # Stage-left of the elevated cave, angled toward the main camera.
 hunter_tron=Node3D.new()
 hunter_tron.name="HunterTitantronRoot"
 hunter_tron.position=Vector3(14.1,0,-6.3)
 hunter_tron.rotation_degrees.y=-20.0
 studio.add_child(hunter_tron)
 # Flat framed LED display, not an assortment of hovering title bars.
 _box(hunter_tron,Vector3(4.9,5.95,0.50),Vector3(0,3.1,-0.15),DARK)
 tron_backdrop=_box(hunter_tron,Vector3(4.42,5.38,0.10),Vector3(0,3.15,0.18),Color("#150e1c"))
 for i in range(9):
  tron_glow_strips.append(_box(hunter_tron,Vector3(4.31,0.09,0.13),Vector3(0,1.05+float(i)*0.52,0.30),RED,true))
 for x in [-2.4,2.4]:
  tron_frames.append(_box(hunter_tron,Vector3(0.17,5.98,0.45),Vector3(x,3.12,0),ORANGE,true))
  for y in [0.42,1.5,2.6,3.7,4.8,5.9]:
   tron_glow_strips.append(_box(hunter_tron,Vector3(0.38,0.20,0.26),Vector3(x,y,0.28),RED,true))
 for y in [0.18,6.05]:
  tron_frames.append(_box(hunter_tron,Vector3(5.1,0.19,0.45),Vector3(0,y,0),ORANGE,true))
 tron_title=_text(hunter_tron,"THE PROFESSOR",Vector3(0,4.15,0.44),90,0.0048,WHITE)
 tron_real_name=_text(hunter_tron,"KARLI-RAE GOMEZ",Vector3(0,3.18,0.45),56,0.0045,WHITE)
 tron_tagline=_text(hunter_tron,"CLASS IS IN SESSION",Vector3(0,1.7,0.47),49,0.0037,ORANGE)
 _text(hunter_tron,"THE HUNT  •  HUNTER INTRODUCTION",Vector3(0,5.5,0.45),39,0.004,WHITE)
 for i in range(4):
  var side:=OmniLight3D.new()
  side.position=Vector3(14.1 + (-2.6 if i%2==0 else 2.6),1.9+float(i/2)*2.65,-5.7)
  side.light_color=RED
  side.light_energy=1.4
  side.omni_range=6.0
  studio.add_child(side)
  tron_side_lights.append(side)
 _set_hunter_presentation("The Professor",false)

func _set_hunter_presentation(hunter: String,make_entrance: bool=true) -> void:
 if mode!="hunt" or tron_title==null or not is_instance_valid(tron_title):
  return
 var profile:Dictionary=HUNTER_SHOW_LOOKS.get(hunter,HUNTER_SHOW_LOOKS["The Raven"])
 tron_primary=profile["primary"]
 tron_accent=profile["accent"]
 tron_title.text=hunter.to_upper()
 tron_title.modulate=WHITE
 tron_real_name.text=profile["name"]
 tron_real_name.modulate=WHITE
 tron_tagline.text=profile["tagline"]
 tron_tagline.modulate=tron_accent
 tron_backdrop.material_override=_mat(tron_primary.darkened(0.68),true)
 for frame in tron_frames:
  frame.material_override=_mat(tron_accent,true)
 for i in range(tron_glow_strips.size()):
  tron_glow_strips[i].material_override=_mat(tron_primary if i%3!=0 else tron_accent,true)
 for i in range(tron_side_lights.size()):
  tron_side_lights[i].light_color=tron_primary if i%2==0 else tron_accent
 tron_active=make_entrance
 if entrance_light!=null:
  entrance_light.light_color=tron_primary
 if entrance_banner!=null:
  entrance_banner.modulate=tron_accent

func _animate_titantron() -> void:
 if not tron_active or tron_title==null or not is_instance_valid(tron_title):
  return
 var profile:Dictionary=HUNTER_SHOW_LOOKS.get(current_hunter,HUNTER_SHOW_LOOKS["The Raven"])
 var tempo:float=float(profile["tempo"])
 var strength:float=0.5+0.5*sin(studio_fx_clock*tempo)
 var energetic:bool=walking or phase=="entrance"
 var pulse:float=1.0 if energetic else 0.27
 for i in range(tron_glow_strips.size()):
  var bar:=tron_glow_strips[i]
  if is_instance_valid(bar):
   bar.visible=not energetic or (i+int(studio_fx_clock*tempo*2.0))%4!=0
   bar.scale.y=0.8+0.55*strength*pulse
 for lamp in tron_side_lights:
  if is_instance_valid(lamp):
   lamp.light_energy=0.8+strength*pulse*2.3

func _bridge_segment(a: Vector3,b: Vector3,index: int) -> void:
 var direction:=b-a
 var distance:=direction.length()
 var midpoint: Vector3=(a+b)*0.5
 var angle: float=atan2(direction.x,direction.z)
 var slab:=_box(studio,Vector3(2.3,0.27,distance+0.1),midpoint+Vector3(0,-0.20,0),Color("#1a202c"))
 slab.rotation.y=angle
 for side in [-1.0,1.0]:
  var offset:=Vector3(cos(angle)*side*1.14,0,-sin(angle)*side*1.14)
  var rail:=_box(studio,Vector3(0.15,0.11,distance+0.1),midpoint+offset+Vector3(0,0.04,0),ORANGE if side>0 else RED,true)
  rail.rotation.y=angle
  bridge_lights.append(rail)
 var strips:int=maxi(2,int(distance/0.65))
 for n in range(strips):
  var t:float=(float(n)+0.5)/float(strips)
  var point:Vector3=a.lerp(b,t)
  var bar:=_box(studio,Vector3(1.75,0.035,0.13),point+Vector3(0,-0.04,0),RED if (n+index)%2==0 else ORANGE,true)
  bar.rotation.y=angle
  bridge_lights.append(bar)
 for t in [0.22,0.78]:
  var point:Vector3=a.lerp(b,t)
  _box(studio,Vector3(0.22,1.05,0.22),point+Vector3(0,-0.76,0),Color("#40404a"))

func _build_lair_bridge() -> void:
 # Top-down studio geography: elevated Hunter end is at rear (-Z).
 # The lair is directly behind it, NOT on the contestant/camera side.
 # A short central LED bridge runs forward from the rear cave to the dais.
 entrance_waypoints=[
  Vector3(0.0,1.0,-11.15),
  Vector3(0.0,1.0,-9.45),
  Vector3(0.0,0.92,-8.0),
  Vector3(0.0,0.75,-6.62),
  Vector3(0.0,0.75,-5.5),
  Vector3(0.0,0.75,-4.80)
 ]
 _box(studio,Vector3(5.8,1.25,4.25),Vector3(0,0.44,-11.3),Color("#28212b"))
 _box(studio,Vector3(5.9,0.13,4.35),Vector3(0,1.13,-11.3),ORANGE,true)
 _arch(studio,0.0,-12.65)
 # Three short lit sections end where the raised Hunter dais begins.
 # The final two waypoints cross the dais itself; don't build a bridge
 # across the chair or down the sloping quiz board.
 for i in range(3):
  _bridge_segment(entrance_waypoints[i],entrance_waypoints[i+1],i)


func _build_hunt_table() -> void:
 # Chase-style show geometry adapted for The Hunt: long, narrow, seven-zone
 # inclined playing surface, separate four-person contestant stations and a
 # raised Hunter dais. Distinct Wolfpack scarlet / warm-gold lighting.
 _box(studio,Vector3(6.7,1.28,3.6),Vector3(0,0.54,-4.70),Color("#272133"))
 _box(studio,Vector3(6.92,0.15,3.85),Vector3(0,1.24,-4.70),ORANGE,true)
 _box(studio,Vector3(5.2,0.32,1.3),Vector3(0,1.53,-4.05),RED,true)
 _text(studio,"HUNTER POSITION",Vector3(0,1.56,-3.35),43,0.004,WHITE)
 _seat(Vector3(0,0.75,-4.80))
 # Keep the 16-degree incline and forward shift; with positive X rotation,
 # the rear (-Z) Hunter end is higher than the front (+Z) contestant end.
 _box(studio,Vector3(4.34,0.83,7.15),Vector3(0,0.77,0.83),BLUE)
 tilt_table=Node3D.new()
 tilt_table.name="SlopedChaseTable"
 tilt_table.position=Vector3(0,1.75,0.78)
 tilt_table.rotation_degrees.x=16.0
 studio.add_child(tilt_table)
 _box(tilt_table,Vector3(4.52,0.21,7.55),Vector3.ZERO,Color("#8c9bac"))
 _box(tilt_table,Vector3(4.55,0.06,7.56),Vector3(0,0.14,0),Color("#1a2231"))
 for x in [-2.24,2.24]:
  _box(tilt_table,Vector3(0.115,0.19,7.56),Vector3(x,0.24,0),ORANGE,true)
 for i in range(7):
  var row_z:float=-3.05+float(i)*1.02
  var cell:=_box(tilt_table,Vector3(4.04,0.045,0.86),Vector3(0,0.22,row_z),RED if i%2==0 else Color("#893728"),true)
  hunt_board_cells.append(cell)
  var marker:=_text(tilt_table,str(i+1),Vector3(-1.65,0.40,row_z),42,0.004,WHITE)
  board_marks.append(marker)
 # Chase-style four contestant stations, visible behind the table's low end.
 for i in range(4):
  var x:float=(float(i)-1.5)*2.55
  _box(studio,Vector3(2.1,1.1,1.1),Vector3(x,0.75,5.35),Color("#34212e"))
  _box(studio,Vector3(2.16,0.14,1.24),Vector3(x,1.37,5.35),RED,true)
  _box(studio,Vector3(1.9,0.11,0.15),Vector3(x,0.91,5.95),ORANGE,true)
  _text(studio,"PLAYER %d" % [i+1],Vector3(x,0.88,6.04),35,0.0036,WHITE)
 # Independent, readable scoreboards and visible front fascias stay vertical.
 _box(studio,Vector3(6.6,1.2,0.22),Vector3(0,1.0,4.27),DARK)
 _box(studio,Vector3(6.72,0.11,0.25),Vector3(0,1.59,4.30),ORANGE,true)
 table_prize=_text(studio,"TEAM PRIZE   $0",Vector3(0,1.05,4.42),69,0.0062,WHITE)
 _box(studio,Vector3(6.0,1.75,0.3),Vector3(-6.25,4.35,-14.05),DARK)
 _box(studio,Vector3(6.1,0.11,0.36),Vector3(-6.25,5.25,-14.05),RED,true)
 _box(studio,Vector3(6.1,0.11,0.36),Vector3(-6.25,3.45,-14.05),ORANGE,true)
 prize_label=_text(studio,"TEAM PRIZE   $0",Vector3(-6.25,4.35,-13.82),67,0.0065,WHITE)
 _box(studio,Vector3(3.75,1.7,0.18),Vector3(-6.5,2.75,4.15),DARK)
 _box(studio,Vector3(3.84,0.12,0.22),Vector3(-6.5,3.64,4.15),RED,true)
 stage_clock=_text(studio,"02:00",Vector3(-6.5,2.75,4.35),111,0.0079,WHITE)
 # The table has one readable prize fascia; the host has a separate backdrop.
 # Do not add a second field of LEDs across the rear of the set.

func _update_btw_stations() -> void:
 if mode!="btw":
  return
 var selection_active:bool=phase in ["btw_intro","btw_duel"]
 for i in range(btw_actors.size()):
  var selected:bool=selection_active and i<btw_hunters
  var actor:Node3D=btw_actors[i]
  if is_instance_valid(actor):
   actor.scale=Vector3(0.95,0.76,0.95) if selected else Vector3(0.90,0.72,0.90)
  if i<btw_spotlights.size() and is_instance_valid(btw_spotlights[i]):
   btw_spotlights[i].light_energy=3.3 if selected else 0.12
 if btw_selection_banner!=null and is_instance_valid(btw_selection_banner):
  btw_selection_banner.text=("FACE %d HUNTERS"%btw_hunters) if selection_active else "BEAT THE HUNTERS"

func _set_studio_camera(shot: String) -> void:
 if camera==null:
  return
 studio_camera_shot=shot
 var pos:=Vector3(0,7.0,15.0)
 var target:=Vector3(0,1.8,-2.1)
 match shot:
  "hunt_table":
   pos=Vector3(3.5,5.5,11.6)
   target=Vector3(0,1.6,-0.35)
  "hunt_host":
   pos=Vector3(-3.8,3.6,8.5)
   target=Vector3(-5.5,1.9,-3.4)
  "btw_wide":
   pos=Vector3(0,6.1,15.2)
   target=Vector3(0,2.0,-2.5)
  "btw_hunters":
   pos=Vector3(4.2,4.4,9.1)
   target=Vector3(0,2.3,-3.5)
  "btw_duel":
   pos=Vector3(1.7,5.4,12.1)
   target=Vector3(0,1.95,-1.6)
 camera.position=pos
 camera.look_at(target)

func _seat(position: Vector3) -> void:
 _box(studio,Vector3(0.95,0.23,0.92),position+Vector3(0,0.68,0),DARK)
 _box(studio,Vector3(0.95,1.1,0.17),position+Vector3(0,1.14,-0.4),BLUE)
 _box(studio,Vector3(0.13,0.65,0.13),position+Vector3(0,0.27,0),Color("#889099"))

func _build_btw_stage() -> void:
 # Original Wolfpack Coliseum: raised, seated Hunter gallery facing the solo
 # contestant. Loosely inspired by multi-opponent quiz staging, not a set copy.
 var gallery:=Node3D.new()
 gallery.name="SeatedHunterGallery"
 studio.add_child(gallery)
 var stage_black:=Color("#201923")
 var metal:=Color("#4e4254")
 var amber:=Color("#ffb94e")
 # Continuous raised deck and elegant multi-faceted rear balustrade.
 _box(gallery,Vector3(23.5,1.15,5.6),Vector3(0,0.40,-3.85),stage_black)
 _box(gallery,Vector3(23.7,0.15,0.22),Vector3(0,1.03,-1.00),amber,true)
 for side in [-1.0,1.0]:
  _box(gallery,Vector3(0.20,1.3,5.7),Vector3(side*11.80,1.0,-3.85),metal)
  _box(gallery,Vector3(0.15,0.15,5.7),Vector3(side*11.76,1.72,-3.85),RED,true)
 for i in range(7):
  var x:float=(float(i)-3.0)*2.77
  # Shallow sweeping arc—not a C-shaped gantry.
  var z:float=-3.75+absf(float(i)-3.0)*0.23
  var station:=Node3D.new()
  station.name="HunterStation_%d"%i
  gallery.add_child(station)
  station.position=Vector3(x,0,z)
  # Upholstered chair sits behind the desk. Arms, back and base visible.
  _box(station,Vector3(1.15,0.18,0.93),Vector3(0,1.65,-0.52),Color("#352a3f"))
  _box(station,Vector3(1.18,1.22,0.18),Vector3(0,2.12,-1.00),Color("#392536"))
  for side in [-1.0,1.0]:
   _box(station,Vector3(0.13,0.32,0.80),Vector3(side*0.61,1.85,-0.5),metal)
  _box(station,Vector3(0.20,0.80,0.22),Vector3(0,1.19,-0.52),metal)
  # Individual desk fascias, angled trim and illuminated answering pads.
  _box(station,Vector3(2.50,1.33,1.23),Vector3(0,1.54,0.43),stage_black)
  _box(station,Vector3(2.60,0.13,1.35),Vector3(0,2.27,0.40),metal)
  _box(station,Vector3(2.48,0.10,0.13),Vector3(0,2.22,1.09),amber,true)
  _box(station,Vector3(2.34,0.68,0.12),Vector3(0,1.46,1.10),Color("#3b263d"))
  _box(station,Vector3(0.62,0.06,0.38),Vector3(0,2.36,0.33),RED,true)
  var podium_hunter:String=btw_lineup[i] if btw_lineup.size()==HUNTERS.size() else HUNTERS[i]
  _text(station,podium_hunter.to_upper(),Vector3(0,1.43,1.19),27,0.0038,WHITE)
  # Seated body proportions: hide the legs behind a lower-desk fascia,
  # keeping fully sculpted heads, glasses, faces and upper body visible.
  var hunter:Node3D=_featured_hunter(podium_hunter)
  hunter.position=Vector3(x,1.18,z-0.52)
  hunter.scale=Vector3(0.95,0.76,0.95)
  hunter.name="BTW_Hunter_%d"%i
  for part in hunter.get_children():
   if part.name=="Leg" or part.name=="Shoe":
    part.visible=false
  btw_actors.append(hunter)
  var spot:=OmniLight3D.new()
  spot.position=Vector3(x,4.5,z+0.10)
  spot.light_color=RED if i%2==0 else amber
  spot.light_energy=0.12
  spot.omni_range=4.2
  studio.add_child(spot)
  btw_spotlights.append(spot)
 # Contestant remains standing at the opposing platform.
 _box(studio,Vector3(5.3,0.95,2.15),Vector3(0,0.58,4.15),BLUE)
 _box(studio,Vector3(5.45,0.14,2.23),Vector3(0,1.12,4.15),ORANGE,true)
 btw_player_actor=_featured_contestant(0)
 btw_player_actor.position=Vector3(0,1.24,4.4)
 btw_player_actor.visible=true
 table_prize=_text(studio,"PRIZE $0",Vector3(0,0.75,5.31),59,0.006,WHITE)
 _box(studio,Vector3(12.2,2.1,0.3),Vector3(0,4.8,-8.05),DARK)
 _box(studio,Vector3(12.3,0.1,0.36),Vector3(0,5.88,-8.05),RED,true)
 btw_selection_banner=_text(studio,"BEAT THE HUNTERS",Vector3(0,5.22,-7.79),62,0.006,WHITE)
 prize_label=_text(studio,"PRIZE $0",Vector3(0,4.30,-7.77),56,0.0057,WHITE)
 _box(studio,Vector3(5.0,1.25,0.24),Vector3(-6.0,2.15,4.9),DARK)
 _box(studio,Vector3(5.0,1.25,0.24),Vector3(6.0,2.15,4.9),DARK)
 btw_clock_display=_text(studio,"PLAYER 01:00",Vector3(-6.0,2.17,5.08),67,0.0065,WHITE)
 btw_hunter_clock_display=_text(studio,"HUNTERS 01:15",Vector3(6.0,2.17,5.08),67,0.0065,WHITE)
 stage_clock=btw_clock_display
 _update_btw_stations()

func _setup_ui() -> void:
 ui=CanvasLayer.new()
 add_child(ui)
 panel=PanelContainer.new()
 panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
 panel.position=Vector2(22,22)
 panel.custom_minimum_size=Vector2(540,0)
 var panel_style:=StyleBoxFlat.new()
 panel_style.bg_color=Color("#101019ee")
 panel_style.border_color=Color("#ca293c")
 panel_style.border_width_left=3
 panel_style.border_width_top=3
 panel_style.border_width_right=3
 panel_style.border_width_bottom=3
 panel_style.corner_radius_top_left=11
 panel_style.corner_radius_top_right=11
 panel_style.corner_radius_bottom_left=11
 panel_style.corner_radius_bottom_right=11
 panel_style.content_margin_left=20
 panel_style.content_margin_right=20
 panel_style.content_margin_top=17
 panel_style.content_margin_bottom=17
 panel.add_theme_stylebox_override("panel",panel_style)
 ui.add_child(panel)
 content=VBoxContainer.new()
 content.add_theme_constant_override("separation",9)
 panel.add_child(content)
 _setup_broadcast_overlays()

func _clear_ui() -> void:
 # Only clear presentation widgets. Never stop a live clock during question redraw.
 if question_panel != null:
  question_panel.visible=false
  question_mode=false
 if dialogue_panel != null:
  dialogue_panel.visible=false
  dialogue_active=false
  dialogue_queue.clear()
 panel.visible=true
 for child in content.get_children():
  content.remove_child(child)
  child.queue_free()

func _frame_style(bg: Color, edge: Color, thickness: int=2) -> StyleBoxFlat:
 var style:=StyleBoxFlat.new()
 style.bg_color=bg
 style.border_color=edge
 style.set_border_width_all(thickness)
 style.set_corner_radius_all(7)
 style.set_content_margin_all(13)
 return style

func _setup_broadcast_overlays() -> void:
 # Separate overlays keep the playable stage visible while questions and
 # one-sentence conversation captions occupy the bottom of the screen.
 question_panel=PanelContainer.new()
 question_panel.name="HuntQuestionLowerThird"
 question_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
 question_panel.offset_left=90
 question_panel.offset_right=-90
 question_panel.offset_top=-315
 question_panel.offset_bottom=-14
 question_panel.add_theme_stylebox_override("panel",_frame_style(Color("#090b10ed"),RED,3))
 ui.add_child(question_panel)
 question_column=VBoxContainer.new()
 question_column.add_theme_constant_override("separation",8)
 question_panel.add_child(question_column)
 broadcast_clock=Label.new()
 broadcast_clock.name="LiveQuestionClockAndPrize"
 broadcast_clock.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 broadcast_clock.add_theme_font_size_override("font_size",19)
 broadcast_clock.add_theme_color_override("font_color",Color("#ffd697"))
 question_column.add_child(broadcast_clock)
 question_title=Label.new()
 question_title.name="BroadcastQuestion"
 question_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 question_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 question_title.add_theme_font_size_override("font_size",25)
 question_title.add_theme_color_override("font_color",WHITE)
 question_title.custom_minimum_size=Vector2(0,80)
 question_column.add_child(question_title)
 answer_grid=GridContainer.new()
 answer_grid.columns=2
 answer_grid.add_theme_constant_override("h_separation",9)
 answer_grid.add_theme_constant_override("v_separation",8)
 question_column.add_child(answer_grid)
 question_panel.visible=false
 dialogue_panel=PanelContainer.new()
 dialogue_panel.name="SentenceDialogueBubble"
 dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
 dialogue_panel.offset_left=115
 dialogue_panel.offset_right=-115
 dialogue_panel.offset_top=-153
 dialogue_panel.offset_bottom=-14
 dialogue_panel.add_theme_stylebox_override("panel",_frame_style(Color("#090b11ef"),RED,3))
 ui.add_child(dialogue_panel)
 var layout:=VBoxContainer.new()
 layout.add_theme_constant_override("separation",5)
 dialogue_panel.add_child(layout)
 dialogue_speaker=Label.new()
 dialogue_speaker.name="SpeakerName"
 dialogue_speaker.add_theme_color_override("font_color",ORANGE)
 dialogue_speaker.add_theme_font_size_override("font_size",19)
 layout.add_child(dialogue_speaker)
 dialogue_line=Label.new()
 dialogue_line.name="SentenceText"
 dialogue_line.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 dialogue_line.add_theme_color_override("font_color",WHITE)
 dialogue_line.add_theme_font_size_override("font_size",22)
 layout.add_child(dialogue_line)
 dialogue_advance=Button.new()
 dialogue_advance.text="NEXT  ▶"
 dialogue_advance.custom_minimum_size=Vector2(120,30)
 dialogue_advance.pressed.connect(_next_dialogue_sentence)
 layout.add_child(dialogue_advance)
 dialogue_panel.visible=false

func _show_dialogue(speaker: String, sentences: Array[String]) -> void:
 if dialogue_panel==null:
  return
 question_panel.visible=false
 dialogue_queue=sentences.duplicate()
 dialogue_speaker.text=speaker.to_upper()
 dialogue_active=true
 dialogue_panel.visible=true
 _next_dialogue_sentence()

func _next_dialogue_sentence() -> void:
 if dialogue_queue.is_empty():
  dialogue_active=false
  dialogue_panel.visible=false
  return
 dialogue_line.text=dialogue_queue.pop_front()

func _unhandled_input(event: InputEvent) -> void:
 if dialogue_active and event.is_action_pressed("ui_accept"):
  _next_dialogue_sentence()
  get_viewport().set_input_as_handled()

func _show_broadcast_question(question: Array, callback: Callable) -> void:
 for key in ["CashBuilderPass","FinalTeamPass","ClockBattlePass"]:
  var previous:Node=question_column.get_node_or_null(key)
  if previous!=null:
   question_column.remove_child(previous)
   previous.queue_free()
 dialogue_active=false
 dialogue_panel.visible=false
 panel.visible=false
 question_mode=true
 question_panel.visible=true
 question_title.text=str(question[0])
 _update_broadcast_clock()
 for old in answer_grid.get_children():
  answer_grid.remove_child(old)
  old.queue_free()
 question_buttons.clear()
 for i in range(4):
  var choice:=i
  var button:=Button.new()
  button.name="AnswerOption%d"%i
  button.text=["A   ","B   ","C   ","D   "][i]+str(question[1][i])
  button.custom_minimum_size=Vector2(440,70)
  button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  button.add_theme_font_size_override("font_size",20)
  button.add_theme_color_override("font_color",WHITE)
  button.add_theme_stylebox_override("normal",_frame_style(Color("#171219f0"),RED,2))
  button.add_theme_stylebox_override("hover",_frame_style(Color("#69202ff7"),Color("#ff6075"),3))
  button.add_theme_stylebox_override("pressed",_frame_style(Color("#c32d42"),WHITE,2))
  button.pressed.connect(func() -> void: callback.call(choice))
  answer_grid.add_child(button)
  question_buttons.append(button)

func _add_question_pass(button_name: String, action: Callable) -> void:
 var pass_button:=Button.new()
 pass_button.name=button_name
 pass_button.text="PASS"
 pass_button.custom_minimum_size=Vector2(250,42)
 pass_button.pressed.connect(action)
 question_column.add_child(pass_button)

func _reveal_answer(choice: int, correct: bool) -> void:
 if answer_cues != null:
  answer_cues.play_answer(correct)
 if choice<0 or choice>=question_buttons.size():
  return
 var selected:=question_buttons[choice]
 selected.add_theme_stylebox_override("normal",_frame_style(Color("#bf641b") if correct else Color("#09090b"),WHITE,3))
 selected.add_theme_stylebox_override("hover",_frame_style(Color("#bf641b") if correct else Color("#09090b"),WHITE,3))

func _label(words: String, large := false) -> Label:
 var label:=Label.new()
 label.text=words
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 label.add_theme_color_override("font_color",WHITE)
 label.add_theme_font_size_override("font_size",27 if large else 17)
 content.add_child(label)
 return label

func _button(caption: String, action: Callable) -> Button:
 var button:=Button.new()
 button.text=caption
 button.custom_minimum_size=Vector2(470,52)
 button.add_theme_font_size_override("font_size",18)
 button.add_theme_color_override("font_color",Color("#ffffff"))
 var normal:=StyleBoxFlat.new()
 normal.bg_color=Color("#24121c")
 normal.border_color=RED
 normal.set_border_width_all(2)
 normal.set_corner_radius_all(6)
 normal.set_content_margin_all(10)
 var hover:=normal.duplicate() as StyleBoxFlat
 hover.bg_color=Color("#942438")
 var pressed:=normal.duplicate() as StyleBoxFlat
 pressed.bg_color=Color("#e23b51")
 button.add_theme_stylebox_override("normal",normal)
 button.add_theme_stylebox_override("hover",hover)
 button.add_theme_stylebox_override("pressed",pressed)
 content.add_child(button)
 button.pressed.connect(action)
 return button

func _heading(title: String) -> void:
 var title_label:=_label(title,true)
 title_label.add_theme_color_override("font_color",Color("#ff566b"))
 title_label.add_theme_font_size_override("font_size",30)
 var intro:=_label(message)
 intro.add_theme_color_override("font_color",Color("#edc2cb"))

func _scoreboard() -> void:
 cash_label=_label("CONTESTANT  $%s      |      TEAM PRIZE  $%s" % [_money(individual_money),_money(team_money)])
 cash_label.add_theme_color_override("font_color",Color("#ffe7b0"))
 cash_label.add_theme_font_size_override("font_size",22)
 timer_label=_label(("TIME  %s     •     ANSWERED  %d" % [_clock_string(ceili(time_remaining)),answer_number]) if mode=="hunt" else "CASH BUILDER  %d/5" % answer_number)
 timer_label.add_theme_font_size_override("font_size",22)
 timer_label.add_theme_color_override("font_color",Color("#ffffff"))
 _update_3d_screens()

func _money(amount: int) -> String:
 var digits:=str(maxi(0,amount))
 var out:=""
 while digits.length()>3:
  out=","+digits.substr(digits.length()-3,3)+out
  digits=digits.substr(0,digits.length()-3)
 return digits+out

func _clock_string(seconds: int) -> String:
 return "%02d:%02d" % [maxi(0,seconds)/60,maxi(0,seconds)%60]

func _update_head_to_head_board() -> void:
 for i in range(hunt_board_cells.size()):
  var cell:MeshInstance3D=hunt_board_cells[i]
  if is_instance_valid(cell):
   var index:int=i+1
   var active_color:Color=ORANGE if player_steps==index else RED if hunter_steps==index else Color("#421e2b")
   cell.material_override=_mat(active_color,true)
 for i in range(board_marks.size()):
  var row:=board_marks[i]
  if is_instance_valid(row):
   var cell:=i+1
   row.text=("◆ HUNTER  " if hunter_steps==cell else "")+("● CONTESTANT" if player_steps==cell else str(cell))
   row.modulate=RED if hunter_steps==cell else Color("#f8d188") if player_steps==cell else WHITE
 if warning_light != null:
  warning_light.light_energy=5.5 if phase=="head_to_head" and hunter_steps>=player_steps-1 else 0.0

func _update_broadcast_clock() -> void:
 if broadcast_clock==null or not is_instance_valid(broadcast_clock):
  return
 if mode=="btw" and phase=="builder":
  broadcast_clock.text="CASH BUILDER  %d/5     |     $%s" % [answer_number,_money(individual_money)]
 elif mode=="btw":
  broadcast_clock.text="%s TURN  |  PLAYER %s  |  HUNTERS %s" % [btw_turn.to_upper(),_clock_string(ceili(time_remaining)),_clock_string(ceili(btw_clock))]
 else:
  broadcast_clock.text="TIME  %s     |     $%s     |     ANSWERED  %d" % [_clock_string(ceili(time_remaining)),_money(individual_money),answer_number]

func _update_3d_screens() -> void:
 _update_broadcast_clock()
 if prize_label != null and is_instance_valid(prize_label):
  prize_label.text=("TEAM PRIZE   $" if mode=="hunt" else "PRIZE   $")+_money(team_money)
 if table_prize != null and is_instance_valid(table_prize):
  table_prize.text=("TEAM PRIZE   $" if mode=="hunt" else "PRIZE   $")+_money(team_money)
 if stage_clock != null and is_instance_valid(stage_clock):
  stage_clock.text=("PLAYER "+_clock_string(ceili(time_remaining))) if mode=="btw" else _clock_string(ceili(time_remaining))
 if btw_hunter_clock_display != null and is_instance_valid(btw_hunter_clock_display) and mode=="btw":
  btw_hunter_clock_display.text="HUNTERS "+_clock_string(ceili(btw_clock))

func _main_menu() -> void:
 _stop_entrance_video()
 raven_defeated_celebration=false
 if victory_confetti!=null and is_instance_valid(victory_confetti):
  victory_confetti.queue_free()
  victory_confetti=null
 if music_director!=null:
  music_director.stop_entrance()
 if countdown != null:
  countdown.stop()
 phase="menu"
 _clear_ui()
 message="Let the Hunt Begin!"
 _heading("WOLFPACK STUDIOS — THE HUNT")
 _label("Separate original studio sets · Native Godot 4")
 _button("PLAY THE HUNT",func() -> void: _start_show("hunt"))
 _button("BEAT THE HUNTERS",func() -> void: _start_show("btw"))
 _button("IMPORT HUNTER ENTRANCE MUSIC",_show_importer)
 _button("IMPORT HUNTER ENTRANCE VIDEO (.OGV)",_import_hunter_entrance_video)
 _button("EDIT CONTESTANTS",_edit_contestants)
 _button("QUIT",func() -> void: get_tree().quit())

func _video_file_name(hunter: String) -> String:
 return hunter.to_lower().replace(" ","_").replace("'","")+".ogv"

func _setup_entrance_video() -> void:
 # Godot 4 has native Ogg Theora (.ogv) playback. Custom media lives
 # in user:// so desktop builds can import it without rebuilding the game.
 entrance_video_overlay=Control.new()
 entrance_video_overlay.name="HunterEntranceVideoOverlay"
 entrance_video_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 entrance_video_overlay.visible=false
 entrance_video_overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui.add_child(entrance_video_overlay)
 var backdrop:=ColorRect.new()
 backdrop.color=Color("#06060bee")
 backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE
 entrance_video_overlay.add_child(backdrop)
 entrance_video_player=VideoStreamPlayer.new()
 entrance_video_player.name="HunterEntranceVideoPlayer"
 entrance_video_player.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 entrance_video_player.offset_left=64
 entrance_video_player.offset_top=24
 entrance_video_player.offset_right=-64
 entrance_video_player.offset_bottom=-82
 entrance_video_player.expand=true
 entrance_video_player.mouse_filter=Control.MOUSE_FILTER_IGNORE
 entrance_video_overlay.add_child(entrance_video_player)
 entrance_video_player.finished.connect(_stop_entrance_video)
 var skip:=Button.new()
 skip.text="SKIP ENTRANCE VIDEO"
 skip.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
 skip.position=Vector2(-265,-65)
 skip.custom_minimum_size=Vector2(245,46)
 skip.pressed.connect(_stop_entrance_video)
 entrance_video_overlay.add_child(skip)

func _stop_entrance_video() -> void:
 if entrance_video_player!=null:
  entrance_video_player.stop()
 if entrance_video_overlay!=null:
  entrance_video_overlay.visible=false

func _play_hunter_entrance_video(hunter: String) -> bool:
 _stop_entrance_video()
 var user_path:="user://hunter_videos/"+_video_file_name(hunter)
 if not FileAccess.file_exists(user_path):
  return false
 var stream:=VideoStreamTheora.new()
 stream.file=ProjectSettings.globalize_path(user_path)
 entrance_video_player.stream=stream
 entrance_video_overlay.visible=true
 entrance_video_player.play()
 return true

func _import_hunter_entrance_video() -> void:
 var choice:=ConfirmationDialog.new()
 choice.title="Assign Hunter Entrance Video"
 choice.ok_button_text="SELECT .OGV VIDEO"
 choice.dialog_text="Choose a Hunter. Import an original or licensed Ogg Theora (.ogv) video."
 var picker:=OptionButton.new()
 for hunter in HUNTERS:
  picker.add_item(hunter)
 choice.add_child(picker)
 picker.position=Vector2(18,72)
 picker.custom_minimum_size=Vector2(340,42)
 choice.min_size=Vector2i(460,180)
 ui.add_child(choice)
 choice.confirmed.connect(func() -> void:
  intro_video_hunter=HUNTERS[picker.selected]
  _choose_video_file()
 )
 choice.popup_centered()
 choice.close_requested.connect(func() -> void: choice.queue_free())

func _choose_video_file() -> void:
 if video_import_dialog!=null and is_instance_valid(video_import_dialog):
  video_import_dialog.queue_free()
 video_import_dialog=FileDialog.new()
 video_import_dialog.title="Import .ogv Entrance Video for "+intro_video_hunter
 video_import_dialog.access=FileDialog.ACCESS_FILESYSTEM
 video_import_dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE
 video_import_dialog.filters=PackedStringArray(["*.ogv ; Ogg Theora entrance video"])
 ui.add_child(video_import_dialog)
 video_import_dialog.file_selected.connect(_store_entrance_video)
 video_import_dialog.popup_centered_ratio(0.8)

func _store_entrance_video(path: String) -> void:
 if path.get_extension().to_lower()!="ogv":
  push_warning("Only Ogg Theora .ogv videos are supported by this Godot build.")
  return
 var source:=FileAccess.open(path,FileAccess.READ)
 if source==null:
  push_warning("Could not open Hunter entrance video.")
  return
 var size:int=source.get_length()
 if size<=0 or size>150*1024*1024:
  source.close()
  push_warning("Entrance videos must be nonempty and no larger than 150 MB.")
  return
 var bytes:PackedByteArray=source.get_buffer(size)
 source.close()
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://hunter_videos"))
 var target:=FileAccess.open("user://hunter_videos/"+_video_file_name(intro_video_hunter),FileAccess.WRITE)
 if target==null:
  push_warning("Could not save Hunter entrance video.")
  return
 target.store_buffer(bytes)
 target.close()
 message="Entrance video imported for "+intro_video_hunter

func _show_importer() -> void:
 music_importer.visible=true
 panel.visible=false
 # Exit at the bottom of the importer is a separate overlay button.
 var back:=Button.new()
 back.name="ReturnToHunt"
 back.text="RETURN TO THE HUNT"
 back.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
 back.position=Vector2(22,820)
 back.custom_minimum_size=Vector2(360,50)
 ui.add_child(back)
 back.pressed.connect(func() -> void:
  music_importer.visible=false
  panel.visible=true
  back.queue_free()
 )

func _on_music_volume_changed(value: float) -> void:
 music_director.set_entrance_volume(value)

func _on_theme_changed(_mode: String,_hunter: String,_path: String) -> void:
 message="Hunter entrance theme saved locally."

func _edit_contestants() -> void:
 phase="creator"
 _clear_ui()
 _heading("CREATE CONTESTANTS")
 _label("Name, clothing, skin, hairstyle, hair color, glasses and braces")
 var choices={
  "outfit":["Purple","Red","Blue","Green","Gold","Black"],
  "skin":["Light","Medium","Tan","Dark"],
  "hairStyle":["Short","Long","Bald","Curly"],
  "hair":["Brown","Black","Blonde","Red","Gray"],
  "glasses":["No","Yes"],
  "braces":["No","Yes"],
  "gender":["Female","Male","Nonbinary"]
 }
 var fields=["outfit","skin","hairStyle","hair","glasses","braces","gender"]
 var field_labels=["CLOTHING","SKIN TONE","HAIRSTYLE","HAIR COLOR","GLASSES","BRACES","GENDER"]
 _label("CONTESTANT %d OF 4" % [contestant_index+1],true)
 var name_field:=LineEdit.new()
 name_field.text=contestant_names[contestant_index]
 name_field.placeholder_text="Contestant name"
 content.add_child(name_field)
 name_field.text_changed.connect(func(value: String) -> void:
  contestant_names[contestant_index]=value
  contestant_styles[contestant_index]["name"]=value
 )
 for i in range(fields.size()):
  var field:String=fields[i]
  _label(field_labels[i])
  var picker:=OptionButton.new()
  var items:Array=choices[field]
  for v in items:
   picker.add_item(str(v))
  var selected:int=items.find(str(contestant_styles[contestant_index].get(field,items[0])))
  picker.select(maxi(0,selected))
  content.add_child(picker)
  picker.item_selected.connect(func(idx: int) -> void:
   contestant_styles[contestant_index][field]=items[idx]
  )
 _label("HEIGHT: %d inches" % [int(contestant_styles[contestant_index].get("height_inches",66))])
 var height:=HSlider.new()
 height.min_value=54
 height.max_value=90
 height.step=1
 height.value=float(contestant_styles[contestant_index].get("height_inches",66))
 content.add_child(height)
 height.value_changed.connect(func(v: float) -> void:
  contestant_styles[contestant_index]["height_inches"]=int(v)
 )
 _button("PREVIOUS CONTESTANT",func() -> void:
  contestant_index=maxi(0,contestant_index-1)
  _edit_contestants()
 )
 _button("SAVE & NEXT / FINISH",func() -> void:
  if contestant_index<3:
   contestant_index+=1
   _edit_contestants()
  else:
   _save_contestants()
 )
 _button("BACK TO MENU",_main_menu)

func _save_contestants() -> void:
 var config:=ConfigFile.new()
 for i in range(4):
  config.set_value("contestants",str(i),contestant_names[i])
  config.set_value("looks",str(i),contestant_styles[i])
 config.save("user://contestants.cfg")
 contestant_index=0
 _main_menu()

func _load_contestants() -> void:
 var config:=ConfigFile.new()
 if config.load("user://contestants.cfg")!=OK:
  return
 for i in range(4):
  contestant_names[i]=str(config.get_value("contestants",str(i),contestant_names[i]))
  var saved=config.get_value("looks",str(i),{})
  if saved is Dictionary:
   contestant_styles[i].merge(saved,true)

func _start_show(chosen_mode: String) -> void:
 _stop_entrance_video()
 raven_defeated_celebration=false
 if victory_confetti!=null and is_instance_valid(victory_confetti):
  victory_confetti.queue_free()
  victory_confetti=null
 mode=chosen_mode
 contestant_index=0
 answer_number=0
 question_index=0
 surviving=0
 team_money=0
 individual_money=0
 right_answers=0
 perfect_rounds=0
 round_results.clear()
 double_or_nothing=false
 available_round_hunters.clear()
 btw_lineup.clear()
 for hunter_name in HUNTERS:
  btw_lineup.append(hunter_name)
 for i in range(btw_lineup.size()-1,0,-1):
  var j:int=rng.randi_range(0,i)
  var temp:String=btw_lineup[i]
  btw_lineup[i]=btw_lineup[j]
  btw_lineup[j]=temp
 used_intro_banter.clear()
 last_intro_joke=""
 message=SLOGANS.opening if mode=="hunt" else SLOGANS.btw
 _rebuild_studio()
 _set_studio_camera("hunt_table" if mode=="hunt" else "btw_wide")
 _builder_intro()

func _builder_intro() -> void:
 countdown.stop()
 phase="builder_intro"
 individual_money=0
 right_answers=0
 answer_number=0
 time_remaining=60.0 if mode=="hunt" else 0.0
 message=("CONTESTANT %d: 60 seconds. $10,000 per correct answer. Pass whenever you need to." % [contestant_index+1]) if mode=="hunt" else "Beat the Hunters: five Cash Builder questions. One wrong answer ends the round."
 _clear_ui()
 _heading("CASH BUILDER — "+(SLOGANS.builder if mode=="hunt" else SLOGANS.btw))
 _scoreboard()
 _button("START CASH BUILDER",func() -> void:
  phase="builder"
  btw_cash_failed=false
  _question_screen()
  if mode=="hunt":
   countdown.start()
 )
 _button("MAIN MENU",_main_menu)
 _show_dialogue("Arianna Dawson",["Welcome to The Hunt!" if mode=="hunt" else "Welcome to Beat the Hunters!","Let's build that prize fund.","Press START CASH BUILDER when you're ready."])

func _question() -> Array:
 var q: Array=QUESTIONS[question_index%QUESTIONS.size()]
 question_index+=1
 return q

var active_question: Array=[]
func _question_screen() -> void:
 _clear_ui()
 _update_3d_screens()
 _scoreboard()
 active_question=_question()
 _show_broadcast_question(active_question,func(choice: int) -> void: _respond(choice))
 if mode=="hunt":
  _add_question_pass("CashBuilderPass",func() -> void: _respond(-1))
func _respond(choice: int) -> void:
 if phase!="builder":
  return
 var correct:bool=choice>=0 and choice==int(active_question[2])
 if choice>=0:
  _reveal_answer(choice,correct)
 answer_number+=1
 if correct:
  studio_burst=1.0
  right_answers+=1
  individual_money+=10000 if mode=="hunt" else 1000
 if mode=="btw" and not correct:
  btw_cash_failed=true
 message="CORRECT!" if correct else "PASS" if choice<0 else "INCORRECT"
 if mode=="btw" and (btw_cash_failed or answer_number>=5):
  _end_builder()
 elif mode=="hunt" and time_remaining<=0.0:
  _end_builder()
 else:
  _question_screen()
func _tick() -> void:
 if phase=="builder" and mode=="hunt":
  time_remaining=maxf(0.0,time_remaining-1.0)
  _update_3d_screens()
  if time_remaining<=0.0:
   _end_builder()
 elif phase=="final_team":
  time_remaining=maxf(0.0,time_remaining-1.0)
  _update_3d_screens()
  if time_remaining<=0.0:
   _end_team_final()
 elif phase=="final_raven":
  time_remaining=maxf(0.0,time_remaining-1.0)
  _update_3d_screens()
  if time_remaining<=0.0:
   _show_result(true)
   return
  raven_ai_seconds+=1
  if raven_ai_seconds>=2:
   raven_ai_seconds=0
   _raven_ai_answer()
 elif phase=="btw_duel":
  if btw_turn=="player":
   time_remaining=maxf(0.0,time_remaining-1.0)
  else:
   btw_clock=maxf(0.0,btw_clock-1.0)
  _update_3d_screens()
  if btw_clock<=0.0:
   _show_result(true)
   return
  if time_remaining<=0.0:
   _show_result(false)
   return
  if btw_turn=="hunter":
   btw_ai_seconds+=1
   if btw_ai_seconds>=2:
    btw_ai_seconds=0
    _btw_hunter_answer()
func _end_builder() -> void:
 countdown.stop()
 if mode=="btw":
  team_money=individual_money
  _btw_selection()
 else:
  _begin_hunter_intro()
func _draw_round_hunter() -> String:
 # Random no-repeat draws per show. The Raven is the final boss, not a regular opponent.
 if available_round_hunters.is_empty():
  for i in range(HUNTERS.size()-1):
   available_round_hunters.append(HUNTERS[i])
  for i in range(available_round_hunters.size()-1,0,-1):
   var j:int=rng.randi_range(0,i)
   var temp:String=available_round_hunters[i]
   available_round_hunters[i]=available_round_hunters[j]
   available_round_hunters[j]=temp
 return available_round_hunters.pop_back()

func _arianna_introduction(hunter: String) -> String:
 var lines:Array=ARIANNA_RAVEN_BANTER if hunter=="The Raven" else ARIANNA_HUNTER_BANTER.get(hunter,["Let's meet our next Hunter."])
 var used:Array=used_intro_banter.get(hunter,[])
 if used.size()>=lines.size():
  used.clear()
 var possibilities:Array=[]
 for i in range(lines.size()):
  if not used.has(i):
   possibilities.append(i)
 var choice:int=possibilities[rng.randi_range(0,possibilities.size()-1)]
 used.append(choice)
 used_intro_banter[hunter]=used
 return str(lines[choice])

func _begin_hunter_intro() -> void:
 phase="entrance"
 current_hunter=_draw_round_hunter()
 last_intro_joke=_arianna_introduction(current_hunter)
 message=SLOGANS.entrance+"  "+current_hunter+" approaches!"
 _clear_ui()
 _heading("HUNTER ENTRANCE")
 _scoreboard()
 _walk_out(current_hunter)
 _button("CONTINUE TO HUNTER OFFERS",_show_offers)
 _show_dialogue("Arianna Dawson",["For our next contestant, let's meet the opposition.",last_intro_joke,"Please welcome "+current_hunter+"!"])

func _walk_out(hunter: String) -> void:
 # Instantiate the chosen Hunter and keep the screen and entrance in sync.
 if hunter_avatar != null and is_instance_valid(hunter_avatar):
  hunter_avatar.queue_free()
 hunter_avatar=_featured_hunter(hunter)
 hunter_avatar.visible=true
 hunter_avatar.position=entrance_waypoints[0] if mode=="hunt" and entrance_waypoints.size()>0 else Vector3(7.7,0,-6.8)
 hunter_target=Vector3(0,0.75,-4.80)
 walking=true
 walk_elapsed=0.0
 _set_hunter_presentation(hunter)
 entrance_banner.text=hunter.to_upper() if entrance_banner != null else "HUNTER"
 if entrance_light != null:
  entrance_light.light_energy=8.0
 camera.position=Vector3(5.8,4.8,-5.7) if mode=="hunt" else Vector3(9.0,3.4,1.2)
 camera.look_at(hunter_avatar.position+Vector3(0,1.9,0))
 music_director.play_entrance(hunter,mode)
 _play_hunter_entrance_video(hunter)
 # The titantron handles the on-stage Hunter name: no floating label.

func _process(delta: float) -> void:
 _animate_stage_lights(delta)
 _animate_titantron()
 if walking and hunter_avatar != null and is_instance_valid(hunter_avatar):
  walk_elapsed+=delta
  var total_duration:float=7.5 if mode=="hunt" else 4.1
  var alpha:=clampf(walk_elapsed/total_duration,0.0,1.0)
  var ease:=alpha*alpha*(3.0-2.0*alpha)
  if mode=="hunt" and entrance_waypoints.size()>1:
   var progress:float=ease*float(entrance_waypoints.size()-1)
   var index:int=mini(int(floor(progress)),entrance_waypoints.size()-2)
   var fraction:float=progress-float(index)
   hunter_avatar.position=entrance_waypoints[index].lerp(entrance_waypoints[index+1],fraction)
   var heading:Vector3=entrance_waypoints[index+1]-entrance_waypoints[index]
   hunter_avatar.rotation.y=atan2(heading.x,heading.z)+PI
   var over_bridge:=Vector3(5.8,4.8,-5.7).lerp(Vector3(4.7,3.8,3.0),ease)
   camera.position=over_bridge
  else:
   hunter_avatar.position=Vector3(7.7,0,-6.8).lerp(hunter_target,ease)
   hunter_avatar.rotation.y=sin(walk_elapsed*9.0)*0.065*(1.0-alpha)
   camera.position=Vector3(9.0,3.4,1.2).lerp(Vector3(5.8,3.6,5.8),ease)
  camera.look_at(hunter_avatar.position+Vector3(0,1.9,0))
  if entrance_light != null:
   entrance_light.light_energy=5.0+sin(walk_elapsed*7.0)*2.0
  if alpha>=1.0:
   walking=false
   hunter_avatar.position=hunter_target
   _hunter_sits_and_speaks()

func _hunter_sits_and_speaks() -> void:
 # Camera holds the dialogue shot as the Hunter settles into the chair.
 var seat_motion:=create_tween()
 seat_motion.tween_property(hunter_avatar,"position:y",0.33 if mode=="hunt" else -0.42,0.48).set_trans(Tween.TRANS_SINE)
 seat_motion.parallel().tween_property(hunter_avatar,"scale:y",0.82,0.48)
 var shot:=create_tween()
 shot.tween_property(camera,"position",Vector3(4.6,3.05,2.3),0.75)
 message=("%s: %s" % [current_hunter,LINES.get(current_hunter,"Ready to play?")])
 if current_hunter=="The Professor":
  message+="  (Karli-Rae adjusts her reading glasses.)"
  # A small arm/hand gesture points to her frames during the line.
  var arm:Node3D=hunter_avatar.get_node_or_null("RightArm")
  if arm!=null:
   var original_angle:float=arm.rotation_degrees.z
   var glasses_gesture:=create_tween()
   glasses_gesture.tween_property(arm,"rotation_degrees:z",-48.0,0.28)
   glasses_gesture.tween_property(arm,"rotation_degrees:z",original_angle,0.46)
 elif current_hunter=="The Girl Genius":
  message+="  (Jenny Kay smiles, braces visible.)"
 _show_dialogue(current_hunter,[str(LINES.get(current_hunter,"Ready to play?")),"Let's see whether you can outrun the pack."])

func _show_offers() -> void:
 _stop_entrance_video()
 countdown.stop()
 tron_active=true
 _set_studio_camera("hunt_table")
 phase="offers"
 music_director.stop_entrance()
 _clear_ui()
 message=SLOGANS.offers
 _heading(current_hunter+" — HUNTER OFFERS")
 _scoreboard()
 var base:int=maxi(10000,individual_money)
 var accuracy:float=float(right_answers)/float(maxi(1,answer_number))
 var performance:float=clampf(float(right_answers)/12.0*0.65+accuracy*0.35,0.0,1.0)
 var low:int=maxi(0,int(floor(float(individual_money)*(0.15+0.45*performance)/1000.0))*1000)
 var high:int=int(ceil((float(individual_money)+maxf(5000.0,float(individual_money)*(1.5+3.0*performance)))/1000.0))*1000
 var offers:Array[int]=[low,individual_money,high]
 var starts:Array[int]=[2,3,4]
 for i in range(3):
  var pick:int=i
  _button(["LOW OFFER","CASH BUILDER","HIGH OFFER"][i]+"  $"+_money(offers[i])+"  |  START "+str(starts[i])+"/6",func() -> void:
   offered_money=offers[pick]
   player_steps=starts[pick]
   hunter_steps=0
   _head_to_head()
  )
func _head_to_head() -> void:
 if contestant_avatar != null and is_instance_valid(contestant_avatar):
  contestant_avatar.queue_free()
 contestant_avatar=_featured_contestant(contestant_index)
 contestant_avatar.position=Vector3(0,0,6.3)
 contestant_avatar.rotation.y=PI
 contestant_avatar.visible=true
 camera.position=Vector3(0,6.8,13.7)
 camera.look_at(Vector3(0,1.8,-2.1))
 phase="head_to_head"
 _clear_ui()
 message=SLOGANS.offers
 _heading("HEAD-TO-HEAD — "+current_hunter)
 _label(contestant_names[contestant_index]+" faces "+current_hunter)
 _scoreboard()
 _h2h_question()

func _h2h_question() -> void:
 if phase!="head_to_head":
  phase="head_to_head"
 _update_head_to_head_board()
 _set_studio_camera("hunt_table")
 _clear_ui()
 _heading("FACE THE HUNTER")
 _label("CONTESTANT %d/6  •  HUNTER %d/6  •  $%s" % [player_steps,hunter_steps,_money(offered_money)])
 active_question=_question()
 _show_broadcast_question(active_question,func(selected: int) -> void: _lock_h2h_answer(selected))

func _lock_h2h_answer(selected: int) -> void:
 if phase!="head_to_head":
  return
 head_player_answer=selected
 head_hunter_answer=int(active_question[2]) if rng.randf()<0.73 else (int(active_question[2])+rng.randi_range(1,3))%4
 phase="head_locked"
 _clear_ui()
 _heading("BOTH ANSWERS LOCKED IN")
 _label(str(active_question[0]),true)
 _label("CONTESTANT LOCKED: "+["A","B","C","D"][selected])
 _label("HUNTER LOCKED: HIDDEN UNTIL REVEAL")
 _button("REVEAL BOTH ANSWERS",_reveal_h2h_answers)

func _reveal_h2h_answers() -> void:
 if phase!="head_locked":
  return
 var player_correct:bool=head_player_answer==int(active_question[2])
 var hunter_correct:bool=head_hunter_answer==int(active_question[2])
 if player_correct:
  player_steps+=1
 if hunter_correct:
  hunter_steps+=1
 answer_cues.play_answer(player_correct)
 phase="head_reveal"
 _clear_ui()
 _update_head_to_head_board()
 _heading("HEAD-TO-HEAD — ANSWERS REVEALED")
 _label(str(active_question[0]),true)
 _label("YOU:  "+["A","B","C","D"][head_player_answer]+"  —  "+("CORRECT" if player_correct else "INCORRECT"))
 _label("HUNTER:  "+["A","B","C","D"][head_hunter_answer]+"  —  "+("CORRECT" if hunter_correct else "INCORRECT"))
 _label("CONTESTANT %d/6  •  HUNTER %d/6" % [player_steps,hunter_steps])
 _button("CONTINUE",_continue_h2h)

func _continue_h2h() -> void:
 if phase!="head_reveal":
  return
 if player_steps>=6:
  _end_head_to_head(true)
 elif hunter_steps>=player_steps:
  _end_head_to_head(false)
 else:
  phase="head_to_head"
  _h2h_question()
func _end_head_to_head(won: bool) -> void:
 if warning_light != null:
  warning_light.light_energy=0.0
 if won:
  surviving+=1
  team_money+=offered_money
 round_results.append({"name":contestant_names[contestant_index],"won":won,"hunter":current_hunter,"money":offered_money})
 contestant_index+=1
 if contestant_index<4:
  _builder_intro()
 else:
  if surviving>0:
   _raven_offer()
  else:
   _show_result(false)

func _raven_offer() -> void:
 phase="raven_offer"
 current_hunter="The Raven"
 message=SLOGANS.raven
 _clear_ui()
 _heading("FACE THE RAVEN — DOUBLE OR NOTHING")
 _label("You got past the Hunters. But double your prize pot says YOU CAN'T BEAT ME!")
 _label("Team prize: $"+_money(team_money)+" · "+str(surviving)+" survivors")
 if perfect_rounds>0:
  _label("SUPER OFFER UNLOCKED! Perfect Cash Builder rounds: "+str(perfect_rounds))
 music_director.play_entrance("The Raven","hunt")
 _button("DECLINE — KEEP $"+_money(team_money),func() -> void:
  double_or_nothing=false
  _final_team()
 )
 _button("ACCEPT — PLAY FOR $"+_money(team_money*2),func() -> void:
  double_or_nothing=true
  team_money*=2
  _final_team()
 )
 _show_dialogue("Arianna Dawson",[_arianna_introduction("The Raven"),"And the question is: are you brave enough for double or nothing?"])

func _final_team() -> void:
 phase="final_team"
 final_score=0
 final_target=0
 raven_score=0
 time_remaining=120.0
 message=SLOGANS.final
 _clear_ui()
 _set_studio_camera("hunt_table")
 _heading("FACE THE RAVEN — TEAM ROUND")
 _label("Two minutes. Every correct answer adds a step.")
 _label("Survivors' head start: "+str(maxi(1,surviving)))
 countdown.start()
 _final_question()

func _final_question() -> void:
 if phase!="final_team":
  return
 _clear_ui()
 _set_studio_camera("hunt_table")
 _heading("FACE THE RAVEN — TEAM TARGET")
 _label("CORRECT %d  +  HEAD START %d  =  TARGET %d" % [final_score,maxi(1,surviving),final_score+maxi(1,surviving)])
 _scoreboard()
 active_question=_question()
 _show_broadcast_question(active_question,func(selected: int) -> void: _answer_final_team(selected))
 _add_question_pass("FinalTeamPass",func() -> void: _answer_final_team(-1))

func _answer_final_team(selected: int) -> void:
 if phase!="final_team":
  return
 var good:bool=selected>=0 and selected==int(active_question[2])
 if selected>=0:
  _reveal_answer(selected,good)
 if good:
  final_score+=1
 _final_question()

func _end_team_final() -> void:
 if phase!="final_team":
  return
 countdown.stop()
 final_target=final_score+maxi(1,surviving)
 phase="final_break"
 _clear_ui()
 _heading("TEAM TARGET: "+str(final_target))
 _label("%d right answers + %d surviving contestant(s) head start." % [final_score,maxi(1,surviving)])
 _label("The Raven gets 2 minutes. Each miss gives the team a pushback.")
 _button("BEGIN THE RAVEN'S CHASE",_final_raven)

func _final_raven() -> void:
 countdown.stop()
 phase="final_raven"
 time_remaining=120.0
 raven_score=0
 raven_ai_seconds=0
 music_director.play_entrance("The Raven","hunt")
 _clear_ui()
 _set_studio_camera("hunt_table")
 message=SLOGANS.final
 _heading("THE RAVEN IS CHASING")
 _label("TARGET %d STEPS • TWO MINUTES" % final_target)
 _button("START RAVEN CLOCK",func() -> void:
  countdown.start()
  _raven_question_screen()
 )

func _raven_question_screen() -> void:
 if phase!="final_raven":
  return
 _clear_ui()
 _heading("THE RAVEN IS ANSWERING")
 _label("TARGET %d  •  RAVEN %d  •  TIME %s" % [final_target,raven_score,_clock_string(ceili(time_remaining))])
 active_question=_question()
 _label(str(active_question[0]),true)
 _label("The Raven is thinking...")

func _raven_ai_answer() -> void:
 if phase!="final_raven":
  return
 var correct:bool=rng.randf()<raven_accuracy
 answer_cues.play_answer(correct)
 if correct:
  raven_score+=1
  if raven_score>=final_target:
   _show_result(false)
   return
  _raven_question_screen()
 else:
  countdown.stop()
  phase="final_pushback"
  _clear_ui()
  _heading("THE RAVEN MISSED — PUSHBACK!")
  _label("Raven %d / Target %d • Clock frozen at %s" % [raven_score,final_target,_clock_string(ceili(time_remaining))])
  active_question=_question()
  _show_broadcast_question(active_question,func(choice: int) -> void: _resolve_pushback(choice))

func _resolve_pushback(choice: int) -> void:
 if phase!="final_pushback":
  return
 var correct:bool=choice==int(active_question[2])
 _reveal_answer(choice,correct)
 if correct:
  if raven_score>0:
   raven_score-=1
  else:
   final_target+=1
 phase="final_raven"
 raven_ai_seconds=0
 countdown.start()
 _raven_question_screen()

func _btw_offer(count: int) -> Dictionary:
 # Performance-based prototype offer, adapted from the Chase project's BTC rules.
 var performance:int=mini(5,right_answers)
 var seconds:int=maxi(15,int(round(69.0-float(count)*7.0+float(performance)*2.0)))
 var base:int=maxi(1000,individual_money)
 var prize:int=int(round(float(base*(count+performance))*(1.0+float(performance)*0.18)/1000.0))*1000
 return {"seconds":seconds,"prize":prize}

func _btw_selection() -> void:
 countdown.stop()
 phase="btw_selection"
 _set_studio_camera("btw_hunters")
 _clear_ui()
 message=SLOGANS.btw
 _heading("BEAT THE HUNTERS — CHOOSE YOUR CHALLENGE")
 _label("Five-question Cash Builder: $%s. Pick 2–5 Hunters." % _money(individual_money))
 _label("More Hunters = a harder challenge and a different prize offer.")
 for n in range(2,6):
  var count:int=n
  var offer:Dictionary=_btw_offer(count)
  _button("%d HUNTERS  —  $%s  •  %d SECONDS" % [n,_money(int(offer["prize"])),int(offer["seconds"])],func() -> void:
   btw_hunters=count
   btw_clock=float(offer["seconds"])
   team_money=int(offer["prize"])
   _btw_intro()
  )
 _update_btw_stations()

func _btw_intro() -> void:
 phase="btw_intro"
 _clear_ui()
 _set_studio_camera("btw_hunters")
 _update_btw_stations()
 _heading("THE PACK IS COMING")
 _label("%d Hunters — prize $%s" % [btw_hunters,_money(team_money)])
 for i in range(btw_hunters):
  _label(btw_lineup[i])
 _button("BEGIN CLOCK BATTLE",func() -> void:
  time_remaining=60.0
  btw_turn="player"
  btw_ai_seconds=0
  music_director.play_entrance(btw_lineup[0],"btw")
  _btw_duel()
 )

func _btw_duel() -> void:
 phase="btw_duel"
 _set_studio_camera("btw_duel")
 _update_btw_stations()
 if countdown.is_stopped():
  countdown.start()
 _btw_battle_question()

func _btw_battle_question() -> void:
 if phase!="btw_duel":
  return
 _clear_ui()
 _heading("BEAT THE HUNTERS — CLOCK BATTLE")
 _scoreboard()
 _update_3d_screens()
 active_question=_question()
 if btw_turn=="player":
  _show_broadcast_question(active_question,func(selected: int) -> void: _btw_player_answer(selected))
  _add_question_pass("ClockBattlePass",func() -> void: _btw_player_answer(-1))
 else:
  _label("HUNTERS' TURN  •  %d HUNTERS ACTIVE" % btw_hunters,true)
  _label("QUESTION: "+str(active_question[0]),true)
  _label("The Hunters are buzzing in. Their clock is running.")

func _btw_player_answer(choice: int) -> void:
 if phase!="btw_duel" or btw_turn!="player":
  return
 var correct:bool=choice>=0 and choice==int(active_question[2])
 if choice>=0:
  _reveal_answer(choice,correct)
 if correct:
  btw_turn="hunter"
  btw_ai_seconds=0
 # A wrong answer or pass leaves the contestant's clock running.
 _btw_battle_question()

func _btw_hunter_answer() -> void:
 if phase!="btw_duel" or btw_turn!="hunter":
  return
 var correct:bool=rng.randf()<0.78
 answer_cues.play_answer(correct)
 if correct:
  btw_turn="player"
 # A missed Hunter question leaves the Hunters' clock running.
 _btw_battle_question()

func _start_raven_victory_celebration() -> void:
 # A Wolfpack-colored confetti shower is unique to beating The Raven.
 # The celebration overlays the actual studio; no replacement backdrop.
 if victory_confetti != null and is_instance_valid(victory_confetti):
  victory_confetti.queue_free()
 victory_confetti=Node3D.new()
 victory_confetti.name="RavenDefeatedConfetti"
 studio.add_child(victory_confetti)
 for color in [Color("#ec263f"),Color("#ffb547"),Color("#f8f4ed")]:
  var rain:=CPUParticles3D.new()
  rain.name="Confetti_%s" % color.to_html(false)
  rain.position=Vector3(0,6.5,-1.5)
  rain.emitting=false
  rain.amount=135
  rain.lifetime=5.5
  rain.one_shot=false
  rain.explosiveness=0.0
  rain.local_coords=false
  rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
  rain.emission_box_extents=Vector3(8.2,0.12,5.4)
  rain.direction=Vector3(0,-1,0)
  rain.spread=38.0
  rain.gravity=Vector3(0,-3.7,0)
  rain.initial_velocity_min=0.8
  rain.initial_velocity_max=2.0
  var sheet:=QuadMesh.new()
  sheet.size=Vector2(0.13,0.22)
  var paper:=StandardMaterial3D.new()
  paper.albedo_color=color
  paper.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  paper.cull_mode=BaseMaterial3D.CULL_DISABLED
  sheet.material=paper
  rain.mesh=sheet
  victory_confetti.add_child(rain)
  rain.emitting=true
 camera.position=Vector3(0,7.1,16.4)
 camera.look_at(Vector3(0,2.1,-2.4))
 studio_burst=1.0
 music_director.play_entrance("Raven Defeated - Victory March","hunt")

func _show_result(won: bool) -> void:
 var defeated_raven:bool=won and mode=="hunt" and phase=="final_raven"
 countdown.stop()
 music_director.stop_entrance()
 phase="result"
 _clear_ui()
 raven_defeated_celebration=defeated_raven
 message="THE RAVEN HAS BEEN DEFEATED!" if defeated_raven else "VICTORY!" if won else "THE WOLFPACK WINS."
 _heading(message)
 _label("Prize awarded: $"+_money(team_money if won else 0))
 _button("PLAY AGAIN",_main_menu)
 if defeated_raven:
  _start_raven_victory_celebration()
  _show_dialogue("Arianna Dawson",["THE RAVEN HAS BEEN DEFEATED!","The team has done it!","The Hunt is over — and the prize is theirs!"])
 else:
  _show_dialogue("Arianna Dawson",["Congratulations!" if won else "The Wolfpack takes this one.","That's the end of the Hunt."])
