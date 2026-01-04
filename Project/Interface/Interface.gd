extends CanvasLayer

signal game_over
signal reset

@onready var gameOverOverlay = %GameOverOverlay
@onready var score = %Score
@onready var scoreTimer = %ScoreTimer
@onready var borderUI = %BorderUI
@onready var resetButton = %ResetButton
@onready var quitButton = %QuitButton

var score_count : int = 0
var score_step : int = 1

func _ready():
	hide_game_over()

func _on_BorderUI_game_over():
	show_game_over()
	emit_signal("game_over")

func tally_score():
	resetButton.visible = false
	quitButton.visible = false
	
	score_count = 0
	score.text = str(score_count)
	score.show()
	score_step = max(1,(PlayerStats.score / 100))
	scoreTimer.one_shot = false
	scoreTimer.start(0.001)


func show_game_over():
	get_tree().set_pause(true)
	borderUI.hide()
	gameOverOverlay.show()
	PlayerStats.update_high_score()
	tally_score()
#	print(PlayerStats.score)
	emit_signal("game_over")

func hide_game_over():
	gameOverOverlay.hide()
	PlayerStats.reset_values()
	borderUI.show()


func _on_ScoreTimer_timeout():
	if !scoreTimer.one_shot:
		if score_count < PlayerStats.score:
			score_count += score_step
			score.text = str(score_count)
		else:
			score.text = str(PlayerStats.score)
			scoreTimer.one_shot = true
			scoreTimer.start(1)
	else:
		resetButton.visible = true
		quitButton.visible = true
		quitButton.grab_focus()
		scoreTimer.stop()



func _on_QuitButton_pressed():
	get_tree().set_pause(false)
	hide_game_over()
	GameManager.goto_scene("Title")

func _on_ResetButton_pressed():
	get_tree().set_pause(false)
	hide_game_over()
	emit_signal("reset")
