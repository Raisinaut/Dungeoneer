extends StaticBody2D

@export var MAX_ENEMIES = 0
@export var easy_spawn_time = 1 # (float, 1, 5, 0.1)
@export var hard_spawn_time = 5 # (float, 1, 5, 0.1)
@export var life = 8
@export var enemy_to_spawn: PackedScene = null
@export var spawn_effect: PackedScene = null

@onready var spawnTimer = $SpawnTimer
@onready var sprite = $AnimatedSprite2D
@onready var spawnManager = $SpawnManager
@onready var scene_ysort = get_parent()
@onready var spawnSound = $SpawnSound
@onready var lootTable = $LootTable

const default_anim : String = "Idle"
const SPAWN_DISTANCE = 9


func _ready():
	sprite.play(default_anim)
	randomize()


func set_Enemy_to_Spawn(enemy:PackedScene):
	enemy_to_spawn = enemy


# Creates an enemy instance if under limit
func _on_SpawnTimer_timeout():
	if enemy_to_spawn == null:
		print("No enemy assigned to " + self.name)
		return
		
	var spawned_enemy_count = get_tree().get_nodes_in_group(self.name).size()
	var spawn_loc = spawnManager.get_random_empty_location()
	
	if spawned_enemy_count < MAX_ENEMIES and spawn_loc != null:
		# Instance spawn effect
		var fx = spawn_effect.instantiate()
		fx.global_position = spawn_loc
		scene_ysort.add_child(fx)
		await fx.animation_finished
		
		# Instance enemy
		var enemy_inst = enemy_to_spawn.instantiate()
		adjust_spawn_time(enemy_inst)
		enemy_inst.global_position = spawn_loc
		enemy_inst.add_to_group(self.name)
		scene_ysort.add_child(enemy_inst)
		
		AudioManager.play_stream(spawnSound, 1)
		oneshot_animation("Generate")
		


func oneshot_animation(anim_name : String):
	sprite.play(anim_name)
	await sprite.animation_finished
	sprite.play(default_anim)

func adjust_spawn_time(inst : Node):
	if inst.is_in_group("Slime"):
		spawnTimer.wait_time = easy_spawn_time
	elif inst.is_in_group("Skull"):
		spawnTimer.wait_time = hard_spawn_time


func _on_Hurtbox_incoming_damage(damage):
	print(damage)
	if life > 0:
		life -= damage
		sprite.blink()

	if life <= 0:
		spawnTimer.stop()
		sprite.play("Death")
		await sprite.animation_finished
		# drop item
		var spawn_offset = Vector2(3,7)
		lootTable.drop_item(self.global_position + spawn_offset, scene_ysort)
		self.queue_free()
