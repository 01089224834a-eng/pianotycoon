extends Node3D

const WOOD := preload("res://academy_wood.gdshader")
const FINISH := preload("res://academy_finish.gdshader")
const FABRIC := preload("res://academy_fabric.gdshader")
const HALO := preload("res://academy_outline.gdshader")
var camera := Camera3D.new()
var piano := Node3D.new()
var outline := ShaderMaterial.new()
var materials := {}
var targets: Array[Dictionary] = []
var keys: Array[MeshInstance3D] = []
var voices: Array[Node] = []
var key_motion := {}
var roll_display: MeshInstance3D
var camera_home := Vector3(-0.28,1.86,6.28)
var look_home := Vector3(0.23,1.40,-2.70)

func _ready():
	outline.shader = HALO
	make_materials()
	make_room()
	make_furniture()
	make_piano()
	make_lighting()
	add_child(camera)
	camera.current = true
	pose(0.0)

func pose(amount: float):
	var final_eye := piano.to_global(Vector3(0,3.40,0.155))
	var mid_eye := Vector3(1.62,2.25,3.75)
	var final_look := piano.to_global(Vector3(0,1.02,0.155))
	var mid_look := piano.to_global(Vector3(0,1.10,0.33))
	camera.position = camera_home.lerp(mid_eye,amount).lerp(mid_eye.lerp(final_eye,amount),amount)
	var aim := look_home.lerp(mid_look,amount).lerp(mid_look.lerp(final_look,amount),amount)
	var instrument_up := piano.global_basis * Vector3.FORWARD
	var up := Vector3.UP.lerp(instrument_up,smoothstep(0.41,1.0,amount)).normalized()
	camera.look_at(aim,up)
	camera.fov = lerpf(68,39.8,amount)

func matte(name: String, color: String, roughness: float = 0.65, metallic: float = 0.0):
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	material.roughness = roughness
	material.metallic = metallic
	materials[name] = material

func timber(name: String, dark: String, light: String, fiber_scale: Vector3):
	var material := ShaderMaterial.new()
	material.shader = WOOD
	material.set_shader_parameter("dark_wood",Color(dark))
	material.set_shader_parameter("light_wood",Color(light))
	material.set_shader_parameter("fiber_scale",fiber_scale)
	materials[name] = material

func finish(name: String, tint: String, roughness: float, texture_strength: float):
	var material := ShaderMaterial.new()
	material.shader = FINISH
	material.set_shader_parameter("tint",Color(tint))
	material.set_shader_parameter("roughness",roughness)
	material.set_shader_parameter("texture_strength",texture_strength)
	materials[name] = material

func make_materials():
	timber("walnut","#382016","#8e583a",Vector3(2,43,32))
	timber("floor","#503426","#9f6747",Vector3(2.1,32,29))
	timber("panel","#322019","#6e4936",Vector3(37,3,29))
	timber("door","#4a2a20","#7f5741",Vector3(34,2,36))
	finish("cream","#cdb69f",0.88,0.14)
	finish("ceiling","#c4ad97",0.93,0.09)
	matte("white","#f6e6ca",0.29)
	matte("ivory","#fff1dc",0.32)
	matte("frame","#242425",0.37,0.32)
	finish("black","#201c20",0.31,0.04)
	finish("grand_rim","#2d2526",0.35,0.04)
	finish("grand_bevel","#4b3933",0.29,0.02)
	finish("grand_lid","#241e20",0.24,0.04)
	matte("grand_seam","#130f10",0.39)
	matte("felt","#693936",0.94)
	matte("pressed_white","#c3ac69",0.46)
	matte("pressed_black","#806653",0.38)
	matte("locked_white","#a29b8a",0.83)
	matte("gold","#c69b5c",0.32,0.61)
	matte("leather","#412f31",0.55)
	matte("linen","#b89572",0.95)
	var fabric := ShaderMaterial.new()
	fabric.shader = FABRIC
	fabric.set_shader_parameter("base_tint",Color("#716a55"))
	fabric.set_shader_parameter("accent_tint",Color("#805849"))
	fabric.set_shader_parameter("thread_tint",Color("#ae8d64"))
	materials.rug = fabric
	var piano_rug := fabric.duplicate() as ShaderMaterial
	piano_rug.set_shader_parameter("base_tint",Color("#625f50"))
	piano_rug.set_shader_parameter("accent_tint",Color("#63443e"))
	piano_rug.set_shader_parameter("half_extent",Vector2(1.44,1.17))
	materials.piano_rug = piano_rug
	matte("rug_edge","#a28b6c",0.94)
	matte("rug_line","#635942",0.94)
	matte("soil","#332821")
	matte("leaf","#4b6740")
	matte("leaf_light","#728250")
	matte("terracotta","#a87353")
	matte("petal","#f1deb9",0.95)
	matte("petal_dark","#dac29b",0.93)
	matte("vase","#68746b",0.24)
	matte("book_red","#814c3f")
	matte("book_green","#586051")
	matte("book_blue","#455968")
	matte("paper","#f3ddaf")
	matte("screen","#203239")
	matte("meter","#6c9b9b")
	matte("backlight","#bcc5b1")
	matte("window_land","#91a18b")
	matte("window_crown","#75896e")
	matte("window_crown_light","#9ead81")
	matte("window_trunk","#8a8067")
	matte("bracket","#674d3a")
	matte("velvet","#6c3933",0.92)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.73,0.83,0.82,0.14)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.16
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	materials.glass = glass
	var shade := StandardMaterial3D.new()
	shade.albedo_color = Color("#f7da9e")
	shade.emission_enabled = true
	shade.emission = Color("#ffe1a7")
	shade.emission_energy_multiplier = 0.75
	materials.shade = shade

