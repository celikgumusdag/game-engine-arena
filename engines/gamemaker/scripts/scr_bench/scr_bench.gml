/// Talks to the measuring script through two environment variables:
///   ARENA_MODE    ready: write ready.json once the menu is on screen
///                 stress: run the stress test, write stress.json and quit
///   ARENA_OUTPUT  the folder for those files

function bench_mode() {
	return (os_type == os_windows || os_type == os_linux) ? environment_get_variable("ARENA_MODE") : "";
}

function engine_version() {
	var _parts = string_split(GM_runtime_version, ".");
	return _parts[0] + "." + _parts[1];
}

function bench_save(_name, _data) {
	_data.engine = engine_version();
	// Written under another name first, so that nobody reads half a file.
	var _path = environment_get_variable("ARENA_OUTPUT") + "/" + _name + ".json";
	var _file = file_text_open_write(_path + ".tmp");
	file_text_write_string(_file, json_stringify(_data));
	file_text_close(_file);
	file_rename(_path + ".tmp", _path);
}
