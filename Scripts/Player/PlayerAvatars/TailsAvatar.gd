## The PlayerAvatar class contains the specific attributes of your character.
## For now this just contains the specific attributes and collision boxes for the character,
## but with future refactoring this could include things like input mappings and per state
## character code.
extends PlayerAvatar


# Parent player
@onready var parent: PlayerChar = get_parent()
# Tails' tails
@onready var tails: Sprite2D = $Sprite2D/Tails
# The animator for the tails
@onready var tails_animator: AnimationPlayer = $Sprite2D/Tails/TailsAnimator

# This one is for rotating his tails
var do_rotate: bool


# All attributes for this base class are used by Tails
func get_hitbox(hitbox_type: PlayerChar.HITBOXES):
	return hitboxes[hitbox_type]
	
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	normal_sprite = preload("res://Graphics/Players/Tails.png")
	super_sprite = null
	
	hitboxes = [
		Vector2(9,15)*2,  # NORMAL
		Vector2(7,14)*2,  # ROLL
		Vector2(9,9.5)*2, # CROUCH
		Vector2(10,10)*2, # GLIDE
		Vector2(16,14)*2  # HORIZONTAL
	]

func tails_jump_fly_callback(_state: PlayerState, player: PlayerChar, _delta: float):
	# If Tails is moving upwards faster than the release jump speed, he can't start flying.
	# This prevents an overpowered flight.
	if player.movement.y < -player.get_physics().release_jump * 60:
		return true
	
	if player.any_action_pressed():
		player.set_state(PlayerChar.STATES.FLY)
	
	return true


## Tails is kinda boring, just has flight.
func register_state_modifications(player: PlayerChar):
	var jump_state = player.get_state_object(PlayerChar.STATES.JUMP)
	jump_state.register_process_supplement(tails_jump_fly_callback)


func _process(_delta: float) -> void:
	if do_rotate:
		if not parent:
			return
		if parent.ground:
			if Global.smoothRotation:
				tails.global_rotation = parent.angle - parent.gravityAngle
			else:
				tails.global_rotation = snappedf(parent.angle, deg_to_rad(45.0)) - parent.gravityAngle
			if parent.movement.x != 0.0:
				tails.scale = Vector2(signf(parent.movement.x), 1.0)
		else:
			if Global.smoothRotation:
				tails.global_rotation = parent.movement.angle() - parent.gravityAngle
			else:
				tails.global_rotation = snappedf(parent.movement.angle(), deg_to_rad(45.0)) - parent.gravityAngle
			tails.scale = Vector2(1.0, 1.0 - (float(rad_to_deg(rotation) > 90.0 and rad_to_deg(rotation) < 270.0) * 2.0))
	else:
		tails.rotation = 0.0
		tails.scale = Vector2(1.0 - (float($Sprite2D.flip_h) * 2.0), 1.0)


func _on_player_animation_animation_started(anim_name: StringName) -> void:
	if tails_animator == null:
		return
	match(anim_name):
		&"idle", &"idle1", &"crouch", &"lookUp":
			tails_animator.speed_scale = 1
			tails_animator.play(&"default")
			tails_animator.advance(0)
			do_rotate = false
		&"spinDash", &"push", &"skid", &"edge1", &"edge2", &"edge3":
			tails_animator.speed_scale = 0.5
			tails_animator.play(&"spinDash")
			tails_animator.advance(0)
			do_rotate = false
		&"roll":
			tails_animator.speed_scale = 1
			tails_animator.play(&"roll")
			tails_animator.advance(0)
			do_rotate = true
		&"fly", &"flyCarry", &"flyCarryUP":
			tails_animator.speed_scale = 1
			tails_animator.play(&"fly")
			tails_animator.advance(0)
			do_rotate = false
		&"tired":
			tails_animator.speed_scale = 0.2
			tails_animator.play(&"fly")
			tails_animator.advance(0)
			do_rotate = false
		&"hang":
			tails_animator.speed_scale = 0.5
			tails_animator.play(&"hang")
			tails_animator.advance(0)
			do_rotate = false
		&"RESET":
			do_rotate = false
		_:
			tails_animator.play(&"stop")
			tails_animator.advance(0)
			do_rotate = false