func mesh(parent: Node3D, shape: Mesh, at: Vector3, surface: String) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = shape
	instance.position = at
	instance.material_override = materials[surface]
	parent.add_child(instance)
	return instance

func box(parent: Node3D, at: Vector3, size: Vector3, surface: String) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size
	return mesh(parent,shape,at,surface)

func cylinder(parent: Node3D, at: Vector3, top: float, bottom: float, height: float, surface: String) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = top
	shape.bottom_radius = bottom
	shape.height = height
	shape.radial_segments = 24
	return mesh(parent,shape,at,surface)

func ball(parent: Node3D, at: Vector3, size: Vector3, surface: String) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radial_segments = 14
	shape.rings = 7
	var instance := mesh(parent,shape,at,surface)
	instance.scale = size
	return instance

func group(parent: Node3D, at: Vector3, turn: float = 0.0) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = at
	node.rotation.y = turn
	return node

func make_room():
	box(self,Vector3(0,-0.14,0),Vector3(11.7,0.24,16.5),"walnut")
	basketweave_floor()
	box(self,Vector3(0,3.6,0),Vector3(12.1,0.19,16.4),"ceiling")
	box(self,Vector3(0,1.78,-8.1),Vector3(12,3.6,0.22),"cream")
	for side in [-1,1]:
		box(self,Vector3(side*5.95,1.78,0),Vector3(0.22,3.6,16.5),"cream")
		box(self,Vector3(side*5.81,0.14,0),Vector3(0.12,0.28,16.4),"panel")
		box(self,Vector3(side*5.83,3.43,0),Vector3(0.12,0.16,16.4),"panel")
	box(self,Vector3(0,0.13,-7.96),Vector3(11.9,0.26,0.12),"panel")
	for x in [-4.7,-3.8,-2.9,2.1,3,3.9]:
		box(self,Vector3(x,3.46,-7.92),Vector3(0.04,0.10,0.17),"gold")
	add_millwork()
	var door := group(self,Vector3(0.58,0,-7.89))
	box(door,Vector3(0,1.27,0),Vector3(1.51,2.54,0.13),"panel")
	box(door,Vector3(0,1.18,0.09),Vector3(1.28,2.35,0.08),"door")
	for y in [0.55,1.68]:
		box(door,Vector3(0,y,0.14),Vector3(1.06,0.86,0.04),"walnut")
		box(door,Vector3(0,y,0.17),Vector3(0.91,0.70,0.03),"door")
	box(door,Vector3(-0.48,1.07,0.21),Vector3(0.15,0.026,0.09),"gold")
	var carpet := group(self,Vector3(0.03,0.013,-1.75))
	box(carpet,Vector3.ZERO,Vector3(3.26,0.026,5.25),"rug_edge")
	box(carpet,Vector3(0,0.014,0),Vector3(3.09,0.012,5.09),"rug")
func basketweave_floor():
	var rng := RandomNumberGenerator.new()
	rng.seed = 7087
	var tile_size := 0.81
	var slat_mesh := BoxMesh.new()
	slat_mesh.size = Vector3(tile_size-0.007,0.035,tile_size/4-0.006)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	batch.mesh = slat_mesh
	batch.instance_count = 20*14*4
	var instance_index := 0
	for row in 20:
		for column in 14:
			var center := Vector3(-5.27+column*tile_size,-0.019,-7.73+row*tile_size)
			var turn := PI*0.5 if (row+column)%2 else 0.0
			var orientation := Basis(Vector3.UP,turn)
			for slat in 4:
				var offset := orientation*Vector3(0,0,(slat-1.5)*tile_size/4)
				batch.set_instance_transform(instance_index,Transform3D(orientation,center+offset))
				batch.set_instance_custom_data(instance_index,Color(rng.randf_range(0.0,1.0),1,0,1))
				instance_index += 1
	var floor_node := MultiMeshInstance3D.new()
	floor_node.multimesh = batch
	floor_node.material_override = materials.floor
	floor_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(floor_node)

