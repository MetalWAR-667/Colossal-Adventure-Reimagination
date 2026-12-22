# Root front-end orchestrator: Splash -> Title/Welcome <-> Credits -> Game (main.tscn).
class_name BootScreen
extends Control

const MainScene := preload("res://scenes/main.tscn")
const SAVE_PATH := "user://adventure.save"

const STATE_SPLASH := "splash"
const STATE_TITLE := "title"
const STATE_CREDITS := "credits"
const STATE_GAME := "game"

var state: String = STATE_SPLASH
var locale_code: String = "es"
var muted: bool = false
var current_window_title: String = ""

var audio: AudioController
var splash_view: SplashView
var title_view: TitleView
var credits_view: CreditsView
var game_instance: Control = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.build_theme()

	audio = AudioController.new()
	add_child(audio)

	splash_view = SplashView.new()
	splash_view.audio = audio
	splash_view.finished.connect(enter_title)
	add_child(splash_view)

	title_view = TitleView.new()
	title_view.visible = false
	title_view.new_game_requested.connect(start_new_game)
	title_view.load_game_requested.connect(load_saved_game)
	title_view.credits_requested.connect(open_credits)
	title_view.locale_toggle_requested.connect(toggle_locale)
	title_view.mute_toggle_requested.connect(toggle_mute)
	title_view.quit_requested.connect(_on_quit_requested)
	add_child(title_view)
	title_view.set_audio_controller(audio)

	credits_view = CreditsView.new()
	credits_view.visible = false
	credits_view.back_requested.connect(enter_title)
	add_child(credits_view)

	_refresh_views()


func has_saved_game() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func enter_title() -> void:
	if state == STATE_GAME:
		return_to_title()
		return
	state = STATE_TITLE
	if splash_view != null:
		splash_view.visible = false
	if credits_view != null:
		credits_view.visible = false
	if title_view != null:
		title_view.visible = true
	_refresh_views()
	audio.play_title_music()
	if title_view != null:
		title_view.focus_primary_button()


func open_credits() -> void:
	state = STATE_CREDITS
	if splash_view != null:
		splash_view.visible = false
	if title_view != null:
		title_view.visible = false
	if credits_view != null:
		credits_view.set_locale(locale_code == "es")
		credits_view.visible = true
		credits_view.focus_back_button()
	audio.play_credits_music()


func toggle_locale() -> void:
	locale_code = "en" if locale_code == "es" else "es"
	_refresh_views()


func toggle_mute() -> void:
	muted = audio.toggle_mute()
	_refresh_views()


func start_new_game() -> void:
	_launch_game(false)


func load_saved_game() -> void:
	if not has_saved_game():
		_refresh_views()
		return
	_launch_game(true)


func _launch_game(resume_save: bool) -> void:
	if game_instance != null:
		return
	audio.stop_title_music()
	state = STATE_GAME
	splash_view.visible = false
	title_view.visible = false
	credits_view.visible = false

	game_instance = MainScene.instantiate()
	game_instance.initial_locale = locale_code
	game_instance.initial_muted = muted
	game_instance.auto_resume_on_start = resume_save
	game_instance.return_to_menu_requested.connect(return_to_title)
	add_child(game_instance)


func return_to_title() -> void:
	if game_instance != null:
		if game_instance.world != null:
			locale_code = game_instance.world.get_locale()
		if game_instance.audio != null:
			muted = game_instance.audio.muted
		game_instance.queue_free()
		game_instance = null
	audio.set_muted(muted)
	state = STATE_TITLE
	credits_view.visible = false
	title_view.visible = true
	_refresh_views()
	audio.play_title_music()
	title_view.focus_primary_button()


func _sync_window_title() -> void:
	current_window_title = "La Cueva de la Lámpara de Latón" if locale_code == "es" else "The Brass Lantern Cave"
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_title(current_window_title)


func _refresh_views() -> void:
	var is_es := locale_code == "es"
	_sync_window_title()
	if title_view != null:
		title_view.refresh_state(is_es, muted, has_saved_game(), audio.has_custom_title_music())
	if credits_view != null:
		credits_view.set_locale(is_es)


func _on_quit_requested() -> void:
	if not OS.has_feature("web"):
		get_tree().quit()
