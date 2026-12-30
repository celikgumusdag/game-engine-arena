# What is on screen. Colors, sizes and times come from shared/theme.json.

init -5 python:
    BLOCK = look["block"]
    CELL = look["board"]["cell"]
    PITCH = CELL + look["board"]["gap"]
    MARK = look["board"]["mark"]
    MARKS = {X: "shared/x.png", O: "shared/o.png"}

    def seconds(name):
        return look["time"][name] / 1000.0

    def box(color, radius=look["board"]["radius"]):
        tinted = Transform("shared/box.png", matrixcolor=TintMatrix(look["colors"][color]))
        return Frame(tinted, radius, radius)

    # A screen closes when an action returns something, so these return nothing.
    def press(game, cell):
        game.play(cell)

    def answer(game):
        game.play_computer()

    def cell_place(cell):
        return (look["board"]["x"] + cell % 3 * PITCH, look["board"]["y"] + cell // 3 * PITCH)

style default:
    font "shared/Rubik-Medium.ttf"
    color look["colors"]["text"]

# Everything sits in a square in the middle, which fits a wide window and an upright phone.
style block_fixed:
    xysize (BLOCK, BLOCK)
    align (0.5, 0.5)

style arena_button:
    background box("button")
    hover_background box("buttonHover")
    padding (0, 0)

style arena_button_text:
    align (0.5, 0.5)
    size look["text"]["button"]
    color look["colors"]["text"]

transform appear:
    anchor (0.5, 0.5) zoom 0.0
    easein_back seconds("mark") zoom 1.0

screen choose():
    if arena_mode == "ready":
        timer 0.001 action Function(save_result, "ready")
    add Solid(look["colors"]["background"])
    fixed style "block_fixed":
        text "Tic Tac Toe" font "shared/Rubik-Bold.ttf" size look["text"]["title"] xalign 0.5 ypos 129 yanchor 0.5
        text "Ren'Py [engine_version]" size look["text"]["small"] color look["colors"]["muted"] xalign 0.5 ypos 189 yanchor 0.5
        for label, value, y in (("Two players", TWO_PLAYERS, 250), ("Easy", EASY, 342), ("Hard", HARD, 434), ("Stress test", "stress", 556)):
            textbutton label style_prefix "arena" action Return(value) xysize (360, 76) pos (180, y)

screen board(game):
    default line = WinningLine(game)
    if game.is_computer_turn():
        timer seconds("computer") action Function(answer, game)
    key "game_menu" action Return()
    for cell in range(9):
        key ("K_%d" % (cell + 1)) action Function(press, game, cell)
    add Solid(look["colors"]["background"])
    fixed style "block_fixed":
        text game.status() size look["text"]["status"] xalign 0.5 ypos 47 yanchor 0.5
        for cell in range(9):
            button:
                pos cell_place(cell)
                xysize (CELL, CELL)
                padding (0, 0)
                background box("cell")
                hover_background box("cellHover")
                action Function(press, game, cell)
                if game.board[cell] != EMPTY:
                    add Transform(MARKS[game.board[cell]], xysize=(MARK, MARK)) at appear pos (CELL // 2, CELL // 2)
        add line
        textbutton "Menu" style_prefix "arena" action Return() xysize (252, 64) pos (100, 632)
        textbutton "Play again" style_prefix "arena" action Function(game.restart) xysize (252, 64) pos (368, 632)

screen stress(benchmark):
    default test = StressTest(look["stress"], benchmark)
    if not benchmark:
        key "game_menu" action Return()
    add Solid(look["colors"]["background"])
    add test
    fixed style "block_fixed":
        textbutton "Menu" style_prefix "arena" action Return() xysize (252, 64) pos (234, 632)