func add_millwork():
	for side in [-1,1]:
		var turn := float(-side)*PI/2
		var molding := group(self,Vector3(side*5.795,0,0),turn)
		box(molding,Vector3(0,0.485,0),Vector3(16.25,0.79,0.035),"panel")
		box(molding,Vector3(0,0.901,0.047),Vector3(16.25,0.058,0.095),"walnut")
		box(molding,Vector3(0,0.876,0.048),Vector3(16.25,0.012,0.098),"gold")
		for i in 17:
			var x := -7.68+i*0.94
			box(molding,Vector3(x,0.493,0.025),Vector3(0.78,0.59,0.020),"walnut")
			box(molding,Vector3(x,0.493,0.038),Vector3(0.67,0.49,0.013),"panel")
	var left := group(self,Vector3(-5.72,0,-1.15),PI/2)
	for x in [-1.33,0,1.33]:
		framed_score(left,Vector3(x,1.92,0),0)
	for x in [-3.56,2.8]:
		wall_lamp(left,Vector3(x,2.34,0.05))
	var rear := group(self,Vector3(-0.56,0,-7.87))
	framed_score(rear,Vector3(-0.51,1.94,0),0)
	wall_lamp(rear,Vector3(2.05,2.42,0))
	for x in [-2.0,2.08]:
		box(self,Vector3(x,3.47,-1.4),Vector3(0.085,0.045,11.0),"frame")
		for z in [-5.7,-3.1,-0.5,2.12]:
			var fixture := group(self,Vector3(x,3.37,z))
			fixture.rotation.z = -x*0.12
			cylinder(fixture,Vector3.ZERO,0.061,0.064,0.16,"frame")
			cylinder(fixture,Vector3(0,-0.08,0),0.050,0.050,0.017,"shade")

func wall_lamp(parent: Node3D, at: Vector3):
	var fixture := group(parent,at)
	box(fixture,Vector3.ZERO,Vector3(0.14,0.26,0.06),"bracket")
	box(fixture,Vector3(0,-0.08,0.12),Vector3(0.034,0.034,0.23),"gold")
	cylinder(fixture,Vector3(0,0.038,0.205),0.085,0.15,0.22,"shade")
	point(fixture,Vector3(0,0.01,0.23),Color("#ffd1a0"),0.26,2.7,false)

func frame_glass(base: Node3D, width: float, label_text: String, action: String):
	var frame := group(base,Vector3.ZERO)
	var highlight: Array[MeshInstance3D] = []
	for y in [0.08,2.45,3.21]:
		highlight.append(box(frame,Vector3(0,y,0),Vector3(width,0.085,0.11),"frame"))
	for i in range(5):
		var x := width*(i/4.0-0.5)
		highlight.append(box(frame,Vector3(x,1.64,0),Vector3(0.07,3.22,0.1),"frame"))
	var door_width := width/4
	var glass_door := group(frame,Vector3(door_width*0.5,0,0.024))
	for i in range(4):
		var x := width*((i+0.5)/4.0-0.5)
		var pane_parent := glass_door if i == 2 else frame
		var pane_x := 0.0 if i == 2 else x
		box(pane_parent,Vector3(pane_x,1.27,0.017),Vector3(door_width-0.069,2.29,0.013),"glass").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		box(frame,Vector3(x,2.82,0.002),Vector3(door_width-0.069,0.68,0.013),"glass").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for border in [-1,1]:
		highlight.append(box(glass_door,Vector3(border*(door_width/2-0.056),1.26,0.009),Vector3(0.044,2.33,0.073),"frame"))
	highlight.append(box(glass_door,Vector3(0,0.13,0.009),Vector3(door_width-0.088,0.044,0.073),"frame"))
	highlight.append(box(glass_door,Vector3(-0.28,1.11,0.09),Vector3(0.032,0.23,0.05),"gold"))
	sign_3d(frame,Vector3(0,2.58,0.09),label_text,1.73)
	add_target(frame,Vector3(0,1.47,0),Vector3(width/2,1.45,0.17),action,highlight)
	targets.back().merge({"door":glass_door,"door_width":door_width})

func sign_3d(parent: Node3D, at: Vector3, title: String, width: float):
	box(parent,at,Vector3(width,0.29,0.055),"gold")
	box(parent,at+Vector3(0,0,0.034),Vector3(width-0.038,0.254,0.024),"panel")
	var sign := Label3D.new()
	sign.text = title
	sign.font = SystemFont.new()
	sign.font.font_names = PackedStringArray(["Georgia","Times New Roman"])
	sign.font_size = 46
	sign.pixel_size = 0.0029
	sign.modulate = Color("#ffe2b1")
	sign.outline_size = 0
	sign.position = at+Vector3(0,0,0.052)
	parent.add_child(sign)

func bookshelf(parent: Node3D, at: Vector3, width: float) -> Node3D:
	var shelf := group(parent,at)
	box(shelf,Vector3(0,1.34,-0.19),Vector3(width,2.68,0.063),"panel")
	for side in [-1,1]:
		box(shelf,Vector3(width*0.5*side,1.35,0),Vector3(0.075,2.7,0.42),"walnut")
	for row in 6:
		var y := 0.10+row*0.50
		box(shelf,Vector3(0,y,0),Vector3(width,0.053,0.43),"walnut")
		if row == 5:
			break
		var colors := ["book_red","book_green","book_blue","linen","panel"]
		for i in range(int(width/0.115)-1):
			var h := 0.22+0.055*((i*3+row*2)%4)
			var x := -width/2+0.14+i*0.111
			box(shelf,Vector3(x,y+0.031+h/2,-0.012),Vector3(0.091,h,0.28),colors[(i+row)%colors.size()])
			box(shelf,Vector3(x,y+h*0.73,0.133),Vector3(0.062,0.012,0.005),"gold")

	return shelf

