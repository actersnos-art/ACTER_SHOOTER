extends CanvasLayer

var score := 0
var remaining := 4

func _ready() -> void:
    add_to_group("hud")
    _refresh()

func set_score(value: int) -> void:
    score = value
    _refresh()

func target_removed() -> void:
    remaining = max(0, remaining - 1)
    _refresh()

func _refresh() -> void:
    if has_node("Panel/Score"):
        $Panel/Score.text = "SCORE  %d" % score
        $Panel/Targets.text = "TARGETS  %d" % remaining
