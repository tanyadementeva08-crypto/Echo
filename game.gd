extends Control

const STORY_PATH := "res://data/story.json"
var story: Dictionary = {}
var current_node := "start"
var flags: Dictionary = {}
var affection := 0
var history: Array[String] = []
var auto_mode := false
var dialogue_box: RichTextLabel
var speaker_label: Label
var chapter_label: Label
var scene_label: Label
var choices_box: VBoxContainer
var status_label: Label
var root_layout: VBoxContainer
var continue_button: Button

func _ready() -> void:
    _load_story()
    _show_main_menu()

func _clear() -> void:
    for child in get_children():
        child.queue_free()

func _style_button(button: Button, tall := false) -> void:
    button.custom_minimum_size = Vector2(0, 62 if tall else 50)
    button.add_theme_font_size_override("font_size", 20)
    button.add_theme_color_override("font_color", Color(0.94, 0.91, 1.0))
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.12, 0.10, 0.22, 0.96)
    normal.border_color = Color(0.55, 0.42, 0.82, 0.9)
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(12)
    button.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate()
    hover.bg_color = Color(0.22, 0.15, 0.34, 1)
    button.add_theme_stylebox_override("hover", hover)

func _make_base(title_text: String) -> VBoxContainer:
    _clear()
    var bg := ColorRect.new()
    bg.color = Color(0.025, 0.03, 0.075, 1)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 30)
    margin.add_theme_constant_override("margin_right", 30)
    margin.add_theme_constant_override("margin_top", 38)
    margin.add_theme_constant_override("margin_bottom", 38)
    add_child(margin)
    root_layout = VBoxContainer.new()
    root_layout.add_theme_constant_override("separation", 16)
    margin.add_child(root_layout)
    var title := Label.new()
    title.text = title_text
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    title.add_theme_color_override("font_color", Color(0.88, 0.75, 1))
    root_layout.add_child(title)
    return root_layout

func _add_button(parent: VBoxContainer, text: String, action: Callable) -> Button:
    var b := Button.new()
    b.text = text
    _style_button(b, true)
    b.pressed.connect(action)
    parent.add_child(b)
    return b

func _show_main_menu() -> void:
    var layout := _make_base("ЭХО ЗА ГРАНЬЮ")
    var subtitle := Label.new()
    subtitle.text = "История, которая помнит тебя"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_color_override("font_color", Color(0.62, 0.64, 0.82))
    layout.add_child(subtitle)
    var gap := Control.new()
    gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(gap)
    _add_button(layout, "Новая игра", _new_game)
    _add_button(layout, "Продолжить", _continue_game)
    _add_button(layout, "Слоты сохранений", _show_saves)
    _add_button(layout, "Журнал воспоминаний", _show_journal)
    _add_button(layout, "Настройки", _show_settings)
    var foot := Label.new()
    foot.text = "Глава 1–2 • Демоверсия"
    foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    foot.add_theme_color_override("font_color", Color(0.48, 0.5, 0.68))
    layout.add_child(foot)

func _new_game() -> void:
    current_node = "start"
    flags = {}
    affection = 0
    history.clear()
    _show_node(current_node)

func _load_story() -> void:
    if FileAccess.file_exists(STORY_PATH):
        var parsed = JSON.parse_string(FileAccess.get_file_as_string(STORY_PATH))
        if parsed is Dictionary:
            story = parsed