func desk(parent: Node3D, at: Vector3, width: float, depth: float) -> Node3D:
	var unit := group(parent,at)
	box(unit,Vector3(0,0.84,0),Vector3(width,0.084,depth),"walnut")
	for x in [-1,1]:
		for z in [-1,1]:
			box(unit,Vector3(x*(width/2-0.08),0.42,z*(depth/2-0.08)),Vector3(0.075,0.84,0.075),"panel")
	return unit

func plant(parent: Node3D, at: Vector3, size: float):
	var node := group(parent,at)
	node.scale = Vector3.ONE*size
	cylinder(node,Vector3(0,0.21,0),0.29,0.20,0.43,"terracotta")
	cylinder(node,Vector3(0,0.43,0),0.302,0.302,0.057,"terracotta")
	cylinder(node,Vector3(0,0.46,0),0.26,0.26,0.018,"soil")
	for i in 12:
		var angle := i*2.39996
		var t := 0.36+float(i%4)*0.14
		var radius := 0.19+float(i%3)*0.11
		var leaf_at := Vector3(cos(angle)*radius,0.58+t,sin(angle)*radius)
		var origin := Vector3(0,0.47,0)
		var stem := cylinder(node,(leaf_at+origin)/2,0.009,0.015,origin.distance_to(leaf_at),"leaf")
		stem.quaternion = Quaternion(Vector3.UP,(leaf_at-origin).normalized())
		var leaf := ball(node,leaf_at,Vector3(0.46,0.047,0.21),"leaf" if i%3 else "leaf_light")
		leaf.rotation = Vector3(0.20,-angle,0.55)

func framed_score(parent: Node3D, at: Vector3, turn: float):
	var picture := group(parent,at,turn)
	box(picture,Vector3.ZERO,Vector3(1.03,0.77,0.055),"panel")
	box(picture,Vector3(0,0,0.037),Vector3(0.95,0.69,0.024),"gold")
	box(picture,Vector3(0,0,0.055),Vector3(0.89,0.62,0.014),"paper")
	for staff in 2:
		for row in 5:
			box(picture,Vector3(0,0.16-staff*0.29-row*0.022,0.065),Vector3(0.64,0.005,0.003),"leather")
		for note in 7:
			var x := -0.28+note*0.09
			var y := 0.11-staff*0.29+(note*3%5)*0.021
			ball(picture,Vector3(x,y,0.073),Vector3(0.036,0.025,0.012),"frame")
			box(picture,Vector3(x+0.015,y+0.039,0.073),Vector3(0.005,0.087,0.003),"frame")

func monitor(parent: Node3D, at: Vector3, bands: int):
	var unit := group(parent,at)
	box(unit,Vector3(0,0.18,0.02),Vector3(0.083,0.36,0.08),"frame")
	box(unit,Vector3(0,0.43,0),Vector3(0.67,0.45,0.075),"frame")
	box(unit,Vector3(0,0.43,0.041),Vector3(0.62,0.40,0.011),"screen")
	for bar in bands:
		var height := 0.027+(sin(bar*2.72)*0.5+0.5)*0.22
		box(unit,Vector3(-0.273+bar*0.545/bands,0.26+height/2,0.051),Vector3(0.012,height,0.005),"meter")

func make_furniture():
	var lab := group(self,Vector3(-3.47,0,-4.69))
	frame_glass(lab,4.35,"Research","연구실")
	bookshelf(lab,Vector3(-1.45,0,-2.85),1.22)
	var station := desk(lab,Vector3(0.28,0,-1.9),2.47,0.75)
	monitor(station,Vector3(-0.48,0.89,0),23)
	monitor(station,Vector3(0.34,0.89,-0.05),20)
	framed_score(lab,Vector3(0.42,2.02,-3.17),0)
	chair(lab,Vector3(0.27,0,-1.28),0)
	partition(lab,2.175,3.15)
	partition(lab,-2.175,3.15)
	var studio := group(self,Vector3(2.55,0,-4.10),-PI/2)
	frame_glass(studio,5.1,"Score Workshop","악보 작업실")
	partition(studio,2.55,3.22)
	bookshelf(studio,Vector3(-1.66,0,-2.93),1.34)
	bookshelf(studio,Vector3(0,0,-2.93),1.34)
	var writing := desk(studio,Vector3(-0.20,0,-1.56),2.22,0.87)
	var folio := box(writing,Vector3(0.17,1.04,0.02),Vector3(0.64,0.05,0.50),"paper")
	folio.rotation.x = -0.52
	chair(studio,Vector3(-0.08,0,-0.86),0)
	desk_lamp(writing,Vector3(-0.7,0.9,-0.14))
	window_studio()
	var counter := group(self,Vector3(-3.96,0,2.95),-0.08)
	box(counter,Vector3(0,0.53,0),Vector3(2.65,1.06,0.77),"panel")
	box(counter,Vector3(0,1.08,0),Vector3(2.76,0.10,0.91),"linen")
	box(counter,Vector3(0,0.13,0),Vector3(2.72,0.064,0.80),"gold")
	for i in 27:
		box(counter,Vector3(-1.28+i*0.097,0.55,0.408),Vector3(0.052,0.86,0.056),"walnut")
	var counter_display := group(counter,Vector3(0.57,1.15,-0.035),2.73)
	monitor(counter_display,Vector3.ZERO,14)
	flowers(counter,Vector3(-1.0,1.15,0.29))
	desk_lamp(counter,Vector3(-0.73,1.15,-0.06))
	cylinder(counter,Vector3(0.05,1.16,0.27),0.097,0.116,0.05,"gold")
	bookshelf(self,Vector3(-5.58,0,1.38),2.4).rotation.y = PI/2
	plant(self,Vector3(-0.60,0,-7.15),0.98)
	plant(self,Vector3(-5.1,0,3.8),0.92)
	framed_score(self,Vector3(5.77,2.08,0.87),-PI/2)

