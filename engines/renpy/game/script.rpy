# The way through the game. The screens return what was chosen.

# There is no separate main menu: the game opens on its own menu screen.
label main_menu:
    return

label start:
    if arena_mode == "stress":
        call screen stress(benchmark=True)

label choose_game:
    call screen choose
    if _return == "stress":
        call screen stress(benchmark=False)
    else:
        call screen board(Match(_return))
    jump choose_game
