<#
.SYNOPSIS
  Runs one Unity job on this project: level, scene, test, build, autopilot, play or open.

.DESCRIPTION
  Refuses to start while this project is open in Unity or while Blender is rendering, because two heavy jobs
  at once make both slow and can damage the project cache. The log of each job is in Logs/. A job that takes longer
  than -LimitMinutes is stopped.

  level is the one that ends each step: it builds the game, lets the bot win it out of sight and leaves it ready to play.
  The bot plays on a desktop of its own that is never shown, so it takes no window, keyboard or mouse. -Measure repeats
  its game at the resolution of the screen, without pictures, to measure the speed.

  -Burst <second> makes the bot take 12 pictures in a row, 1/12 of a second apart, to look at the movement.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File Tools\unity.ps1 -Action level
#>
param(
  [Parameter(Mandatory = $true)][ValidateSet('level', 'scene', 'test', 'build', 'autopilot', 'play', 'open')][string]$Action,
  [ValidateSet('win', 'lose')][string]$Bot = 'win',
  [string]$Zone = 'Room01',
  [ValidateRange(-1, 120)][double]$Burst = -1,
  [switch]$Measure,
  [ValidateRange(0.01, 600)][double]$LimitMinutes = 60
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)   # accents
$project = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$logs = Join-Path $project 'Logs'
$build = Join-Path $project 'Builds\Windows\Game.exe'
$botBuild = Join-Path $project 'Builds\Autopilot\Game.exe'

function Stop-WithMessage([string]$message, [int]$code = 1) { [Console]::Error.WriteLine($message); exit $code }

function Find-Unity {
  if ($env:UNITY_EXE -and (Test-Path -LiteralPath $env:UNITY_EXE)) { return $env:UNITY_EXE }
  $version = ([regex]::Match([IO.File]::ReadAllText("$project\ProjectSettings\ProjectVersion.txt"), 'm_EditorVersion: (\S+)')).Groups[1].Value
  $roots = @("$env:ProgramFiles\Unity\Hub\Editor")
  $custom = "$env:APPDATA\UnityHub\secondaryInstallPath.json"
  if (Test-Path -LiteralPath $custom) {
    $folder = Get-Content -LiteralPath $custom -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($folder) { $roots += [string]$folder }
  }
  foreach ($root in $roots) {
    $exe = Join-Path $root "$version\Editor\Unity.exe"
    if (Test-Path -LiteralPath $exe) { return $exe }
  }
  $family = ($version -split '\.')[0..1] -join '.'
  foreach ($root in $roots) {
    $exe = Get-ChildItem -Path (Join-Path $root "$family.*\Editor\Unity.exe") -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1
    if ($exe) { return $exe.FullName }
  }
  Stop-WithMessage "No encuentro Unity $version. Instálalo desde Unity Hub o indica su ruta en la variable UNITY_EXE."
}

function Assert-Free {
  # Unity keeps this file locked while the project is open. A leftover file from a crash can be opened.
  $lock = Join-Path $project 'Temp\UnityLockfile'
  if (Test-Path -LiteralPath $lock) {
    try { [IO.File]::Open($lock, 'Open', 'ReadWrite', 'None').Close() }
    catch { Stop-WithMessage 'Este juego ya está abierto en Unity. Guarda tu trabajo, cierra esa ventana de Unity y repite la orden.' 3 }
  }
  if (Get-Process -Name blender -ErrorAction SilentlyContinue) { Stop-WithMessage 'Blender está abierto y puede ser de otro proyecto. No lo cierres sin guardar: espera a que termine, o guarda ese trabajo y ciérralo. Después repite la orden.' 3 }
}