func partition(parent: Node3D, side: float, depth: float):
	var wall := group(parent,Vector3(side,0,-depth/2))
	box(wall,Vector3(0,1.72,0),Vector3(0.15,3.44,depth),"cream")
	for face in [-1,1]:
		box(wall,Vector3(face*0.082,0.41,0),Vector3(0.024,0.79,depth),"panel")
		box(wall,Vector3(face*0.10,0.82,0),Vector3(0.042,0.062,depth),"walnut")
		box(wall,Vector3(face*0.10,3.33,0),Vector3(0.040,0.084,depth),"walnut")
	box(wall,Vector3(0,1.71,depth/2-0.015),Vector3(0.173,3.42,0.078),"frame")
	if side > 0.0:
		framed_score(wall,Vector3(0.09,1.97,0.12),PI/2)
		var fixture_mount := group(wall,Vector3(0.095,0,-0.91),PI/2)
		wall_lamp(fixture_mount,Vector3(0,2.47,0))

func window_studio():
	var window := group(self,Vector3(5.76,0,-4.21),-PI/2)
	box(window,Vector3(0,1.97,0.00),Vector3(5.65,2.48,0.064),"backlight")
	box(window,Vector3(0,1.20,0.041),Vector3(5.58,0.88,0.033),"window_land")
	for i in 17:
		var x := -2.60+i*0.321
		var height := 0.98+((i*7)%9)*0.087
		box(window,Vector3(x,0.96,0.072),Vector3(0.039,0.49,0.016),"window_trunk")
		var crown := ball(window,Vector3(x,height,0.088),Vector3(0.47,0.81,0.066),"window_crown" if i%3 else "window_crown_light")
		crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 5:
		box(window,Vector3(-2.82+i*1.41,1.97,0.143),Vector3(0.083,2.55,0.12),"frame")
	for y in [0.70,2.13,3.23]:
		box(window,Vector3(0,y,0.144),Vector3(5.70,0.082,0.12),"frame")
	box(window,Vector3(0,0.67,0.18),Vector3(5.76,0.061,0.25),"walnut")
	var sunlight := SpotLight3D.new()
	sunlight.position = Vector3(5.55,2.76,-2.66)
	sunlight.rotation_degrees = Vector3(-43,64,0)
	sunlight.light_color = Color("#f6e6bf")
	sunlight.light_energy = 0.68
	sunlight.spot_angle = 47
	sunlight.spot_range = 10.0
	sunlight.shadow_enabled = true
	add_child(sunlight)

func chair(parent: Node3D, at: Vector3, turn: float):
	var seat := group(parent,at,turn)
	box(seat,Vector3(0,0.48,0),Vector3(0.48,0.095,0.45),"leather")
	box(seat,Vector3(0,0.81,0.20),Vector3(0.43,0.43,0.07),"leather")
	for x in [-0.19,0.19]:
		for z in [-0.16,0.16]:
			box(seat,Vector3(x,0.23,z),Vector3(0.045,0.47,0.045),"panel")

func flowers(parent: Node3D, at: Vector3):
	var vase := group(parent,at)
	ball(vase,Vector3(0,0.12,0),Vector3(0.19,0.29,0.19),"vase")
	cylinder(vase,Vector3(0,0.255,0),0.06,0.067,0.098,"vase")
	for i in 6:
		var azimuth := i*2.39996
		var top := Vector3(cos(azimuth)*0.096,0.36+i%3*0.058,sin(azimuth)*0.096)
		var base := Vector3(0,0.25,0)
		var stem := cylinder(vase,(top+base)/2,0.004,0.009,top.distance_to(base),"leaf")
		stem.quaternion = Quaternion(Vector3.UP,(top-base).normalized())
		for petal in 7:
			var phase := petal*TAU/7.0
			var offset := Vector3(cos(phase)*0.043,cos(phase*3.0)*0.022,sin(phase)*0.043)
			ball(vase,top+offset,Vector3(0.061,0.054,0.061),"petal" if petal%3 else "petal_dark")

func desk_lamp(parent: Node3D, at: Vector3):
	var lamp := group(parent,at)
	cylinder(lamp,Vector3(0,0.021,0),0.14,0.17,0.042,"gold")
	cylinder(lamp,Vector3(0,0.22,0),0.026,0.033,0.42,"gold")
	cylinder(lamp,Vector3(0,0.47,0),0.095,0.25,0.21,"gold")
	cylinder(lamp,Vector3(0,0.373,0),0.218,0.218,0.02,"shade")
	point(lamp,Vector3(0,0.32,0),Color("#ffca78"),0.42,2.8,false)

