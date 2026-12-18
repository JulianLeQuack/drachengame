class_name Axe
extends Node3D
## Ein Werkzeug pro Spieler. Treffer werden nur im Physikschritt ausgewertet.

enum State { HELD, SWING, FLIGHT, REST }
const REACH := 1.6
const RANGE := 30.0
const STEP := 0.4
const COOLDOWN := 0.6

var state := State.HELD
var elapsed := 0.0
var cooldown := 0.0
var velocity := Vector3.ZERO
var player: Player
var hand := Node3D.new()
var blade := MeshInstance3D.new()
var _start := Vector3.ZERO
var _hit := false
var _launch := false


func setup(owner_player: Player) -> void:
	player = owner_player
	name = "Tool"
	player.add_child(self)
	hand.name = "HandR"
	add_child(hand)
	blade.name = "Axe"
	hand.add_child(blade)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	WorldBuilder.detail(st, Vector3(0, 0.12, 0), Vector3(0.055, 0.72, 0.055), Color("995327"))
	WorldBuilder.detail(st, Vector3(0, 0.39, 0.045), Vector3(0.1, 0.14, 0.24), Color("384559"))
	WorldBuilder.detail(st, Vector3(0, 0.39, 0.18), Vector3(0.048, 0.21, 0.06), Color("d4e1e6"))
	blade.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	blade.material_override = mat
	player.touch.strike.connect(strike)
	player.touch.toss.connect(toss)
	_pose()


func _pose() -> void:
	rotation.y = player.visual.rotation.y
	hand.position = Vector3(-0.54, 0.83 + player.visual.position.y, 0.06)
	hand.rotation = Vector3(-0.25, -0.6, 0.44)
	if state == State.SWING:
		var arc := sin(PI * elapsed / STEP)
		hand.position += Vector3(0.32, 0.22, 0.64) * arc
		hand.rotation = hand.rotation.lerp(Vector3(1.38, 0, 0), arc)


func strike() -> void:
	if state != State.HELD or cooldown > 0.00001 or _launch:
		return
	state = State.SWING
	elapsed = 0
	cooldown = COOLDOWN
	_hit = false


func toss() -> void:
	if state == State.HELD:
		_launch = true


func _ray(a: Vector3, b: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(a, b, 1)
	query.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(query)


func _mark(contact: Dictionary) -> void:
	if contact.collider.has_method("register_hit"):
		contact.collider.register_hit()


func _physics_process(delta: float) -> void:
	cooldown = maxf(0, cooldown - delta)
	_pose()
	var origin := player.global_position + Vector3.UP
	if _launch:
		_launch = false
		# Start innerhalb der Kapsel, auch wenn die Hand eine Wand berührt.
		_start = origin
		blade.reparent(self)
		blade.top_level = true
		blade.global_position = origin
		velocity = -player.pivot.global_basis.z * 18.0
		state = State.FLIGHT
		return
	match state:
		State.SWING:
			elapsed += delta
			if elapsed >= STEP - 0.00001:
				state = State.HELD
				_pose()
			elif elapsed >= 0.099999 and elapsed < 0.299999 and not _hit:
				var contact := _ray(origin, origin + global_basis.z * REACH)
				if not contact.is_empty():
					_mark(contact)
					_hit = true
		State.FLIGHT:
			_fly(delta)
		State.REST:
			if (
				origin.distance_to(blade.global_position) <= 1.5
				and _ray(origin, blade.global_position).is_empty()
			):
				_recover()
	if state in [State.FLIGHT, State.REST]:
		var pos := blade.global_position
		if pos.y < -10 or maxf(absf(pos.x), absf(pos.z)) > WorldBuilder.YARD_HALF:
			_recover()


func _fly(delta: float) -> void:
	var pos := blade.global_position
	var next := pos + velocity * delta + Vector3.DOWN * 4.905 * delta * delta
	velocity.y -= 9.81 * delta
	var offset := (next - _start) * Vector3(1, 0, 1)
	var limited := offset.length() >= RANGE
	if limited:
		next = Vector3(_start.x, next.y, _start.z) + offset.limit_length(RANGE)
	var contact := _ray(pos, next)
	blade.rotate_object_local(Vector3.RIGHT, delta * 14)
	if not contact.is_empty():
		_mark(contact)
		next = contact.position
		blade.global_basis = (
			Basis.looking_at(
				Vector3.UP if absf(contact.normal.y) < 0.9 else Vector3.FORWARD, contact.normal
			)
			if contact.normal.length_squared() > 0.5
			else Basis.IDENTITY
		)
		next += contact.normal * 0.052
		if next.y > 2.25 and absf(contact.normal.y) < 0.1:
			# Ein zu hoher Wandtreffer fällt in Reichweite hinunter.
			velocity = Vector3.DOWN
			blade.global_position = next
			return
		state = State.REST
	elif limited:
		velocity = Vector3.DOWN * absf(velocity.y)
	blade.global_position = next


func _recover() -> void:
	blade.top_level = false
	blade.reparent(hand, false)
	blade.transform = Transform3D.IDENTITY
	state = State.HELD
