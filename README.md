<p align="center">
  <img src="art/logo.svg" alt="" width="112">
</p>

<h1 align="center">Game Engine Arena</h1>

<p align="center">
  <a href="https://github.com/celikgumusdag/game-engine-arena/blob/main/package.json"><img src="docs/badges/version.svg" alt="Version"></a>
  <a href="https://github.com/celikgumusdag/game-engine-arena/blob/main/VERSIONS.md"><img src="docs/badges/version-notes.svg" alt="Version notes"></a>
</p>

<p align="center">
  One small game, built five times, in the five most popular game engines.<br>
  Same rules, same look, same tests. Then we measure what is different.
</p>

<p align="center">
  <a href="https://unity.com"><img src="docs/badges/unity.svg" alt="Unity version"></a>
  <a href="https://www.unrealengine.com"><img src="docs/badges/unreal.svg" alt="Unreal Engine version"></a>
  <a href="https://godotengine.org"><img src="docs/badges/godot.svg" alt="Godot version"></a>
  <a href="https://gamemaker.io"><img src="docs/badges/gamemaker.svg" alt="GameMaker version"></a>
  <a href="https://www.renpy.org"><img src="docs/badges/renpy.svg" alt="Ren'Py version"></a>
</p>

> **Status:** the Godot, GameMaker and Ren'Py versions are playable, nothing is measured yet. Unity and Unreal Engine are written but have not run yet, and wait on their own branches. See the [roadmap](#roadmap).

## Screenshots

The same game in three engines, and the stress test.

<p align="center">
  <img src="docs/screenshots/game.jpg" alt="Godot: X wins with a diagonal line" width="400">
  <img src="docs/screenshots/renpy.jpg" alt="Ren'Py: the same game with the same look" width="400">
</p>
<p align="center">
  <img src="docs/screenshots/gamemaker.jpg" alt="GameMaker: the same game with the same look" width="400">
  <img src="docs/screenshots/stress.jpg" alt="Many moving X and O marks in the stress test" width="400">
</p>

## Why this project

Engine comparisons usually list features or repeat opinions. This one builds the same thing in each engine and publishes the code, the measurements and how they were taken.

The game is Tic Tac Toe on purpose. It is small enough to finish five times and has no room for one version to be a better game than another. What remains is the engine: how much code it needs, how large and how fast the result is, and how many moving objects it can handle.

## The engines