func grand_profile() -> PackedVector2Array:
	# The bass rim stays straight. The treble rim curves inward toward the tail.
	return PackedVector2Array([
		Vector2(-1.335,0.29), Vector2(-1.335,-1.45), Vector2(-1.30,-1.72),
		Vector2(-1.17,-1.96), Vector2(-0.96,-2.13), Vector2(-0.70,-2.20),
		Vector2(-0.39,-2.16), Vector2(-0.12,-2.03), Vector2(0.08,-1.82),
		Vector2(0.18,-1.55), Vector2(0.29,-1.27), Vector2(0.53,-1.02),
		Vector2(0.82,-0.83), Vector2(1.09,-0.64), Vector2(1.27,-0.39),
		Vector2(1.335,-0.16), Vector2(1.335,0.29)
	])

func cabinet_layer(profile: PackedVector2Array, bottom: float, top: float, scale_factor: float, finish_name: String) -> MeshInstance3D:
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector2(0,-0.55)
	var outline_points := PackedVector2Array()
	for point in profile:
		outline_points.append(center.lerp(point,scale_factor))
	for index in Geometry2D.triangulate_polygon(outline_points):
		var point := outline_points[index]
		builder.add_vertex(Vector3(point.x,top,point.y))
	for i in outline_points.size():
		var a := outline_points[i]
		var b := outline_points[(i+1)%outline_points.size()]
		var upper_a := Vector3(a.x,top,a.y)
		var upper_b := Vector3(b.x,top,b.y)
		var lower_a := Vector3(a.x,bottom,a.y)
		var lower_b := Vector3(b.x,bottom,b.y)
		for vertex in [upper_b,upper_a,lower_a,upper_b,lower_a,lower_b]:
			builder.add_vertex(vertex)
	builder.generate_normals()
	return mesh(piano,builder.commit(),Vector3.ZERO,finish_name)

func grand_cabinet() -> Array[MeshInstance3D]:
	var profile := grand_profile()
	var shell: Array[MeshInstance3D] = []
	# Build the apron, curved rim, and lid with separate bevels and seams.
	shell.append(cabinet_layer(profile,0.755,0.835,0.943,"grand_seam"))
	shell.append(cabinet_layer(profile,0.835,0.875,0.982,"grand_bevel"))
	shell.append(cabinet_layer(profile,0.875,1.205,1.0,"grand_rim"))
	shell.append(cabinet_layer(profile,1.205,1.218,1.007,"grand_seam"))
	cabinet_layer(profile,1.212,1.224,0.92,"panel")
	var lid_hinge := group(piano,Vector3(-1.321,1.218,0))
	var lid_layers: Array[MeshInstance3D] = [
		cabinet_layer(profile,1.218,1.242,1.012,"grand_bevel"),
		cabinet_layer(profile,1.242,1.266,0.995,"grand_rim"),
		cabinet_layer(profile,1.266,1.276,0.967,"grand_lid")
	]
	for layer in lid_layers:
		layer.reparent(lid_hinge)
		shell.append(layer)
	lid_hinge.rotation.z = deg_to_rad(8.0)
	box(piano,Vector3(0.88,1.365,-0.36),Vector3(0.034,0.30,0.036),"gold")
	box(piano,Vector3(0,1.21,0.297),Vector3(2.57,0.075,0.055),"grand_seam")
	box(piano,Vector3(0,1.253,0.308),Vector3(2.61,0.021,0.031),"gold")
	for x in [-0.84,0.84]:
		var hinge := box(piano,Vector3(x,1.284,0.061),Vector3(0.145,0.020,0.045),"gold")
		hinge.reparent(lid_hinge)
	return shell

func grand_leg(at: Vector3):
	var leg := group(piano,at)
	cylinder(leg,Vector3(0,0.54,0),0.097,0.056,0.68,"black")
	cylinder(leg,Vector3(0,0.244,0),0.058,0.052,0.10,"gold")
	ball(leg,Vector3(0,0.156,0),Vector3(0.142,0.13,0.142),"frame")

