## Универсальный оверлей инвентаря (артефакты + просмотр колоды с модификаторами).
## Открывается поверх любой сцены через DataManager.toggle_inventory().
class_name UniversalInventory
extends CanvasLayer

@onready var close_btn: Button = $RootControl/MarginContainer/VBoxContainer/Header/CloseButton
@onready var artifacts_grid: GridContainer = $RootControl/MarginContainer/VBoxContainer/ArtifactsGrid
@onready var art_title_label: Label = $RootControl/MarginContainer/VBoxContainer/ArtInfoBox/VBoxContainer/ArtTitleLabel
@onready var art_desc_label: Label = $RootControl/MarginContainer/VBoxContainer/ArtInfoBox/VBoxContainer/ArtDescLabel
@onready var mode_btn: Button = $RootControl/MarginContainer/VBoxContainer/DeckHeader/ModeButton
@onready var cards_grid: GridContainer = $RootControl/MarginContainer/VBoxContainer/ScrollContainer/CardsGrid

const CARD_SCENE: PackedScene = preload(FilePath.CARD_SCENE)

var is_attack_preview: bool = true
var spawned_cards: Array[Card] = []


func _ready() -> void:
	close_btn.pressed.connect(_on_close_pressed)
	mode_btn.pressed.connect(_on_toggle_mode_pressed)
	
	_populate_artifacts()
	_populate_deck()
	
	# Плавное появление окна
	var root_ctrl: Control = $RootControl
	root_ctrl.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(root_ctrl, "modulate:a", 1.0, 0.2)


# --- 1. ОТРИСОВКА АРТЕФАКТОВ ---
func _populate_artifacts() -> void:
	for child in artifacts_grid.get_children():
		child.queue_free()
		
	if DataManager.player_artifacts.is_empty():
		art_title_label.text = "Нет артефактов"
		art_desc_label.text = "Побеждайте врагов и открывайте сундуки, чтобы найти реликвии."
		return
		
	for i in range(DataManager.player_artifacts.size()):
		var art: ArtifactBase = DataManager.player_artifacts[i]
		var icon_btn := Button.new()
		icon_btn.custom_minimum_size = Vector2(48, 48)
		icon_btn.expand_icon = true
		icon_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if art.icon:
			icon_btn.icon = art.icon
		else:
			icon_btn.text = art.title.left(2)
			
		icon_btn.pressed.connect(_on_artifact_clicked.bind(art))
		artifacts_grid.add_child(icon_btn)
		
		# По умолчанию показываем описание первого артефакта
		if i == 0:
			_on_artifact_clicked(art)


func _on_artifact_clicked(art: ArtifactBase) -> void:
	art_title_label.text = art.title
	art_desc_label.text = art.description


# --- 2. ОТРИСОВКА КОЛОДЫ С МОДИФИКАТОРАМИ ---
func _populate_deck() -> void:
	spawned_cards.clear()
	for child in cards_grid.get_children():
		child.queue_free()
		
	# Учитываем текущий уровень игрока (как в CardManager)
	var lvl_mult: float = pow(BalanceConfig.PLAYER_ATK_PER_LVL_MULT, max(0, DataManager.current_player_level - 1))
	
	for data in DataManager.active_deck_data:
		var card: Card = CARD_SCENE.instantiate()
		card.set_meta("is_preview_only", true) # Помечаем, что карту нельзя разыграть или перетащить
		card.element = data["element"]
		
		if card.element == GlobalTools.ElementType.Life:
			card.power = data["power"]
		else:
			card.power = roundi(data["power"] * lvl_mult)
			
		cards_grid.add_child(card)
		spawned_cards.append(card)
		
	_refresh_cards_preview()


func _refresh_cards_preview() -> void:
	mode_btn.text = "Режим: Атака" if is_attack_preview else "Режим: Защита"
	
	# Если инвентарь открыт прямо во время боя — учитываем даже активный дебафф проклятия!
	var current_debuff: float = 0.0
	var current_scene = get_tree().current_scene
	if current_scene is Battle:
		current_debuff = current_scene.active_curse_debuff
		
	for card in spawned_cards:
		if is_instance_valid(card):
			card.update_modified_power(is_attack_preview, current_debuff)


func _on_toggle_mode_pressed() -> void:
	is_attack_preview = not is_attack_preview
	_refresh_cards_preview()


func _on_close_pressed() -> void:
	DataManager.toggle_inventory()
