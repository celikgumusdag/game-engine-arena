<p align="center">
  <img src="art/logo.svg" alt="" width="112">
</p>

<h1 align="center">Game Engine Arena</h1>

<p align="center">
  <a href="https://github.com/celikgumusdag/game-engine-arena/blob/main/package.json"><img src="docs/badges/version.svg" alt="Version"></a>
  <a href="https://github.com/celikgumusdag/game-engine-arena/blob/main/VERSIONS.md"><img src="docs/badges/version-notes.svg" alt="Version notes"></a>
</p>

<p align="center">
  A practical guide to choosing a game engine.<br>
  The same small game, built in the five most popular engines, then compared.
</p>

<p align="center">
  <a href="https://unity.com"><img src="docs/badges/unity.svg" alt="Unity version"></a>
  <a href="https://www.unrealengine.com"><img src="docs/badges/unreal.svg" alt="Unreal Engine version"></a>
  <a href="https://godotengine.org"><img src="docs/badges/godot.svg" alt="Godot version"></a>
  <a href="https://gamemaker.io"><img src="docs/badges/gamemaker.svg" alt="GameMaker version"></a>
  <a href="https://www.renpy.org"><img src="docs/badges/renpy.svg" alt="Ren'Py version"></a>
</p>

> **Status:** the Unreal Engine, Godot, GameMaker and Ren'Py versions are playable. Unity is written and waits on its own branch for a license. The measurements come last. See the [roadmap](#roadmap).

## Screenshots

The games look the same on purpose. The name above each picture says which engine made it.

| Unreal Engine | Godot | GameMaker | Ren'Py |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/unreal-menu.jpg" alt="Menu in Unreal Engine 5.9" width="205"> | <img src="docs/screenshots/godot-menu.jpg" alt="Menu in Godot 4.8" width="205"> | <img src="docs/screenshots/gamemaker-menu.jpg" alt="Menu in GameMaker 2026.0 LTS" width="205"> | <img src="docs/screenshots/renpy-menu.jpg" alt="Menu in Ren'Py 8.6.2" width="205"> |
| <img src="docs/screenshots/unreal-game.jpg" alt="Finished game in Unreal Engine 5.9" width="205"> | <img src="docs/screenshots/godot-game.jpg" alt="Finished game in Godot 4.8" width="205"> | <img src="docs/screenshots/gamemaker-game.jpg" alt="Finished game in GameMaker 2026.0 LTS" width="205"> | <img src="docs/screenshots/renpy-game.jpg" alt="Finished game in Ren'Py 8.6.2" width="205"> |

<p align="center">
  <img src="docs/screenshots/stress.jpg" alt="Stress test in Godot 4.8, with many moving X and O marks" width="560">
</p>

## What this project is for

**Game Engine Arena is a guide for people who are about to choose a game engine.** Choosing is hard: every engine promises the same things, most comparisons are lists of features or opinions, and you only notice what does not suit you after weeks of work.

So we do that work first. We build the same game in every engine, write down what it took, measure the results, and turn all of it into advice you can check yourself.

**Who it is for**

- You want to make your first game and do not know where to start.
- You know one engine and wonder whether another one would suit your next game better.
- You are a developer who already knows a language, such as C#, C++ or Python, and wants to see what an engine looks like in it.
- You choose tools for a team or a class and need more than opinions.

**Questions it answers**