# Runs Unity and returns its exit code. Start-Process -Wait would also wait for the helpers that Unity leaves running.
function Start-Unity([string]$name, [string[]]$arguments) {
  Assert-Free
  [IO.Directory]::CreateDirectory($logs) | Out-Null
  $log = Join-Path $logs "$name.log"
  $all = @('-batchmode', '-projectPath', "`"$project`"", '-logFile', "`"$log`"") + $arguments
  $process = Start-Process -FilePath (Find-Unity) -ArgumentList $all -PassThru -WindowStyle Hidden
  $null = $process.Handle   # Windows PowerShell only keeps the exit code when the handle was read
  if (-not $process.WaitForExit([int]($LimitMinutes * 60000))) {
    # Only the Unity that this script started, with its helpers.
    & "$env:SystemRoot\System32\taskkill.exe" /PID $process.Id /T /F | Out-Null
    Stop-WithMessage "Unity no terminó '$name' en $LimitMinutes minutos y se detuvo. Mira Logs/$name.log. Si solo iba lento, repite con -LimitMinutes y un número mayor." 4
  }
  return $process.ExitCode
}

function Stop-WithLog([string]$name, [int]$code) {
  $log = Join-Path $logs "$name.log"
  if (Test-Path -LiteralPath $log) { Select-String -LiteralPath $log -Pattern 'error CS|Exception|Build Failed|No valid Unity|license' | Select-Object -First 15 | ForEach-Object { $_.Line } }
  Stop-WithMessage "Unity terminó con el código $code en '$name'. Registro: Logs/$name.log"
}

function Invoke-Unity([string]$name, [string[]]$arguments) {
  $code = Start-Unity $name $arguments
  if ($code -ne 0) { Stop-WithLog $name $code }
  Write-Output "Listo: $name. Registro: Logs/$name.log"
}

function Invoke-Tests([string]$mode) {
  $results = Join-Path $logs "$mode-results.xml"
  # An old report must never pass for a new one.
  [IO.Directory]::CreateDirectory($logs) | Out-Null
  [IO.File]::WriteAllText($results, '')
  # -quit would close Unity before the tests run.
  $code = Start-Unity "test-$mode" @('-runTests', '-testPlatform', $mode, '-testResults', "`"$results`"")
  # Unity also ends with an error code when a test fails, so the report is read before looking at the code.
  $content = [IO.File]::ReadAllText($results)
  if (-not $content) { Stop-WithLog "test-$mode" $code }
  $report = [xml]$content
  $run = $report.'test-run'
  Write-Output "${mode}: $($run.passed) bien, $($run.failed) mal, $($run.total) en total"
  foreach ($case in $report.SelectNodes('//test-case[@result="Failed"]')) {
    $reason = $case.SelectSingleNode('failure/message')
    $text = if ($reason) { ($reason.InnerText.Trim() -replace '\s*\r?\n\s*', ' | ') } else { 'sin mensaje' }
    Write-Output "  MAL  $($case.GetAttribute('fullname')): $text"
  }
  if ([int]$run.total -eq 0) { Write-Output '  No se encontró ninguna prueba.' }
  if ($code -ne 0 -or [int]$run.failed -gt 0 -or [int]$run.total -eq 0) { $script:testsFailed = $true }
}

# Starts a program on a desktop that nobody sees, waits for it and tells how much memory it used.
$hiddenPlayer = @"
using System; using System.ComponentModel; using System.Runtime.InteropServices; using System.Text;
public static class HiddenPlayer {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Startup {
    public int size; public string reserved, desktop, title; public int x, y, width, height, columns, rows, fill, flags;
    public short show, reserved2; public IntPtr reserved3, input, output, error; }
  [StructLayout(LayoutKind.Sequential)] struct Started { public IntPtr process, thread; public int processId, threadId; }
  [StructLayout(LayoutKind.Sequential)] struct Memory { public int size, faults; public UIntPtr peak, now, a, b, c, d, e, f; }
  [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr CreateDesktop(string name, IntPtr device, IntPtr mode, int flags, uint access, IntPtr security);
  [DllImport("user32.dll")] static extern bool CloseDesktop(IntPtr desktop);
  [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool CreateProcess(string file, StringBuilder line, IntPtr a, IntPtr b, bool inherit, int flags, IntPtr environment, string folder, ref Startup startup, out Started started);
  [DllImport("kernel32.dll")] static extern int WaitForSingleObject(IntPtr handle, int milliseconds);
  [DllImport("kernel32.dll")] static extern bool GetExitCodeProcess(IntPtr process, out int code);
  [DllImport("kernel32.dll")] static extern bool TerminateProcess(IntPtr process, int code);
  [DllImport("kernel32.dll")] static extern bool K32GetProcessMemoryInfo(IntPtr process, ref Memory memory, int size);
  [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
  public static long PeakBytes;
  public static bool TimedOut;
  public static int Run(string file, string arguments, bool hidden, int limit) {
    PeakBytes = 0; TimedOut = false;
    var startup = new Startup(); startup.size = Marshal.SizeOf(startup);
    IntPtr desktop = IntPtr.Zero;
    if (hidden) {
      string name = "XeroGamesBot" + System.Diagnostics.Process.GetCurrentProcess().Id;
      desktop = CreateDesktop(name, IntPtr.Zero, IntPtr.Zero, 0, 0x10000000, IntPtr.Zero);
      if (desktop == IntPtr.Zero) throw new Win32Exception();
      startup.desktop = name;
    } else { startup.flags = 1; startup.show = 4; }  // shown without taking the keyboard
    try {
      Started started;
      if (!CreateProcess(file, new StringBuilder("\"" + file + "\" " + arguments), IntPtr.Zero, IntPtr.Zero, false, 0x08000000, IntPtr.Zero, System.IO.Path.GetDirectoryName(file), ref startup, out started)) throw new Win32Exception();
      if (WaitForSingleObject(started.process, limit) != 0) { TimedOut = true; TerminateProcess(started.process, 1); WaitForSingleObject(started.process, 5000); }
      var memory = new Memory(); memory.size = Marshal.SizeOf(memory);
      if (K32GetProcessMemoryInfo(started.process, ref memory, memory.size)) PeakBytes = (long)memory.peak.ToUInt64();
      int code; GetExitCodeProcess(started.process, out code);
      CloseHandle(started.thread); CloseHandle(started.process);
      return code;
    } finally { if (desktop != IntPtr.Zero) CloseDesktop(desktop); }
  }
}
"@

# Plays the bot version once. Its report is written by the game; an old one is emptied first.
function Invoke-Bot([string]$report, [string[]]$arguments) {
  if (-not ('HiddenPlayer' -as [type])) { Add-Type -TypeDefinition $hiddenPlayer }
  $path = Join-Path $shots $report
  $line = (@('-autopilot', $Bot, '-zone', $Zone, '-shots', "`"$shots`"") + $arguments) -join ' '
  $text = ''
  # Some computers cannot draw on a hidden desktop. Then it plays in a small window that does not take the keyboard.
  foreach ($way in @(@{ Hidden = $true; Extra = '' }, @{ Hidden = $false; Extra = ' -screen-width 640 -screen-height 360 -screen-fullscreen 0' })) {
    [IO.File]::WriteAllText($path, '')
    try { $code = [HiddenPlayer]::Run($botBuild, $line + $way.Extra, $way.Hidden, 240000) } catch { $code = 1 }
    $text = [IO.File]::ReadAllText($path)
    if ($text -or [HiddenPlayer]::TimedOut -or $Measure) { break }
  }
  if ([HiddenPlayer]::TimedOut) { Stop-WithMessage 'El bot no terminó en 4 minutos.' }
  if ($text) { Write-Output $text } else { Write-Output "El bot no escribió Docs/capturas/$report." }
  Write-Output "Memoria máxima: $([Math]::Round([HiddenPlayer]::PeakBytes / 1MB)) MB"
  if ($code -ne 0 -or -not $text) { Stop-WithMessage "El bot no logró '$Bot' sin errores en $Zone (código $code)." }
}

$builder = @('-quit', '-executeMethod', 'Game.EditorTools.PlayerBuild.Windows')
$shots = Join-Path $project 'Docs\capturas'
$window = @('-screen-width', '1280', '-screen-height', '720', '-screen-fullscreen', '0')
[IO.Directory]::CreateDirectory($shots) | Out-Null

switch ($Action) {
  'level' {
    # Both versions in one start of Unity, which is the slow part.
    Invoke-Unity 'level' ($builder + @('-buildOutput', "`"$build`"", '-autopilotOutput', "`"$botBuild`""))
    Invoke-Bot "autopilot-$Zone-$Bot.json" $window
    Write-Output 'Listo: el nivel se puede jugar y ganar.'
  }
  'scene' { Invoke-Unity 'scene' @('-quit', '-executeMethod', 'Game.EditorTools.SceneBuilder.BuildAll') }
  'test' {
    $script:testsFailed = $false
    Invoke-Tests 'EditMode'
    Invoke-Tests 'PlayMode'
    if ($script:testsFailed) { Stop-WithMessage 'Hay pruebas que fallan.' }
  }
  'build' { Invoke-Unity 'build' ($builder + @('-buildOutput', "`"$build`"")) }
  'play' {
    if (-not (Test-Path -LiteralPath $build)) { Stop-WithMessage 'Todavía no hay una versión para jugar. Ejecuta antes la acción build.' }
    if (@(Get-Process -Name Game -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $build }).Count) { Write-Output 'El juego ya está abierto.'; break }
    # Always a window. Without this, the game would open as it was closed the last time.
    Start-Process -FilePath $build -ArgumentList $window
  }
  'autopilot' {
    Invoke-Unity 'build-autopilot' ($builder + @('-autopilotOutput', "`"$botBuild`""))
    if ($Measure) { Invoke-Bot "autopilot-$Zone-$Bot-pantalla.json" @('-measure') }
    else {
      if ($Burst -ge 0) { $window += @('-burst', $Burst.ToString([Globalization.CultureInfo]::InvariantCulture)) }
      Invoke-Bot "autopilot-$Zone-$Bot.json" $window
    }
    Write-Output "Listo: el bot completó '$Bot' en $Zone. Capturas en Docs/capturas."
  }
  'open' { Assert-Free; Start-Process -FilePath (Find-Unity) -ArgumentList @('-projectPath', "`"$project`""); Write-Output 'Unity se está abriendo. La primera vez tarda varios minutos.' }
}
