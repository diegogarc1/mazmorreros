class_name RewardPanel
extends Control
## Los premios, uno debajo de otro, en una tarjeta que hay que cerrar.

var _title: Label
var _list: VBoxContainer
var _card: PanelContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.01, 0.06, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_card = PanelContainer.new()
	_card.custom_minimum_size.x = 600
	_card.add_theme_stylebox_override("panel", UI.box(UI.CARD, UI.AMBER, 6, 28, 22))
	center.add_child(_card)
	var content := UI.column(18)
	_card.add_child(content)
	_title = UI.title("", 44, UI.AMBER)
	content.add_child(_title)
	_list = UI.column(12)
	content.add_child(_list)
	content.add_child(UI.button("¡Genial!", close, "Primary"))
	hide()


## lines: [icono u objeto, texto, color]. Si ya hay premios a la vista, se añaden a la lista.
func add(title: String, lines: Array, sound := "premio") -> void:
	var opening := not visible
	if opening:
		UI.clear(_list)
		_title.text = title
	for line in lines:
		_list.add_child(UI.row([UI.item_icon(line[0], 84) if line[0] is Dictionary else UI.icon(line[0], 44, line[2]), UI.label(line[1], 27, UI.CREAM, HORIZONTAL_ALIGNMENT_LEFT)], 16))
	Sound.play(sound)
	if opening:
		show()
		_card.modulate.a = 0.0
		await get_tree().process_frame
		_card.pivot_offset = _card.size / 2
		var tween := _card.create_tween().set_parallel()
		tween.tween_property(_card, "modulate:a", 1.0, 0.12)
		tween.tween_property(_card, "scale", Vector2.ONE, 0.35).from(Vector2.ONE * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close() -> void:
	hide()