| Question | Where the answer comes from |
| :--- | :--- |
| How much code does the same game need? | Lines counted by the same script |
| What does the code look like? | Five complete versions, side by side in [`engines/`](engines) |
| How large is the finished game, and how fast does it start? | Measured on the same PC |
| How many moving objects can it handle? | The [stress test](#the-stress-test) |
| Can it be tested and built automatically? | Every version is tested on GitHub, or we say why not |
| What does it cost? | The makers' own license pages |
| What goes wrong along the way? | Our notes from [building each version](#what-building-it-taught-us) |

**What it does not do**

- It names no overall winner. The right engine depends on your game.
- It does not test large 3D worlds, online play or teamwork. A small 2D game cannot say much about those.
- It publishes no number without saying how it was measured.

The game is Tic Tac Toe because everybody knows it, and because it is too small for one version to be a better game than another. What remains is the engine.

## Which engine suits you

This is the guide so far. It rests on what the engines are made for, their licenses, and our work with them. The measurements will make it more precise.

| If you... | Look first at | Because |
| :--- | :--- | :--- |
| make your first game, and want it free without conditions | **Godot** | One small download, no account, and an easy language |
| want to make 2D games and nothing else | **GameMaker** | Everything in it is about 2D |
| tell a story with text, pictures and choices | **Ren'Py** | Dialogue, choices and saving are already there |
| want a job in the industry, or know C# or Java | **Unity** | The most used engine, and C# |
| want large 3D worlds with realistic graphics, or know C++ | **Unreal Engine** | It is built for exactly that |
| only make something small in 2D | not **Unreal Engine** | You carry a very large engine for very little |

### What it costs

| Engine | To learn and try | To sell your game |
| :--- | :--- | :--- |
| Unity | Free | Free below $200,000 in revenue and funding in 12 months, a paid plan above it ([source](https://unity.com/products/unity-personal)) |
| Unreal Engine | Free | Free up to $1 million in revenue per game, then 5% of what is above it ([source](https://www.unrealengine.com/license)) |
| Godot | Free | Free, open source under the MIT license ([source](https://godotengine.org/license)) |
| GameMaker | Free | $99.99 once for the version used here ([source](https://gamemaker.io/en/get)). From 2027, games made with its new GMRT runtime need no paid license, except on consoles ([report](https://www.creativebloq.com/news/gamemaker-will-let-indie-developers-sell-their-games-for-free-from-2027)) |
| Ren'Py | Free | Free, open source ([source](https://www.renpy.org/doc/html/license.html)) |

*Checked on 31 December 2026. Licenses change, so read the source before you decide.*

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

## What building it taught us

Notes from making each version. They are first impressions of one small project, not a final judgment.

| Engine | Went well | Watch out |
| :--- | :--- | :--- |
| **Godot** | No account or license. Building and testing work from the command line, for Windows and browsers alike. | A fixed list with typed inner lists was read wrongly without an error. Only our tests noticed. |
| **GameMaker** | The code is short and direct. Its command line builds the browser version and runs the tests without an account. | A Windows package needs an account. Common names such as `score` are already taken by the engine. |
| **Ren'Py** | The rules are plain Python and can be tested without the engine. Menus take only a few lines. | It is made for stories: moving marks and the winning line needed code of their own. A button that returns a value closes the screen. |
| **Unity** | The code is ordinary C#, which also feels familiar if you know Java. | A license file is needed before anything can be built automatically, and only Unity Hub on a computer makes it. |
| **Unreal Engine** | The rules are standard C++ and can be tested without the engine. The whole game compiled the first time. | The engine is a 25 GB download even in Epic's smallest Linux image, and packaging this tiny game took over 7 minutes. It needs about three times the code of the others. Plain 2D colors come out wrong until exposure and tone mapping are off. |

Unity is not finished, so its notes will grow.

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
| Unreal Engine | – | – | – | – | – | 1,103 |
| Godot | – | – | – | – | – | 355 |
| GameMaker | – | – | – | – | – | 362 |
| Ren'Py | – | – | – | – | – | 375 |

*Only the lines of code are counted so far. The other numbers follow when all engines have run on the same Windows PC.*

## Roadmap

The engines that need the least setup come first. Each step ends with something that works.

| Version | What it brings | Status |
| :---: | :--- | :--- |
| **0.1** | Design, engine choice and plan | Done |
| **0.2** | Shared rules and images, **Godot** version, stress test, measuring script | Done |
| **0.3** | **Ren'Py** version | Done |
| **0.4** | **GameMaker** version | Done |
| **0.5** | **Unreal Engine** version | Done |
| **0.6** | **Unity** version | Written, not run yet ([branch](https://github.com/celikgumusdag/game-engine-arena/tree/unity)) |
| **1.0** | All five engines measured on the same PC, and the guide completed with the results | Planned |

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

### Unreal Engine

Open `engines/unreal/GameEngineArena.uproject`, or follow [its own page](engines/unreal/README.md) to build it on Windows. The rules can be tested without Unreal:

| Command | What it does |
| :--- | :--- |
| `g++ -std=c++20 -O2 -o engines/unreal/Tests/run engines/unreal/Tests/run.cpp` | Compiles the tests |
| `engines/unreal/Tests/run shared/rules-cases.json` | Runs them |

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
├── unreal/    # Source/GameEngineArena/Logic/ has the rules, the rest shows them
└── unity/     # 0.6
```

The full reasoning is in the [design](docs/design.md), and the steps to the first engine are in the [plan for 0.2](docs/plans/0.2-godot.md).

## Support

<p align="center">Did this help you choose? You can support the project.</p>

<p align="center">
  <a href="https://github.com/sponsors/celikgumusdag"><img src="docs/sponsor.svg" alt="Sponsor me" width="180"></a>
</p>
