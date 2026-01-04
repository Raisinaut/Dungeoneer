extends CharacterBody2D

@export var speed = 60
@export var piercing = false

@onready var moveTimer = $MoveTimer
@onready var sprite = $Sprite2D
@onready var hitBox = $HitBox
@onready var obstacleDetection = $ObstacleDetection
@onready var glanceSound = $GlanceSound
@onready var visibility_notifier = $Sprite2D/VisibleOnScreenNotifier2D


func _ready() -> void:
	visibility_notifier.screen_exited.connect(_on_visibility_notifier_viewport_exited)

func _physics_process(_delta):
	if not test_move(transform, velocity):
			global_position += velocity
			tick()


func tick():
	moveTimer.start(1.0 / speed)
	set_physics_process(false)
	await moveTimer.timeout
	set_physics_process(true)

func throw(direction : Vector2):
	velocity = direction
	var angle = velocity.angle()
	sprite.rotation = angle
	hitBox.rotation = angle
	obstacleDetection.rotation = angle


# Delete when offscreen
func _on_visibility_notifier_viewport_exited():
	queue_free()

# Delete when colliding with enemies
func _on_HitBox_area_entered(_area):
	if piercing == false:
		queue_free()

# Delete when colliding with impassables
func _on_ObstacleDetection_body_entered(body):
	if body.is_in_group("Spawner"):
		return
	hitBox.deactivate()
	AudioManager.play_stream(glanceSound)
	await AudioManager.audio_finished
	queue_free()
