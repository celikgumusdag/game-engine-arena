# Game Engine Arena: Design

Status: approved
Date: 2026-12-30
Repository: `game-engine-arena`

## 1. Intent

Build the same small game separately in the five most popular game engines, in one repository, and compare the engines with measured results. The game is Tic Tac Toe. It is deliberately simple: the engines are under test, not the game.

## 2. Engines

Display order follows share of games released on Steam in 2024 (Video Game Insights).

| Rank | Engine | Language | Share | Build order |
|---|---|---|---|---|
| 1 | Unity | C# | 51% | 5 |
| 2 | Unreal Engine 5 | C++ | 28% | 4 |
| 3 | Godot 4 | GDScript | 5% | 1 |
| 4 | GameMaker | GML | 4% | 3 |
| 5 | Ren'Py | Python | 2% | 2 |

Build order goes from the least setup to the most.

## 3. Goals and non-goals

Goals:

- One identical game in every engine: same rules, layout, colors, animation timing and computer opponent.
- A stress test that shows real differences, because Tic Tac Toe alone will not.
- Repeatable measurements, with the machine and engine version recorded.
- All text, code, comments and documentation in English.

Non-goals:

- Online play, accounts, mobile store releases, console builds.
- Showing off each engine's best graphics.
- Declaring one overall winner. Results are shown per metric.

The project fails if an engine gets special tuning that the others do not, or if a number is published without saying how it was measured.

## 4. The game

- 3x3 board. X always starts. First to three in a row wins; a full board is a draw.
- Modes: `Two players`, `Easy` (random legal move), `Hard` (minimax, never loses).
- `Hard` wins as soon and loses as late as possible, and picks the lowest cell index when moves are equally good, so every engine makes the same move and can be tested.
- Screens: menu, game, result, stress test.
- Input: mouse and touch, plus keys 1-9 for cells.
- Marks scale in over 200 ms. The winning line draws in over 300 ms.
- Everything fits in a 720x720 square in the middle of the window, scaled to fit. It works in a 1280x720 window and on an upright phone.

## 5. Stress test

1. Start with 10 moving, rotating X and O sprites from the shared images.
2. Every 2 seconds, record the 95th percentile frame time.
3. If it is under 20 ms (50 FPS), increase the count by 25% and continue.
4. Try a step that fails up to three times. Stop when the third try fails. The score is the last count that passed.

The first 3 seconds of each run are a warm-up and do not count.

Rules for every engine: 1280x720 window, frame rate capped at 60 with vertical sync off, release build, one draw object per sprite, and no custom batching or shaders. Features that a flat game does not use may be off, if the README says so. The score is the median of 5 runs.

Ren'Py is a visual novel engine and is expected to score low. The site says so next to its result.

## 6. Metrics

| Metric | How it is measured |
|---|---|
| Stress score | Section 5 |
| Package size | Zipped Windows release build |
| Startup time | Process start until the menu is interactive, median of 5 |
| Memory | Working set after 10 seconds on the menu |
| Build time | Clean release build |
| Lines of code | Hand-written source only, no comments or blank lines |
| License | Cost and main conditions, with source link and date checked |

Timed metrics are only compared when they come from the same machine. The published results are the median of seven Linux CI machines without a GPU, and say so wherever they are shown. Results from Windows PCs with graphics cards go to `results/devices/<name>/`.

Each game writes a results file to its own user data folder. A PowerShell script starts each build, collects those files, and saves `results/<engine>.json` with engine version, date, CPU, GPU and Windows version.

## 7. Keeping the engines honest

`shared/` is the single source of truth:

- `rules-cases.json`: boards with the expected winner, and the expected `Hard` move.
- `theme.json`: colors, sizes and animation times.
- `x.png`, `o.png`: sprites for the game and the stress test.
- Rubik, the font (SIL Open Font License).

Game logic is rewritten in each engine's own language and kept apart from rendering. Each version must pass every case in `rules-cases.json`.

## 8. Repository layout

```
shared/        rules cases, theme, sprites
engines/
  unity/  unreal/  godot/  gamemaker/  renpy/
bench/         measurement script and results schema
results/       one JSON file per engine
site/          comparison page
docs/          this design
```

## 9. Delivery

- **GitHub Pages:** comparison table in rank order, how each metric was measured, and links to play. Pinch and double-tap zoom are disabled.
- **Browser versions:** Unity, Godot and Ren'Py. Browser results are not mixed into the desktop table.
- **GitHub Releases:** Windows builds.
- **README:** the standard layout of the other repositories, with `VERSIONS.md`, `CONTRIBUTING.md`, `LICENSE` and a requirements file.
- **Pipelines:** separate test and deploy workflows, running only for engines that changed. Versioning is automatic.

| Engine | Tested and built by | Needed from the owner |
|---|---|---|
| Godot | GitHub Actions | Nothing |
| Ren'Py | GitHub Actions | Nothing |
| Unity | GitHub Actions | Unity account as repository secrets |
| GameMaker | GitHub Actions, except the Windows package | GameMaker account for the Windows package |
| Unreal | GitHub Actions for Linux, owner's PC for Windows | A GitHub token linked to Epic Games, as a repository secret |

## 10. Phases

1. `shared/`, Godot version, measurement script, site with one row.
2. Ren'Py version.
3. GameMaker version. **First public comparison: three engines.**
4. Unreal version.
5. Unity version.

Each phase ends with a working, published state. An engine that is not finished shows as "Coming soon".

## 11. Approaches considered

- **Separate native project per engine, shared test cases (recommended).** Shows what each engine is really like. Costs five versions of the logic.
- **One shared logic library called from every engine.** Less duplication, but hides the language and workflow differences, and plugging it in would be the hardest part.
- **Browser builds only.** Easy to share, but Unreal Engine 5 has no official browser export.

## 12. Risks

- **Unreal and GameMaker code cannot be run while it is written.** Every try is a run on GitHub: about 25 minutes for Unreal.
- **Unity Personal licensing in CI can be fragile.** Fallback: build on the owner's PC.
- **Engine updates change results.** Versions are pinned, and every result names its version.

## 13. Decisions

- The measuring PC runs Windows. A Mac would change every desktop target and the measurement script.
- The repository starts private. GitHub Pages and public downloads wait until it is made public, or until the account has a plan with Pages for private repositories.
- The project's own code uses the MIT license.
- Engine versions are pinned in `engines.json`.
