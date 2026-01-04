extends CharacterBody2D

@export var move_speed: int = 30
@export var attack_speed = 2 # (float, 1, 3, 0.2)
@export var bomb_speed = 1 # (float, 1, 3, 0.2)

@export var knife_scene: PackedScene
@export var bomb_scene: PackedScene = null

@onready var ySort = get_parent()
@onready var sprite = $Sprite2D
@onready var animationPlayer = $AnimationPlayer
@onready var moveTimer = $MoveTimer
@onready var attackTimer = $AttackTimer
@onready var bombTimer = $BombTimer
@onready var hurtbox = $Hurtbox
@onready var collision_shape = $CollisionShape2D
@onready var overlay = $Overlay

@onready var deathMusic = $DeathMusic
@onready var pickupSFX = $PickupSFX
@onready var dropSFX = $DropSFX

var health = 5
var stats = PlayerStats # modify starting health here
var audioManager = AudioManager
var input_vector := Vector2.ZERO
var facing := Vector2(1,0)

enum {
	ALIVE,
	DEAD
}
var state = -1


func _ready():
	stats.connect("no_health", Callable(self, "health_depleted"))
	spawn()
	GameManager.player = self


func _process(_delta):
	match (state):
		ALIVE:
			# Tell compass which way to point
			stats.update_stairs_distance(self.global_position)
			# Read input values
			if Input.is_action_pressed("attack") and attackTimer.time_left == 0:
				throw_knife()
			if Input.is_action_pressed("bomb") and bombTimer.time_left == 0 and stats.bombs > 0:
				place_bomb()
			
			input_vector.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
			input_vector.y = Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
			input_vector = input_vector.normalized()
			
			if input_vector:
				favor_x_facing()
				update_flip_h()
				animationPlayer.play("Run")
				# Move player
				if not test_move(transform, facing):
					global_position += facing
			else:
				animationPlayer.play("Idle")
			tick()
		DEAD:
			hurtbox.deactivate_collision()
			collision_shape.disabled = true


# Locks facing to cardinal directions
func favor_x_facing():
	facing = input_vector.round()
	# Use only horizontal input on diagonals
	if facing.x and facing.y:
		facing.y = 0

func update_flip_h():
	if facing.x < 0:
		sprite.flip_h = true
	elif facing.x > 0:
		sprite.flip_h = false

func tick():
	moveTimer.start(1.0 / move_speed)
	set_process(false)
	await moveTimer.timeout
	set_process(true)

func throw_knife():
	#instance knife
	var knife_inst = knife_scene.instantiate()
	#spawn at player position
	knife_inst.global_position = $AttackPosition.global_position
	ySort.add_child(knife_inst)
	knife_inst.throw(facing)
	attackTimer.start(1.0 / attack_speed)

func place_bomb():
	audioManager.play_stream(dropSFX)
	stats.bombs -= 1
	var bomb_inst = bomb_scene.instantiate()
	bomb_inst.global_position = self.global_position + (facing.normalized() * 4) # spawn bomb away from character
	bomb_inst.active = true # ensures player cannot pick up after placing
	ySort.call_deferred("add_child", bomb_inst)
	bombTimer.start(1.0 / bomb_speed)

func health_depleted():
	# Vibrate on mobile
	if OS.get_name() == "Android" or OS.get_name() == "iOS":
		Input.vibrate_handheld(1200)
		
	audioManager.play_stream(deathMusic, 4)
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 10
	state = DEAD
	animationPlayer.play("Death")
	overlay.show()

func spawn():
	overlay.hide()
	z_index = 1
	process_mode = Node.PROCESS_MODE_INHERIT
	hurtbox.activate_collision()
	collision_shape.disabled = false
	state = ALIVE



##############
# Signals
##############
func _on_Hurtbox_incoming_damage(damage):
	if health > 0:
		# Vibrate on mobile
		if OS.get_name() == "Android" or OS.get_name() == "iOS":
			Input.vibrate_handheld(80)
		
		stats.health -= damage
		sprite.flash_for(hurtbox.invincibility_duration)


func _on_ItemPickup_area_entered(area):
	if area.is_in_group("Item"):
		match (area.type):
			"Health":
				stats.health += 1
				pickupSFX.set_pickup_stream(area.type)
				audioManager.play_stream(pickupSFX)
				area.queue_free()
			"Bomb":
				if not area.active:
					stats.bombs += 1
					pickupSFX.set_pickup_stream(area.type)
					audioManager.play_stream(pickupSFX)
					area.queue_free()
			"Coin":
				stats.coins += stats.coin_value * max(1, int(stats.level / 2))
				pickupSFX.set_pickup_stream(area.type)
				audioManager.play_stream(pickupSFX)
				area.queue_free()
