# Talks to the measuring script through two environment variables:
#   ARENA_MODE    ready: write ready.json once the menu is on screen
#                 stress: run the stress test, write stress.json and quit
#   ARENA_OUTPUT  the folder for those files

init -20 python:
    arena_mode = os.environ.get("ARENA_MODE")
    engine_version = ".".join(str(part) for part in renpy.version_tuple[:3])

    def save_result(name, **data):
        # Written under another name first, so that nobody reads half a file.
        path = os.path.join(os.environ["ARENA_OUTPUT"], name + ".json")
        with open(path + ".tmp", "w") as file:
            json.dump(dict(data, engine=engine_version), file)
        os.replace(path + ".tmp", path)
