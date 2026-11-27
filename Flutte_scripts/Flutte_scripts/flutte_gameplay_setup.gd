extends Node
## Starts FLUTTE and moves it from level to level.
## (Autoload "FlutteGameplay" in project.godot.)
##
## The game is five painted one-screen levels, each built by flutte_arena.gd.
## When the game opens this script shows the title screen and swaps whatever
## scene the project started with for level 1. When a level is cleared, the
## level calls start_level() for the next one.

var _dir := ""
var _title_shown := false
var _switching := false


func _ready() -> void:
	_dir = get_script().resource_path.get_base_dir()
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if _switching:
		return
	var scene := get_tree().current_scene
	if scene == null or scene.has_meta("flutte_arena"):
		return
	# the project's start scene (the old bamboo forest) is replaced by level 1
	_switching = true
	if not _title_shown:
		_title_shown = true
		add_child(load(_dir + "/flutte_title.gd").new())
	_swap.call_deferred(0)


## 0 = level 1 ... 4 = level 5 (the boss). Past the end wraps back to level 1.
func start_level(index: int) -> void:
	if _switching:
		return
	_switching = true
	_swap.call_deferred(index)


func _swap(index: int) -> void:
	var tree := get_tree()
	var old := tree.current_scene
	if old != null:
		tree.root.remove_child(old)
		old.queue_free()
	var arena: Node3D = load(_dir + "/flutte_arena.gd").new()
	arena.name = "Arena"
	var count := 5
	arena.set("level_index", posmod(index, count))
	tree.root.add_child(arena)
	tree.current_scene = arena
	_switching = false
