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

> **Status:** all five versions are playable and have [first results](#results). Those results come from a **CPU-only** machine (no graphics card). Testing on devices with real GPUs is still needed — you can [measure on your own](#measure-on-your-own-device).

## Screenshots

The games look the same on purpose. The name above each picture says which engine made it.

<p align="center"><img src="docs/screenshots/unity.jpg" alt="Menu and finished game in Unity 6.7 LTS" width="640"></p>

<p align="center"><img src="docs/screenshots/unreal.jpg" alt="Menu and finished game in Unreal Engine 5.9" width="640"></p>

<p align="center"><img src="docs/screenshots/godot.jpg" alt="Menu and finished game in Godot 4.8" width="640"></p>

<p align="center"><img src="docs/screenshots/gamemaker.jpg" alt="Menu and finished game in GameMaker 2026.0 LTS" width="640"></p>

<p align="center"><img src="docs/screenshots/renpy.jpg" alt="Menu and finished game in Ren'Py 8.6.2" width="640"></p>

### Stress test

The same test in every engine, with the number of marks and the frames per second (fps) of the last finished step. These pictures show one machine without a graphics card, on the way to its score. The [results](#results) have the numbers of seven machines.

<p align="center"><img src="docs/screenshots/unity-stress.jpg" alt="Stress test in Unity 6.7 LTS" width="640"></p>

<p align="center"><img src="docs/screenshots/unreal-stress.jpg" alt="Stress test in Unreal Engine 5.9" width="640"></p>

<p align="center"><img src="docs/screenshots/godot-stress.jpg" alt="Stress test in Godot 4.8" width="640"></p>

<p align="center"><img src="docs/screenshots/gamemaker-stress.jpg" alt="Stress test in GameMaker 2026.0 LTS" width="640"></p>

<p align="center"><img src="docs/screenshots/renpy-stress.jpg" alt="Stress test in Ren'Py 8.6.2" width="640"></p>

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
| How large is the finished game, and how fast does it start? | [Measured](#results) on the same machines |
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

This is the guide so far. It rests on what the engines are made for, their licenses, and our work with them. The [results](#results) do not change it yet: they were measured without a graphics card.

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
| **GameMaker** | The code is short and direct. Its command line builds the browser version and runs the tests without an account. | A Windows package needs an account. A Linux package does not, but it still needs OpenSSL 1.0, which current systems no longer have. Common names such as `score` are already taken by the engine. |
| **Ren'Py** | The rules are plain Python and can be tested without the engine. Menus take only a few lines. | It is made for stories: moving marks and the winning line needed code of their own. A button that returns a value closes the screen. |
| **Unity** | The code is ordinary C#, which also feels familiar if you know Java. It ran correctly the first time on Linux, in browsers and at phone size. | Every build needs an account and a license, even a free one. The commands that get it without Unity Hub are not documented by Unity. |
| **Unreal Engine** | The rules are standard C++ and can be tested without the engine. The whole game compiled the first time. | The engine is a 25 GB download even in Epic's smallest Linux image, and the first package of this tiny game took 33 minutes. It needs about three times the code of Godot, GameMaker and Ren'Py. Plain 2D colors come out wrong until exposure and tone mapping are off, and the switches that worked while testing were ignored in the release build. |

## The game

Every version has the same features:

- **Two players**, or against the computer on **Easy** (random moves) or **Hard** (never loses).
- **Mouse, touch and keyboard**, with keys 1 to 9 for the squares.
- **The same look**: shared images, colors, sizes and animation times.
- **The same opponent**: on Hard, every engine picks the same move for the same board. All 4,520 boards on which a move is possible are tested.

### The stress test

Tic Tac Toe runs smoothly everywhere, so it says little about speed. The stress test does:

1. Start with 10 moving, spinning X and O marks. The first 3 seconds are a warm-up and do not count.
2. Every 2 seconds, check the frame time.
3. Still smooth? Add 25% more.
4. A step fails when 1 in 20 frames takes 20 ms or longer, which is slower than 50 frames per second. It gets two more tries, because a hiccup of the computer is not the limit of the engine.
5. Stop when the third try fails too.

The **score** is the last number of marks that passed, as the median of 5 runs. Every mark is an object of its own, vertical sync is off and the limit is 60 frames per second. No engine draws many marks at once with a trick. Features that a flat game does not use may be off, and we [say which](#what-had-to-change-for-unreal-engine).

## What gets measured

| Metric | How |
| :--- | :--- |
| Stress score | The stress test above |
| Package size | Zipped release build: Linux in the results below, Windows with the measuring script |
| Startup time | From starting the program until the menu can be used, median of 5 |
| Memory | After 10 seconds on the menu |
| Build time | A clean release build |
| Lines of code | Hand-written source, without tests, comments, blank lines and scene files |
| License | Cost and main conditions, with a source and date |

There is no overall winner: each metric stands on its own, because the right engine depends on what you are making.

### Results

> [!IMPORTANT]
> **These results were measured without a graphics card**, so the processor had to draw everything. That is not how anybody plays a game, and it is hardest on Unreal Engine. They still need to be tested on different devices with graphics cards: see [Measure on your own device](#measure-on-your-own-device).

All five games ran one after another on each of **seven GitHub machines** (Linux, 2 processor cores) on 1 January 2027. The table shows the median, and below each stress score the lowest and highest machine.

<!-- results -->
| Engine | Stress score | Package size | Startup | Memory | Build time | Lines of code |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Unity | 215<br><sub>55–528</sub> | 34.8 MB | 2.5 s | 245 MB | 80 s | 668 |
| Unreal Engine | 22<br><sub>0–109</sub> | 320.0 MB | 1.1 s | 523 MB | 33 min | 1,166 |
| Godot | 215<br><sub>172–422</sub> | 30.6 MB | 0.5 s | 241 MB | 6 s | 369 |
| GameMaker | 422<br><sub>69–1,032</sub> | 3.6 MB | 0.2 s | 187 MB | 7 s | 378 |
| Ren'Py | 137<br><sub>69–215</sub> | 29.2 MB | 0.9 s | 330 MB | 4 s | 390 |
<!-- /results -->

The package is the zipped Linux version. Without a graphics card, the memory also holds what would otherwise be in video memory. Unity and Unreal Engine were built once, on other GitHub machines of the same size. Unreal's build time includes preparing its own shaders, which a second build on the same computer does not repeat.

#### How many marks fit on screen?

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/stress-dark.svg">
    <img src="docs/stress-light.svg" alt="Bar chart of the stress score of each engine, with a dot for each of the seven machines. The same numbers are in the table above." width="640">
  </picture>
</p>

#### What happens as the screen fills up?

Frames per second (fps) while more and more marks appear, as the median of the seven machines:

<!-- speed -->
| Marks on screen | 10 | 55 | 109 | 215 | 422 |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **GameMaker** | 🟢 60 | 🟢 60 | 🟢 60 | 🟢 60 | 🟢 58 |
| **Unity** | 🟢 60 | 🟢 60 | 🟢 60 | 🟡 56 | ⚫ |
| **Godot** | 🟢 60 | 🟢 60 | 🟢 60 | 🟢 60 | ⚫ |
| **Ren'Py** | 🟢 60 | 🟢 60 | 🟢 60 | ⚫ | ⚫ |
| **Unreal Engine** | 🟢 58 | ⚫ | ⚫ | ⚫ | ⚫ |
<!-- /speed -->

🟢 smooth &nbsp; 🟡 just about &nbsp; 🔴 stutters &nbsp; ⚫ most machines had already stopped

The test never goes above 60 fps. Each run stops when the engine is no longer smooth, which is why the slower ones have fewer numbers.

#### Do not choose by Unreal's score

**Unreal Engine's score here says more about the machine than about the engine.** It went from 0 to 109 between the seven machines, and from 69 to 109 on two machines with the same processor.

- **Why it is low:** Unreal does a fixed amount of work for every frame, even for an almost empty screen. A graphics card is made for that work. Without one, it already takes nearly all the time a smooth frame may take.
- **Why it jumps:** when hardly any time is left, a slightly slower machine makes the difference between "smooth" and "not smooth".
- **What does count:** the package size, the build time and the lines of code. They do not depend on a graphics card.

Every step on every machine is in [`results/`](results). To repeat the comparison, start the workflow **Compare** on the Actions page.

#### What had to change for Unreal Engine

The first results gave Unreal Engine and Ren'Py a score of 0. The test started with 100 marks, and that was more than both could do, so it never found their limit. It now starts with 10.

For Unreal Engine that was not enough: with its standard settings it reached only 7 fps with 10 marks. So this version switches off what a flat game does not use: dynamic light, shadows, checks for hidden objects, and preparing thousands of drawing settings in the background. On these machines it also uses the lighter renderer that Unreal has for phones. Godot's version uses its lighter renderer too, called Compatibility.

## Measure on your own device

**Results from different devices with graphics cards are what this comparison still needs:** a desktop PC, a laptop, an older machine. The order above may well be different there.

The script works on Windows. Its steps have run on GitHub's Windows machines for Godot and Ren'Py only; Unity, Unreal Engine and GameMaker have not been measured on Windows yet, so you may be the first.

1. Install [Git](https://git-scm.com) and [Node.js](https://nodejs.org) 24.
2. Install the engines you want to measure, in the versions from [the table above](#the-engines). One engine is already useful, but compare only engines measured on the same device.

   | Engine | What to install |
   | :--- | :--- |
   | **Godot** | The editor, named `godot.exe` on your PATH, and its export templates (**Editor > Manage Export Templates**) |
   | **Ren'Py** | The Ren'Py SDK |
   | **Unity** | Unity Hub, sign in with your account, then editor 6000.7.1f1 with **Windows Build Support** |
   | **Unreal Engine** | Epic Games Launcher, Unreal Engine 5.9, and Visual Studio with **Game development with C++** |
   | **GameMaker** | `npm install --global @gamemaker/gm-cli`, then `gm-cli login` with a free account |

3. Get the project and open PowerShell in it:

   ```powershell
   git clone https://github.com/celikgumusdag/game-engine-arena.git
   cd game-engine-arena
   npm install
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```

4. Close other programs, plug in a laptop, and run one line per engine. Change the paths to where you installed them, and `my-pc` to a name for your device:

   ```powershell
   .\bench\measure.ps1 godot -Results results\devices\my-pc
   .\bench\measure.ps1 renpy -Results results\devices\my-pc -Command 'C:\renpy\renpy.exe'
   .\bench\measure.ps1 unity -Results results\devices\my-pc -Command 'C:\Program Files\Unity\Hub\Editor\6000.7.1f1\Editor\Unity.exe'
   .\bench\measure.ps1 unreal -Results results\devices\my-pc -Command 'C:\Program Files\Epic Games\UE_5.9\Engine\Build\BatchFiles\RunUAT.bat'
   .\bench\measure.ps1 gamemaker -Results results\devices\my-pc
   ```

   Each line builds the game, measures it and writes one file with your processor and graphics card in it. The stress test opens the game by itself: do not touch the PC until it is done.

5. Share the folder `results/devices/my-pc` in a pull request. If a step fails, send the lines with the error instead.

## Roadmap

The engines that need the least setup come first. Each step ends with something that works.

| Version | What it brings | Status |
| :---: | :--- | :--- |
| **0.1** | Design, engine choice and plan | Done |
| **0.2** | Shared rules and images, **Godot** version, stress test, measuring script | Done |
| **0.3** | **Ren'Py** version | Done |
| **0.4** | **GameMaker** version | Done |
| **0.5** | **Unreal Engine** version | Done |
| **0.6** | **Unity** version | Done |
| **0.7** | Frames per second in every stress test, and a trial run of all five engines on one machine | Done |
| **1.0** | First results: all five engines measured on the same machine, without a graphics card | Done |
| **1.1** | A stress test that finds the limit of every engine, and size, startup, memory and build time for all five | Done |
| **Next** | Results from different devices with graphics cards | Help wanted |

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

### Unity

Open `engines/unity` in Unity 6000.7.1f1 and press Play. [Its own page](engines/unity/README.md) has more. The rules can be tested without Unity:

| Command | What it does |
| :--- | :--- |
| `dotnet run --project engines/unity/Tests~/Logic -- shared/rules-cases.json` | Runs the tests |

### Building Unity and Unreal Engine on GitHub

These two engines need an account. The workflows read it from repository secrets, so nobody has to install an editor of many gigabytes. No secret is stored in this repository: in your own copy, you add your own under **Settings > Secrets and variables > Actions**.

| Secret | Used by | How to get it |
| :--- | :--- | :--- |
| `UNITY_EMAIL` | **Unity** | The e-mail address of your Unity account |
| `UNITY_PASSWORD` | **Unity** | The password of that account. An account that signs in with Apple or Google needs a password too, and two-step sign-in must be off. A separate account for this is safest |
| `EPIC_GHCR_TOKEN` | **Unreal build** | Link your GitHub account to Epic Games at [unrealengine.com](https://www.unrealengine.com/account/connections) and accept the invitation to the EpicGames organization. Then make a [classic token](https://github.com/settings/tokens/new?scopes=read:packages&description=Unreal%20image) with only `read:packages` |

Then open **Actions**, choose the workflow and press **Run workflow**. Unity takes about 20 minutes and Unreal Engine about an hour. The Unity build gets a free Personal license for as long as it runs, so its [terms](https://unity.com/legal) apply to you.

**The same Unity build on your own computer** needs only Docker. Put the two values in your shell, never in a file of this project:

```bash
read -r  -p "Unity e-mail: "  UNITY_EMAIL
read -rs -p "Unity password: " UNITY_PASSWORD
export UNITY_EMAIL UNITY_PASSWORD
docker run --rm --shm-size=2g --env UNITY_EMAIL --env UNITY_PASSWORD --volume "$PWD:/repo" \
  unityci/editor:ubuntu-6000.7.1f1-webgl-4 bash /repo/.github/actions/unity/build.sh WebGL:Web
```

For Windows and Linux programs, use the image `ubuntu-6000.7.1f1-windows-mono-4` with `StandaloneWindows64:Windows StandaloneLinux64:Linux`. The result is in `build/unity/`.

### Measuring

See [Measure on your own device](#measure-on-your-own-device). The comparison page shows the files directly in `results/`.

## Architecture

Each engine gets its own native project, written the way that engine expects. They share test cases, images and a font, not code. Every engine carries an exact copy of the shared files, because it can only package what is inside its own project. A shared code library would mean less work, but it would hide the differences this project is about.

```mermaid
flowchart LR
  shared["shared/<br>rules cases, theme, images"] --> unity["Unity<br>C#"]
  shared --> unreal["Unreal Engine<br>C++"]
  shared --> godot["Godot<br>GDScript"]
  shared --> gamemaker["GameMaker<br>GML"]
  shared --> renpy["Ren'Py<br>Python"]
  unity --> bench["bench/<br>same machine, same test"]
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
bench/         # Measuring scripts and how to build each engine
docs/          # Design, plans, badges, screenshots
results/       # One file of measurements per engine, and devices/ for more devices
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
└── unity/     # Assets/Scripts/Logic/ has the rules, Assets/Scripts/App/ shows them
```

The full reasoning is in the [design](docs/design.md), and the steps to the first engine are in the [plan for 0.2](docs/plans/0.2-godot.md).

## Support

<p align="center">Did this help you choose? You can support the project.</p>

<p align="center">
  <a href="https://github.com/sponsors/celikgumusdag"><img src="docs/sponsor.svg" alt="Sponsor me" width="180"></a>
</p>