| # | Engine | Version | Language | Steam share | Game jam share |
| :---: | :--- | :--- | :--- | ---: | ---: |
| 1 | [Unity](https://unity.com) | 6.7 LTS | C# | 51% | 34% |
| 2 | [Unreal Engine](https://www.unrealengine.com) | 5.9 | C++ | 28% | 3% |
| 3 | [Godot](https://godotengine.org) | 4.8 | GDScript | 5% | 47% |
| 4 | [GameMaker](https://gamemaker.io) | 2026.0 LTS | GML | 4% | 5% |
| 5 | [Ren'Py](https://www.renpy.org) | 8.6.2 | Python | 2% | – |

*Steam share: games released on Steam in 2024, from Video Game Insights via [80 Level](https://80.lv/articles/less-than-10-of-games-released-on-steam-in-2024-were-made-with-proprierary-engines). Game jam share: entries in GMTK Game Jam 2026, via [Automaton](https://automaton-media.com/articles/newsjp/20260729-457225/). A dash means the source gives no number.*

### Why these five

They are the five most used engines among games released on Steam in 2024, leaving out engines that studios build for themselves. The order in the table is that ranking.

- **Unity** is the most used engine, so it is the reference for the others.
- **Unreal Engine** is second on Steam and known for large 3D games. A tiny 2D game shows what that power costs when you do not need it.
- **Godot** is free, open source, and came first in GMTK Game Jam 2026.
- **GameMaker** is made for 2D games and has its own language, so it should feel at home here.
- **Ren'Py** is made for visual novels. It is the odd one out, and shows what happens when a specialized engine does a different job.

They also bring five different languages, from C++ to Python.

### Why not the others

| Left out | Reason |
| :--- | :--- |
| Construct | Built around visual events instead of code, and desktop export needs a paid plan |
| RPG Maker | Paid, and made for one kind of game |
| Phaser, PixiJS, Three.js | Browser libraries and frameworks, which would need a comparison of their own |
| Studios' own engines | Not available to everyone |

### Which versions

Each engine uses its newest stable release at the start of the project, or the newest long-term support (LTS) release where the engine offers one. [`engines.json`](engines.json) holds the versions. They stay fixed until all five games are measured, and every result names the version it was measured with.

## The game

Every version has the same features:

- **Two players**, or against the computer on **Easy** (random moves) or **Hard** (never loses).
- **Mouse, touch and keyboard**, with keys 1 to 9 for the squares.
- **The same look**: shared images, colors, sizes and animation times.
- **The same opponent**: on Hard, every engine picks the same move for the same board. All 4,520 boards on which a move is possible are tested.

### The stress test

Tic Tac Toe runs smoothly everywhere, so it says little about speed. The stress test does:

1. Start with 100 moving, spinning X and O marks. The first second is a warm-up and does not count.
2. Every 2 seconds, check the frame time.
3. Still smooth? Add 25% more.
4. Stop when 1 in 20 frames takes 20 ms or longer, which is slower than 50 frames per second.

The score is the last number of marks that passed, as the median of 5 runs. No engine gets special tuning: every mark is an object of its own, and vertical sync is off with a limit of 60 frames per second.

## What gets measured

| Metric | How |
| :--- | :--- |
| Stress score | The stress test above |
| Package size | Zipped Windows release build |
| Startup time | From starting the program until the menu can be used, median of 5 |
| Memory | After 10 seconds on the menu |
| Build time | A clean release build |
| Lines of code | Hand-written source, without tests, comments, blank lines and scene files |
| License | Cost and main conditions, with a source and date |

All timed results come from the same Windows PC. There is no overall winner: each metric stands on its own, because the right engine depends on what you are making.

### Results

| Engine | Stress score | Package size | Startup | Memory | Build time | Lines of code |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Unity | – | – | – | – | – | – |
| Unreal Engine | – | – | – | – | – | – |
| Godot | – | – | – | – | – | – |
| GameMaker | – | – | – | – | – | – |
| Ren'Py | – | – | – | – | – | – |

*Nothing is measured yet. Numbers appear here only after a real run.*

## Roadmap

The engines that need the least setup come first. Each step ends with something that works.

| Version | What it brings | Status |
| :---: | :--- | :--- |
| **0.1** | Design, engine choice and plan | Done |
| **0.2** | Shared rules and images, **Godot** version, stress test, measuring script | Done |
| **0.3** | **Ren'Py** version | Done |
| **0.4** | **GameMaker** version | Done |
| **0.5** | **Unity** version | Written, not run yet ([branch](https://github.com/celikgumusdag/game-engine-arena/tree/unity)) |
| **0.6** | **Unreal Engine** version | Written, not compiled yet ([branch](https://github.com/celikgumusdag/game-engine-arena/tree/unreal)) |
| **1.0** | All five engines measured on the same PC | Planned |

[VERSIONS.md](VERSIONS.md) lists what each version changed.

## Local development

See [REQUIREMENTS.md](REQUIREMENTS.md) for everything you need, engine by engine.

```bash
git clone https://github.com/celikgumusdag/game-engine-arena.git
cd game-engine-arena
npm install
```

| Command | What it does |
| :--- | :--- |
| `npm test` | Tests the scripts and shared files, and checks the engine versions in this README |
| `npm run shared` | Remakes the rules cases and images, and copies the shared files to every engine |
| `npm run site` | Puts the comparison page and the built games in `dist/` |
| `npm run badges` | Redraws the badges from `package.json` and `engines.json` |
| `npm run bump minor` | Raises the version; every commit raises the last digit by itself |

### Godot

Put Godot 4.8 on your PATH as `godot`, or open `engines/godot` in the editor.

| Command | What it does |
| :--- | :--- |
| `godot --headless --path engines/godot --import` | Prepares the project, needed once |
| `godot --path engines/godot` | Starts the game |
| `godot --headless --path engines/godot --script tests/run.gd` | Runs the tests |
| `godot --headless --path engines/godot --export-release Web` | Makes the browser version in `build/` (create `build/godot/web` first) |

### Ren'Py

`renpy` stands for `renpy.sh` or `renpy.exe` in the Ren'Py SDK. You can also open `engines/renpy` in its launcher.

| Command | What it does |
| :--- | :--- |
| `renpy engines/renpy` | Starts the game |
| `renpy engines/renpy lint` | Checks the scripts |
| `python3 -m unittest discover engines/renpy/tests` | Runs the tests, without Ren'Py |

### GameMaker

Open `engines/gamemaker/game-engine-arena.yyp` in GameMaker, or use its command line in `engines/gamemaker` after `npm install --global @gamemaker/gm-cli`.

| Command | What it does |
| :--- | :--- |
| `gm-cli run --target windows` | Starts the game |
| `gm-cli run --target windows --config Test` | Runs the tests and prints the result |
| `gm-cli package --target operagx -o web.zip` | Makes the browser version |

### Measuring

On a Windows PC, with nothing else running:

```powershell
.\bench\measure.ps1 godot
.\bench\measure.ps1 renpy -Command C:\renpy\renpy.exe
```

GameMaker needs `gm-cli login` first, because Windows packages need an account.

The script builds the game, measures it and writes one file in `results/`, which the comparison page shows.

## Architecture

Each engine gets its own native project, written the way that engine expects. They share test cases, images and a font, not code. Every engine carries an exact copy of the shared files, because it can only package what is inside its own project. A shared code library would mean less work, but it would hide the differences this project is about.

```mermaid
flowchart LR
  shared["shared/<br>rules cases, theme, images"] --> unity["Unity<br>C#"]
  shared --> unreal["Unreal Engine<br>C++"]
  shared --> godot["Godot<br>GDScript"]
  shared --> gamemaker["GameMaker<br>GML"]
  shared --> renpy["Ren'Py<br>Python"]
  unity --> bench["bench/<br>same PC, same script"]
  unreal --> bench
  godot --> bench
  gamemaker --> bench
  renpy --> bench
  bench --> results["results/"]
  results --> site["Comparison page"]
```

### Project structure

Folders marked with a version arrive with it.

```text
art/           # Logo
bench/         # Measuring script and how to build each engine
docs/          # Design, plans, badges, screenshots
results/       # One file of measurements per engine
scripts/       # Shared files, comparison page, versions, badges
shared/        # Rules cases, look, font and images used by every engine
site/          # Comparison page
tests/         # Tests for the scripts and shared files
engines.json   # The engines and their versions
engines/
├── godot/     # logic/ has the rules, scenes/ shows them
├── renpy/     # game/logic/ has the rules, game/screens.rpy shows them
├── gamemaker/ # scripts/ has the rules, objects/ show them
├── unity/     # 0.5
└── unreal/    # 0.6
```

The full reasoning is in the [design](docs/design.md), and the steps to the first engine are in the [plan for 0.2](docs/plans/0.2-godot.md).

## Support

<p align="center">Curious about the results? You can support the project.</p>

<p align="center">
  <a href="https://github.com/sponsors/celikgumusdag"><img src="docs/sponsor.svg" alt="Sponsor me" width="180"></a>
</p>