func _show_node(node_id: String) -> void:
    if not story.has(node_id):
        _show_main_menu()
        return
    current_node = node_id
    if history.is_empty() or history[history.size() - 1] != node_id:
        history.append(node_id)
    var node: Dictionary = story[node_id]
    var layout := _make_base(node.get("chapter", "ЭХО ЗА ГРАНЬЮ"))
    scene_label = Label.new()
    scene_label.text = node.get("scene", "")
    scene_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    scene_label.add_theme_color_override("font_color", Color(0.62, 0.68, 0.9))
    layout.add_child(scene_label)
    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(spacer)
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(0, 330)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.07, 0.065, 0.14, 0.98)
    style.border_color = Color(0.43, 0.32, 0.67)
    style.set_border_width_all(2)
    style.set_corner_radius_all(16)
    panel.add_theme_stylebox_override("panel", style)
    layout.add_child(panel)
    var inner := VBoxContainer.new()
    inner.add_theme_constant_override("separation", 12)
    panel.add_child(inner)
    speaker_label = Label.new()
    speaker_label.text = node.get("speaker", "")
    speaker_label.add_theme_font_size_override("font_size", 22)
    speaker_label.add_theme_color_override("font_color", Color(0.9, 0.68, 0.9))
    inner.add_child(speaker_label)
    dialogue_box = RichTextLabel.new()
    dialogue_box.bbcode_enabled = true
    dialogue_box.fit_content = true
    dialogue_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
    dialogue_box.add_theme_font_size_override("normal_font_size", 21)
    dialogue_box.add_theme_color_override("default_color", Color(0.93, 0.93, 0.98))
    dialogue_box.text = node.get("text", "")
    inner.add_child(dialogue_box)
    status_label = Label.new()
    status_label.text = "Память: %d  •  Страх: %d  •  Связь: %d" % [int(flags.get("memory", 0)), int(flags.get("fear", 0)), affection]
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_color_override("font_color", Color(0.58, 0.6, 0.76))
    layout.add_child(status_label)
    choices_box = VBoxContainer.new()
    choices_box.add_theme_constant_override("separation", 9)
    layout.add_child(choices_box)
    var choices: Array = node.get("choices", [])
    if choices.is_empty():
        _add_button(layout, "Вернуться в главное меню", _show_main_menu)
    else:
        for choice in choices:
            _add_button(choices_box, choice.get("text", "Выбрать"), _choose.bind(choice))
    var tools := HBoxContainer.new()
    tools.add_theme_constant_override("separation", 8)
    layout.add_child(tools)
    _small_tool(tools, "Сохранить", _save_game)
    _small_tool(tools, "Журнал", _show_journal)
    _small_tool(tools, "Меню", _show_main_menu)

func _small_tool(parent: HBoxContainer, text: String, action: Callable) -> void:
    var b := Button.new()
    b.text = text
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.add_theme_font_size_override("font_size", 14)
    b.pressed.connect(action)
    parent.add_child(b)

func _choose(choice: Dictionary) -> void:
    var effects: Dictionary = choice.get("effect", {})
    for key in effects:
        if key == "affection":
            affection += int(effects[key])
        else:
            flags[key] = int(flags.get(key, 0)) + int(effects[key])
    _show_node(choice.get("next", "ch2_start"))

func _save_game() -> void:
    var data := {"node": current_node, "flags": flags, "affection": affection, "history": history}
    var file := FileAccess.open("user://save_1.json", FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data))
    _show_saves()

func _load_slot(slot: int) -> void:
    var path := "user://save_%d.json" % slot
    if not FileAccess.file_exists(path):
        return
    var data = JSON.parse_string(FileAccess.get_file_as_string(path))
    if data is Dictionary:
        current_node = data.get("node", "start")
        flags = data.get("flags", {})
        affection = int(data.get("affection", 0))
        history.clear()
        for item in data.get("history", []):
            history.append(str(item))
        _show_node(current_node)

func _continue_game() -> void:
    _load_slot(1)

func _show_saves() -> void:
    var layout := _make_base("СЛОТЫ СОХРАНЕНИЙ")
    for i in range(1, 4):
        var path := "user://save_%d.json" % i
        var label := "Слот %d — " % i + ("занят" if FileAccess.file_exists(path) else "пуст")
        _add_button(layout, label, _load_slot.bind(i))
    _add_button(layout, "Назад", _show_main_menu)

func _show_journal() -> void:
    var layout := _make_base("ЖУРНАЛ ВОСПОМИНАНИЙ")
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(scroll)
    var list := VBoxContainer.new()
    scroll.add_child(list)
    var entries := {
        "memory": ["Сохранённые воспоминания", "Фотография станции Касуми", "Школьный пропуск с именем Аи"],
        "fear": ["Тревожные знаки", "Сообщение от собственного номера", "Голос за дверью"]
    }
    for key in entries:
        var heading := Label.new()
        heading.text = entries[key][0]
        heading.add_theme_color_override("font_color", Color(0.82, 0.7, 0.96))
        list.add_child(heading)
        for i in range(1, entries[key].size()):
            if int(flags.get(key, 0)) >= i:
                var item := Label.new()
                item.text = "• " + entries[key][i]
                item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
                list.add_child(item)
    _add_button(layout, "Назад", _show_main_menu)

func _show_settings() -> void:
    var layout := _make_base("НАСТРОЙКИ")
    var note := Label.new()
    note.text = "Настройки звука и скорости текста будут подключены вместе с аудиоресурсами.\n\nТекущая версия: сенсорный интерфейс, вертикальный экран."
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(note)
    _add_button(layout, "Назад", _show_main_menu)

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_GO_BACK_REQUEST:
        _show_main_menu()
