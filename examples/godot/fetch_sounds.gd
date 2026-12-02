@tool
extends EditorScript
## Godot 4: search soundza (https://soundza.com) and save free sound effects
## into res://sounds/ while you build your game.
##
## Open this file in the Script editor and press File > Run (Ctrl+Shift+X).
## Search works without a key. Saving files needs a free key from
## https://soundza.com/developers/keys, read from the SOUNDZA_API_KEY
## environment variable so it never ends up in your project or your build.
## Docs: https://soundza.com/developers

const API := "https://api.soundza.com/v1"
const QUERY := "coin pickup"
const HOW_MANY := 3
const SAVE_TO := "res://sounds/"


func _run() -> void:
	var key := OS.get_environment("SOUNDZA_API_KEY")
	var query := "q=%s&type=sound_effect&per_page=%d" % [QUERY.uri_encode(), HOW_MANY]
	var found = await _get_json("%s/sounds/search?%s" % [API, query])
	if found == null:
		return
	for sound in found["sounds"]:
		print("%s  %s  %s" % [sound["id"], sound["title"], sound["url"]])
		if key != "":
			await _save(sound, key)
	if key == "":
		print("Set SOUNDZA_API_KEY to save the files. Get a free key at https://soundza.com/developers/keys")
	else:
		EditorInterface.get_resource_filesystem().scan()


func _request() -> HTTPRequest:
	var http := HTTPRequest.new()
	EditorInterface.get_base_control().add_child(http)
	return http


func _get_json(url: String):
	var http := _request()
	http.request(url)
	var result: Array = await http.request_completed
	http.queue_free()
	if result[1] != 200:
		push_error("soundza search failed: HTTP %d" % result[1])
		return null
	return JSON.parse_string(result[3].get_string_from_utf8())


func _save(sound: Dictionary, key: String) -> void:
	# /file answers with a redirect to a short-lived link. Follow it ourselves,
	# so the key isn't sent on to the storage host.
	var http := _request()
	http.max_redirects = 0
	http.request("%s/sounds/%s/file" % [API, sound["id"]], ["Authorization: Bearer " + key])
	var result: Array = await http.request_completed
	var location := ""
	for header in result[2]:
		if header.to_lower().begins_with("location:"):
			location = header.substr(9).strip_edges()
	if location == "":
		# The API explains what went wrong, e.g. {"error": {"code": "invalid_key", ...}}.
		var body = JSON.parse_string(result[3].get_string_from_utf8())
		var message: String = body["error"]["message"] if body is Dictionary and body.has("error") else ""
		push_error("soundza download failed for %s: HTTP %d %s" % [sound["id"], result[1], message])
		http.queue_free()
		return

	DirAccess.make_dir_recursive_absolute(SAVE_TO)
	var ext: String = sound["file_extension"] if sound["file_extension"] else "wav"
	http.max_redirects = 8
	http.download_file = SAVE_TO + sound["url"].get_file() + "." + ext
	http.request(location)
	result = await http.request_completed
	print("Saved %s" % http.download_file)
	http.queue_free()
