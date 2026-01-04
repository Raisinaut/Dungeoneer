extends CharacterBody2D

@onready var detection = $Detection
@onready var sprite = $AnimatedSprite2D
@onready var moveTimer = $MoveTimer
@onready var lootTable = $LootTable
@onready var ySort = get_parent()

@export var life = 2 # (float, 2, 10, 1)
@export var move_speed = 4 # (float, 0, 30, 0.5)

var target = null

enum {
	WANDER,
	CHASE,
	DEAD
}
var state = -1


func _physics_process(_delta):
	match (state):
		WANDER:
			velocity = Vector2.ZERO
		CHASE:
			var to_target = global_position.direction_to(target.global_position)
			velocity = to_target.round()
		DEAD:
			$Hitbox.deactivate()
			$Hurtbox.deactivate_collision()
			velocity = Vector2.ZERO
			sprite.play("Death")
			await sprite.animation_finished
			self.queue_free()
	
	if not test_move(transform, velocity):
		position += velocity
		tick()
		
	update_animation()

func tick():
	moveTimer.start(1.0 / move_speed)
	set_physics_process(false)
	await moveTimer.timeout
	set_physics_process(true)

func update_animation():
	if velocity != Vector2.ZERO:
		sprite.play("Move")
		update_flip_h()
	else:
		sprite.play("Idle")

func update_flip_h():
	if velocity.x < 0:
		sprite.flip_h = true
	elif velocity.x > 0:
		sprite.flip_h = false


################
# SIGNALS
################
func _on_Detection_body_entered(body):
	if body.name == "Player":
		# Follow Player
		target = body
		state = CHASE

func _on_Detection_body_exited(body):
	if body.name == "Player":
		# Stop following player
		state = WANDER
		target = null

func _on_Hurtbox_incoming_damage(damage):
	if life > 0:
		life -= damage
		sprite.blink()
	if life <= 0:
		state = DEAD

func _on_Slime_tree_exiting():
	# Drop item right before freeing
	if life <= 0:
		lootTable.drop_item(global_position, ySort)
