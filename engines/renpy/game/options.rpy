# Settings for Ren'Py itself. Saving, rollback and the usual game menu are off: there is no story to go back to.

define config.name = "Game Engine Arena"
define config.version = "1"
define config.window_title = "Tic Tac Toe"
define config.save_directory = None
define config.has_autosave = False
define config.has_quicksave = False
define config.autosave_on_quit = False
define config.rollback_enabled = False
define config.quit_action = Quit(confirm=False)
default _game_menu_screen = None

# The same conditions as in the other engines: at most 60 frames per second, without waiting for the screen.
default preferences.gl_framerate = 60
default preferences.gl_powersave = False
default preferences.gl_tearing = True

init -30 python:
    import json
    import os

    with renpy.open_file("shared/theme.json", encoding="utf-8") as file:
        look = json.load(file)

    config.screen_width, config.screen_height = look["window"]
    if renpy.emscripten:
        import emscripten
        # Fill the page, whatever its shape. The shorter side always fits the square block.
        page_width = emscripten.run_script_int("window.innerWidth")
        page_height = emscripten.run_script_int("window.innerHeight")
        shorter = min(page_width, page_height)
        config.screen_width = look["block"] * page_width // shorter
        config.screen_height = look["block"] * page_height // shorter

init python:
    build.name = "game-engine-arena-renpy"
    build.directory_name = "game-engine-arena-renpy"
    build.executable_name = "game-engine-arena-renpy"
    build.include_update = False
    build.classify("**~", None)
    build.classify("**/.**", None)
    build.classify("tests/**", None)
    build.classify("game/shared/rules-cases.json", None)
    build.classify("game/cache/**", None)
