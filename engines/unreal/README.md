# Unreal Engine version

The Linux version is packaged, started and played on GitHub by the workflow **Unreal build**. The Windows version has not been built yet.

## First run on Windows

1. Install Visual Studio with the workload "Game development with C++".
2. Install Unreal Engine 5.9 with the Epic Games Launcher.
3. Clone the repository: `git clone https://github.com/celikgumusdag/game-engine-arena.git`
4. Build the package from the root of the repository. The path of `RunUAT.bat` depends on where Unreal is installed:

   ```powershell
   .\bench\measure.ps1 unreal -Results results\devices\my-pc -Command 'C:\Program Files\Epic Games\UE_5.9\Engine\Build\BatchFiles\RunUAT.bat'
   ```

   It builds, starts and measures the game. The first build takes long.
5. If it fails, copy the lines that contain `error`.

To play or change it, open `GameEngineArena.uproject`.

## Test the rules

They are standard C++ and need no engine:

```bash
g++ -std=c++20 -O2 -o engines/unreal/Tests/run engines/unreal/Tests/run.cpp
engines/unreal/Tests/run shared/rules-cases.json
```
