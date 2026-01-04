extends CharacterBody2D

@onready var frog = get_node("AnimationPlayer")
@onready var frogAnime = get_node("AnimationFrog")
@onready var player = get_node("../../Player/Player")
var chase = false
const SPEED = 100

func _ready() -> void:
	frog.play("Idle")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if chase == true:
		if frogAnime.animation != "Death":
			frog.play("Jump")
			var direction = (player.position - self.position).normalized()
			if direction.x > 0:
				get_node("AnimationFrog").flip_h = true
			else:
				get_node("AnimationFrog").flip_h = false
		
			velocity.x = direction.x * SPEED
			
	else:
		if frogAnime.animation != "Death":
			frog.play("Idle")
			velocity.x = 0
		
	move_and_slide()

func _on_player_detection_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		chase = true


func _on_player_detection_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		chase = false


func _on_player_death_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		death()


func _on_player_collision_body_entered(body: Node2D) -> void:
	print(player.health)
	if body.name == "Player":
		player.health -= 2
		death()
		
func death() -> void:
	Game.gold += 5
	Utils.saveGame()
	chase = false
	frogAnime.play("Death")
	await frogAnime.animation_finished
	self.queue_free()
