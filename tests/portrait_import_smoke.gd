extends SceneTree

# The import sidecars are versioned because these settings control memory use
# in every exported build; source PNGs are intentionally left untouched.
const UNIT_PORTRAIT_DIR := "res://assets/production/units"
const EXPECTED_SIZE_LIMIT := 768

var failures := 0
var portrait_count := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var file_names := DirAccess.get_files_at(UNIT_PORTRAIT_DIR)
	for file_name in file_names:
		if not file_name.ends_with(".png"):
			continue
		portrait_count += 1
		var import_path := UNIT_PORTRAIT_DIR.path_join(file_name + ".import")
		_check(FileAccess.file_exists(import_path), "%s has a committed import profile" % file_name)
		if not FileAccess.file_exists(import_path):
			continue
		var settings := ConfigFile.new()
		var error := settings.load(import_path)
		_check(error == OK, "%s import profile parses" % file_name)
		if error != OK:
			continue
		_check(int(settings.get_value("params", "process/size_limit", -1)) == EXPECTED_SIZE_LIMIT,
				"%s is capped at %d px without changing source art" % [file_name, EXPECTED_SIZE_LIMIT])
		_check(int(settings.get_value("params", "compress/mode", -1)) == 0,
				"%s keeps lossless import mode" % file_name)

	_check(portrait_count > 0, "production unit portraits are present")
	if failures == 0:
		print("Portrait import smoke passed for %d source images (max side %d px)." % [
			portrait_count, EXPECTED_SIZE_LIMIT
		])
		quit()
	else:
		push_error("Portrait import smoke failed with %d failure(s) across %d portraits." % [
			failures, portrait_count
		])
		quit(1)


func _check(condition: bool, label: String) -> void:
	if condition:
		return
	failures += 1
	push_error("FAIL: " + label)