func make_piano():
	add_child(piano)
	piano.position = Vector3(3.64,0,1.16)
	piano.rotation.y = -1.21
	var trim := grand_cabinet()
	trim.append(box(piano,Vector3(0,0.926,0.52),Vector3(2.68,0.113,0.81),"grand_rim"))
	box(piano,Vector3(0,1.041,0.233),Vector3(2.53,0.023,0.032),"felt")
	box(piano,Vector3(0,0.931,0.929),Vector3(2.60,0.023,0.023),"gold")
	for side in [-1,1]:
		trim.append(box(piano,Vector3(side*1.275,1.034,0.569),Vector3(0.172,0.136,0.725),"grand_rim"))
		box(piano,Vector3(side*1.278,1.111,0.564),Vector3(0.144,0.029,0.701),"grand_bevel")
		box(piano,Vector3(side*1.280,1.134,0.571),Vector3(0.106,0.017,0.663),"grand_lid")
		box(piano,Vector3(side*1.274,0.969,0.906),Vector3(0.163,0.043,0.027),"grand_seam")
		grand_leg(Vector3(side*1.145,0,0.37))
	grand_leg(Vector3(-0.65,0,-1.66))
	for x in [-0.165,0.165]:
		box(piano,Vector3(x,0.45,0.26),Vector3(0.042,0.62,0.054),"black")
	box(piano,Vector3(0,0.16,0.33),Vector3(0.43,0.16,0.22),"black")
	for pedal in [-0.13,0,0.13]:
		box(piano,Vector3(pedal,0.125,0.48),Vector3(0.061,0.044,0.22),"gold")
	keys.resize(12)
	voices.resize(12)
	var natural := [0,2,4,5,7,9,11]
	var sharp := {1:1,3:2,6:4,8:5,10:6}
	for i in 12:
		var flat_key: bool = i in natural
		var x := (float(natural.find(i))-3.0)*0.366 if flat_key else (float(sharp[i])-3.5)*0.366
		var y := 1.001 if flat_key else 1.06
		var z := 0.582 if flat_key else 0.434
		keys[i] = box(piano,Vector3(x,y,z),Vector3(0.353,0.048,0.655) if flat_key else Vector3(0.198,0.061,0.345),"ivory" if flat_key else "black")
		key_caption(keys[i], state_note(i), 0.239 if flat_key else 0.088, flat_key, 0.00037 if flat_key else 0.00034)
		key_caption(keys[i], "AWSEDFTGYHUJ"[i], 0.284 if flat_key else 0.127, flat_key, 0.00029)
		var voice := preload("res://voice.gd").new()
		keys[i].add_child(voice)
		voices[i] = voice
	box(piano,Vector3(0,0.012,0.77),Vector3(2.99,0.024,2.47),"rug_edge")
	box(piano,Vector3(0,0.027,0.77),Vector3(2.88,0.012,2.34),"piano_rug")
	var bench := group(piano,Vector3(0,0,1.42))
	box(bench,Vector3(0,0.48,0),Vector3(1.46,0.17,0.52),"leather")
	box(bench,Vector3(0,0.394,0),Vector3(1.43,0.047,0.51),"panel")
	for x in [-0.61,0.61]:
		for z in [-0.19,0.19]:
			box(bench,Vector3(x,0.195,z),Vector3(0.082,0.4,0.078),"panel")
	for x in [-0.47,-0.24,0,0.24,0.47]:
		for z in [-0.13,0.13]:
			ball(bench,Vector3(x,0.568,z),Vector3(0.036,0.014,0.033),"black")
	plant(piano,Vector3(1.62,0,-0.16),0.82)
	var small_table := desk(piano,Vector3(-1.68,0.0,0.77),0.54,0.54)
	box(small_table,Vector3(0.02,0.92,0.03),Vector3(0.29,0.063,0.32),"book_green").rotation.y = 0.20
	box(small_table,Vector3(0.01,0.963,0.02),Vector3(0.28,0.027,0.31),"paper").rotation.y = 0.20
	add_target(piano,Vector3(0,0.80,-0.69),Vector3(1.37,0.53,1.61),"피아노 연주",trim)

func point(parent: Node3D, at: Vector3, tint: Color, energy: float, light_range: float, shadows: bool):
	var lamp := OmniLight3D.new()
	lamp.position = at
	lamp.light_color = tint
	lamp.light_energy = energy
	lamp.omni_range = light_range
	lamp.shadow_enabled = shadows
	parent.add_child(lamp)

func pendant(at: Vector3, shade_radius: float):
	var lamp := group(self,at)
	cylinder(lamp,Vector3(0,0.25,0),0.014,0.014,0.49,"gold")
	cylinder(lamp,Vector3.ZERO,shade_radius,shade_radius,0.28,"shade")
	for y in [-0.143,0.143]:
		cylinder(lamp,Vector3(0,y,0),shade_radius+0.017,shade_radius+0.017,0.026,"gold")
	var pool := SpotLight3D.new()
	pool.position = Vector3(0,-0.19,0)
	pool.rotation_degrees.x = -90
	pool.light_color = Color("#ffcca0")
	pool.light_energy = 1.22
	pool.spot_range = 9.5
	pool.spot_angle = 62
	pool.shadow_enabled = true
	lamp.add_child(pool)
	point(lamp,Vector3(0,0.04,0),Color("#ffe1b4"),0.16,3.2,false)

func make_lighting():
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#413327")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#f8e8d7")
	environment.ambient_light_energy = 0.65
	var world_light := WorldEnvironment.new()
	world_light.environment = environment
	add_child(world_light)
	pendant(Vector3(-0.65,3.05,1.1),0.44)
	pendant(Vector3(0.2,3.05,-4.47),0.36)
	point(self,Vector3(-3.6,2.77,-6.55),Color("#ffcca1"),0.54,5.0,false)
	point(self,Vector3(4.65,2.85,-3.65),Color("#f7edda"),0.58,6.0,false)
	point(self,Vector3(3.05,2.9,2.6),Color("#ffcb95"),0.41,5.3,false)
	var daylight := DirectionalLight3D.new()
	daylight.rotation_degrees = Vector3(-33,-58,12)
	daylight.light_color = Color("#fff0da")
	daylight.light_energy = 0.28
	add_child(daylight)

