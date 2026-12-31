<#
.SYNOPSIS
  Builds one engine's Windows version, measures it and writes results/<engine>.json.
.EXAMPLE
  .\bench\measure.ps1 godot
.EXAMPLE
  .\bench\measure.ps1 godot -Command 'C:\Tools\Godot_v4.8-stable_win64.exe'
#>
param(
  [Parameter(Mandatory)] [string] $Engine,
  # The engine's program, when it is not on the PATH.
  [string] $Command,
  # Where the result goes. The default is the folder the comparison page reads.
  [string] $Results = 'results'
)
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

$config = (Get-Content bench/engines.json -Raw | ConvertFrom-Json).$Engine
if (-not $config) { throw "bench/engines.json has no engine '$Engine'." }
if (-not $Command) { $Command = $config.command }
$settings = (Get-Content shared/theme.json -Raw | ConvertFrom-Json).stress
# The games read these two variables. They write their numbers into the output folder.
$data = Join-Path ([IO.Path]::GetTempPath()) "arena-$Engine"
New-Item -ItemType Directory -Force $data | Out-Null
$env:ARENA_OUTPUT = $data

function Get-Median([double[]] $Values) {
  $sorted = @($Values | Sort-Object)
  $middle = [math]::Floor($sorted.Count / 2)
  if ($sorted.Count % 2) { $sorted[$middle] } else { ($sorted[$middle - 1] + $sorted[$middle]) / 2 }
}

function Wait-ForFile([string] $Path, [System.Diagnostics.Process] $Process, [int] $Seconds) {
  $clock = [System.Diagnostics.Stopwatch]::StartNew()
  while (-not (Test-Path $Path)) {
    if ($Process.HasExited) { throw 'The game closed before it was ready.' }
    if ($clock.Elapsed.TotalSeconds -gt $Seconds) { $Process.Kill(); throw "No $Path after $Seconds seconds." }
    Start-Sleep -Milliseconds 5
  }
}

Write-Host "Building $Engine..."
foreach ($path in $config.clean) { if (Test-Path $path) { Remove-Item $path -Recurse -Force } }
New-Item -ItemType Directory -Force $config.create, $Results | Out-Null
$clock = [System.Diagnostics.Stopwatch]::StartNew()
$folder = Split-Path (Get-Command $Command).Source
$arguments = $config.build -replace '\{home\}', $folder -replace '\{root\}', (Get-Location).Path | ForEach-Object { "`"$_`"" }
$build = Start-Process $Command -ArgumentList $arguments -NoNewWindow -PassThru
# Reading the handle once keeps the exit code available.
$null = $build.Handle
$build.WaitForExit()
$buildSeconds = $clock.Elapsed.TotalSeconds
if ($config.archive -and $build.ExitCode -eq 0) { Expand-Archive $config.archive $config.output -Force }
$program = Join-Path (Resolve-Path $config.output) $config.program
if ($build.ExitCode -ne 0 -or -not (Test-Path $program)) { throw "The build failed with code $($build.ExitCode)." }

$zip = Join-Path ([IO.Path]::GetTempPath()) "$Engine-arena.zip"
Compress-Archive -Path (Join-Path $config.output '*') -DestinationPath $zip -Force
$packageBytes = (Get-Item $zip).Length
Remove-Item $zip

Write-Host 'Measuring startup and memory...'
$ready = Join-Path $data 'ready.json'
$env:ARENA_MODE = 'ready'
$startups = foreach ($run in 1..$settings.runs) {
  if (Test-Path $ready) { Remove-Item $ready }
  $clock = [System.Diagnostics.Stopwatch]::StartNew()
  $game = Start-Process $program -PassThru
  Wait-ForFile $ready $game 60
  $clock.Elapsed.TotalMilliseconds
  if ($run -eq $settings.runs) {
    Start-Sleep -Seconds 10
    $game.Refresh()
    $memoryBytes = $game.WorkingSet64
  }
  $game.Kill()
  $game.WaitForExit()
}
$version = (Get-Content $ready -Raw | ConvertFrom-Json).engine

Write-Host 'Running the stress test. Leave the PC alone until it is done...'
$env:ARENA_MODE = 'stress'
$stress = Join-Path $data 'stress.json'
if (Test-Path $stress) { Remove-Item $stress }
$game = Start-Process $program -PassThru
$null = $game.Handle
if (-not $game.WaitForExit(30 * 60 * 1000)) { $game.Kill(); throw 'The stress test took over 30 minutes.' }
Remove-Item Env:ARENA_MODE, Env:ARENA_OUTPUT
$run = Get-Content $stress -Raw | ConvertFrom-Json
$scores = @($run.scores)

$system = Get-CimInstance Win32_OperatingSystem
$result = [ordered]@{
  engine       = $Engine
  version      = $version
  date         = (Get-Date).ToString('yyyy-MM-dd')
  machine      = [ordered]@{
    cpu     = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name.Trim()
    gpu     = @(Get-CimInstance Win32_VideoController | ForEach-Object Name) -join ', '
    memory  = [math]::Round($system.TotalVisibleMemorySize / 1MB)
    windows = "$($system.Caption) $($system.Version)"
  }
  stressScore  = Get-Median $scores
  stressRuns   = $scores
  # Every step of the last run: how many marks, and how many frames per second.
  stressCounts = @($run.counts)
  stressFps    = @($run.fps)
  packageBytes = $packageBytes
  startupMs    = [math]::Round((Get-Median $startups))
  memoryBytes  = $memoryBytes
  buildSeconds = [math]::Round($buildSeconds, 1)
  linesOfCode  = [int](node bench/count-lines.mjs $Engine)
}
$file = Join-Path $Results "$Engine.json"
[IO.File]::WriteAllText((Join-Path (Get-Location) $file), ($result | ConvertTo-Json -Depth 4) + "`n")
Write-Host "Saved $file"
$result | ConvertTo-Json -Depth 4
