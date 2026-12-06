## Окно выбора 1 из 3 артефактов или трейтов при повышении уровня игрока.
class_name LevelUpPopup
extends Control

## Вызывается, когда игрок выбрал награду и окно готово закрыться.
signal choice_made

@onready var dim_background: ColorRect = $ColorRect
@onready var main_vbox: VBoxContainer = $ChoicesContainer
@onready var title_label: Label = $ChoicesContainer/Label

var current_choices: Array[ArtifactBase] = []
var card_nodes: Array[PanelContainer] = []
var is_closing: bool = false


func _ready() -> void:
	current_choices = DataManager.get_random_artifact_choices(3)
	
	if current_choices.is_empty():
		DataManager.pending_level_ups = 0
		choice_made.emit()
		queue_free()
		return
		
	_setup_cards()
	_play_appear_animation()


func _setup_cards() -> void:
	card_nodes.clear()
	# Собираем только узлы PanelContainer (пропуская заголовок Label)
	for child in main_vbox.get_children():
		if child is PanelContainer:
			card_nodes.append(child)
			
	for i in range(card_nodes.size()):
		var card_panel: PanelContainer = card_nodes[i]
		if i < current_choices.size():
			var art: ArtifactBase = current_choices[i]
			card_panel.visible = true
			
			var icon_rect: TextureRect = card_panel.get_node_or_null("HBoxContainer/IconRect")
			var name_lbl: Label = card_panel.get_node_or_null("HBoxContainer/VBoxContainer/TitleLabel")
			var desc_lbl: Label = card_panel.get_node_or_null("HBoxContainer/VBoxContainer/DescriptionLabel")
			var click_btn: Button = card_panel.get_node_or_null("ClickButton")
			
			if name_lbl: name_lbl.text = art.title
			if desc_lbl: desc_lbl.text = art.description
			if icon_rect:
				icon_rect.visible = (art.icon != null)
				icon_rect.texture = art.icon
				
			if click_btn:
				click_btn.pressed.connect(_on_choice_selected.bind(art, card_panel))
		else:
			card_panel.visible = false


# --- ПЛАВНАЯ АНИМАЦИЯ ПОЯВЛЕНИЯ ОКНА И КАРТОЧЕК ---
func _play_appear_animation() -> void:
	# 1. Скрываем элементы перед началом анимации
	var target_bg_alpha = dim_background.color.a
	dim_background.color.a = 0.0
	title_label.modulate.a = 0.0
	
	for card in card_nodes:
		if card.visible:
			card.modulate.a = 0.0
			
	# Ждем 1 кадр, чтобы VBoxContainer успел расставить карточки по своим координатам
	await get_tree().process_frame
	
	# 2. Плавно затемняем фон и проявляем заголовок
	var bg_tween = create_tween().set_parallel(true)
	bg_tween.tween_property(dim_background, "color:a", target_bg_alpha, 0.25)
	bg_tween.tween_property(title_label, "modulate:a", 1.0, 0.3)
	
	# 3. Карточки по очереди выезжают снизу вверх с эффектом пружины (Stagger)
	var delay: float = 0.08
	for card in card_nodes:
		if not card.visible:
			continue
		var final_y = card.position.y
		card.position.y += 45.0 # Сдвигаем вниз перед выездом
		card.pivot_offset = card.size / 2.0
		
		var card_tween = create_tween().set_parallel(true)
		card_tween.tween_interval(delay)
		card_tween.chain().tween_property(card, "position:y", final_y, 0.35)\
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		card_tween.parallel().tween_property(card, "modulate:a", 1.0, 0.25)
		
		delay += 0.1 # Каждая следующая карточка стартует на 0.1 сек позже


# --- АНИМАЦИЯ ВЫБОРА КАРТОЧКИ И ЗАКРЫТИЯ ОКНА ---
func _on_choice_selected(chosen_artifact: ArtifactBase, selected_card: PanelContainer) -> void:
	if is_closing:
		return
	is_closing = true
	
	DataManager.player_artifacts.append(chosen_artifact)
	DataManager.pending_level_ups = max(0, DataManager.pending_level_ups - 1)
	
	# Выбранная карточка слегка увеличивается и вспыхивает, остальные растворяются
	var out_tween = create_tween().set_parallel(true)
	selected_card.pivot_offset = selected_card.size / 2.0
	out_tween.tween_property(selected_card, "scale", Vector2(1.06, 1.06), 0.15)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	for card in card_nodes:
		if card != selected_card and card.visible:
			out_tween.tween_property(card, "modulate:a", 0.0, 0.15)
			
	out_tween.chain().tween_property(self, "modulate:a", 0.0, 0.2)
	await out_tween.finished
	
	choice_made.emit()
	queue_free()