func add_target(node: Node3D, center: Vector3, half: Vector3, target_name: String, highlight: Array[MeshInstance3D]):
	targets.append({"node":node,"center":center,"half":half,"name":target_name,"highlight":highlight})

func ray_box(screen_position: Vector2, node: Node3D, bounds: AABB) -> float:
	var inverse := node.global_transform.affine_inverse()
	var origin := camera.project_ray_origin(screen_position)
	var direction := camera.project_ray_normal(screen_position)
	var start := inverse*origin
	var finish := inverse*(origin+direction*30)
	var intersection = bounds.intersects_segment(start,finish)
	return INF if intersection == null else (node.to_global(intersection)-origin).length()

func target_at(at: Vector2) -> int:
	var selected := -1
	var nearest := INF
	for i in targets.size():
		var item := targets[i]
		var hit := ray_box(at,item.node,AABB(item.center-item.half,item.half*2))
		if hit < nearest:
			selected = i
			nearest = hit
	return selected

func show_hover(index: int):
	for i in targets.size():
		for part: MeshInstance3D in targets[i].highlight:
			part.material_overlay = outline if i == index else null

func visit_pose(index: int, amount: float):
	var target := targets[index]
	var wall: Node3D = target.node
	var door: Node3D = target.door
	var opening: float = target.door_width
	var entrance := wall.to_global(Vector3(opening*0.5,1.68,0.92))
	var inside := wall.to_global(Vector3(opening*0.5,1.65,-0.67))
	var desk_view := wall.to_global(Vector3(-0.25,1.31,-2.04))
	var transition_point := wall.to_global(Vector3(opening*0.5,1.57,-1.98))
	var first := smoothstep(0.0,0.63,amount)
	var second := smoothstep(0.57,1.0,amount)
	door.position.x = opening*(0.5+smoothstep(0.30,0.71,amount)*0.97)
	camera.position = camera_home.lerp(entrance,first).lerp(inside,second)
	camera.look_at(look_home.lerp(transition_point,first).lerp(desk_view,second))
	camera.fov = lerpf(68,67,amount)


func state_note(index: int) -> String:
	return ["도","도♯","레","레♯","미","파","파♯","솔","솔♯","라","라♯","시"][index]

func key_caption(key: MeshInstance3D, caption: String, z: float, white: bool, scale_factor: float):
	var text := Label3D.new()
	text.text = caption
	text.font_size = 96
	text.pixel_size = scale_factor
	text.outline_size = 0
	text.modulate = Color("#392e29") if white else Color("#f1e1ca")
	text.rotation.x = -PI/2
	text.position = Vector3(0,0.025 if white else 0.032,z)
	key.add_child(text)

func set_up_roll(texture: Texture2D):
	# This rectangular projection follows the instrument axes so the
	# lanes rise straight from the keys in the perpendicular view.
	var low_left := Vector3(-1.292,1.087,0.31)
	var low_right := Vector3(1.292,1.087,0.31)
	var high_left := Vector3(-1.292,1.087,-0.48)
	var high_right := Vector3(1.292,1.087,-0.48)
	var strip := SurfaceTool.new()
	strip.begin(Mesh.PRIMITIVE_TRIANGLES)
	var positions := [low_left,high_left,high_right,low_right]
	var coordinates := [Vector2(0,1),Vector2(0,0),Vector2(1,0),Vector2(1,1)]
	for i in [0,1,2,0,2,3]:
		strip.set_uv(coordinates[i])
		strip.add_vertex(positions[i])
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.albedo_texture = texture
	paint.texture_repeat = false
	paint.no_depth_test = true
	roll_display = MeshInstance3D.new()
	roll_display.mesh = strip.commit()
	roll_display.material_override = paint
	roll_display.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	piano.add_child(roll_display)
	roll_display.hide()

func note_at(at: Vector2) -> int:
	var distance := INF
	var selected := -1
	for i in keys.size():
		var hit := ray_box(at,keys[i],keys[i].mesh.get_aabb())
		if hit < distance:
			selected = i
			distance = hit
	return selected

func set_key_state(index: int, down: bool, unlocked: bool = true):
	var mesh_key := keys[index]
	var black := index in [1,3,6,8,10]
	var basis: StandardMaterial3D = materials["frame" if black else "ivory"]
	var color := Color("#86c7b2") if not black else Color("#947dc9")
	if down or not unlocked:
		var highlight := basis.duplicate() as StandardMaterial3D
		highlight.albedo_color = color if down else basis.albedo_color.darkened(0.40)
		mesh_key.material_override = highlight
	else:
		mesh_key.material_override = basis
	if not unlocked:
		return
	var rest := 1.06 if black else 1.001
	if key_motion.has(index):
		key_motion[index].kill()
	var tween := create_tween()
	tween.tween_property(mesh_key,"position:y",rest-0.020 if down else rest,0.065 if down else 0.13)
	key_motion[index] = tween
	if down:
		voices[index].strike(index)
	else:
		voices[index].damp()
