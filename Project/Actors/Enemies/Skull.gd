extends CharacterBody2D

@export var life = 4 # (float, 2, 10, 2)
@export var move_speed = 2 # (float, 0, 30, 0.5)
@export var charge_speed = 30 # (float, 10, 60, 2)

@onready var detection = $Detection
@onready var sprite = $AnimatedSprite2D
@onready var moveTimer = $MoveTimer
@onready var chargeTimer = $ChargeTimer
@onready var followTimer = $FollowTimer
@onready var waitTimer = $WaitTimer
@onready var lootTable = $LootTable
@onready var ySort = get_parent()

@onready var tick_rate = move_speed

var target = null
var charge_position = Vector2.ZERO

enum {
	WANDER,
	CHASE,
	CHARGE,
	REST,
	DEAD
}
var state = -1


func _physics_process(_delta):
	match (state):
		WANDER:
			velocity = Vector2.ZERO
		CHASE:
			# Follow player
			var to_target = global_position.direction_to(target.global_position)
			velocity = to_target.round()
		CHARGE:
			# move in a stright line at the player's last position
			velocity = global_position.direction_to(charge_position).round()
		REST:
			# stop moving
			velocity = Vector2.ZERO
		DEAD:
			followTimer.stop()
			chargeTimer.stop()
			waitTimer.stop()
			$Hitbox.deactivate()
			$Hurtbox.deactivate_collision()
			velocity = Vector2.ZERO
			sprite.play("Death")
			await sprite.animation_finished
			self.queue_free()
	
	if not test_move(transform, velocity):
		global_position += velocity
		tick()
		
	update_animation()


func tick():
	moveTimer.start(1.0 / tick_rate)
	set_physics_process(false)
	await moveTimer.timeout
	set_physics_process(true)

func update_animation():
	if velocity != Vector2.ZERO:
		sprite.speed_scale = 1.0
	else:
		sprite.speed_scale = 1.0
		



################
# Detection
################
func _on_Detection_body_entered(body):
	if body.name == "Player":
		# Start following player
		followTimer.start()
		target = body
		state = CHASE

func _on_Detection_body_exited(body):
	if body.name == "Player":
		# Stop following player
		followTimer.stop()
		state = WANDER
		target = null
		sprite.play("Follow")

func _on_Hurtbox_incoming_damage(damage):
	if life > 0:
		life -= damage
		sprite.blink()
	if life <= 0:
		state = DEAD

func _on_Skull_tree_exiting():
	if life <= 0:
		lootTable.drop_item(self.global_position, ySort)


################
# Timers
################
# Trigger telegraph
func _on_FollowTimer_timeout():
	if target == null or life <= 0:
		return
	sprite.play("Attack")
	charge_position = target.global_position
	waitTimer.start()
	state = REST

# Trigger charge
func _on_WaitTimer_timeout():
	if life <= 0:
		return
	tick_rate = charge_speed
	chargeTimer.start()
	state = CHARGE

# Trigger Follow
func _on_ChargeTimer_timeout():
	if target == null or life <= 0:
		return
	# Start follow behavior
	sprite.play("Follow")
	tick_rate = move_speed
	followTimer.start()
	state = CHASE
