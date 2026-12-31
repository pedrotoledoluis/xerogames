<#
.SYNOPSIS
  Finds the programs of the flow. Loaded by check-prereqs.ps1. It starts no editor window.
#>

function Get-ToolVersion([string]$name, [string[]]$arguments) {
  $command = Get-Command $name -CommandType Application, ExternalScript -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $command) { return $null }
  try {
    $ErrorActionPreference = 'Continue'
    # All the output is read first: cutting it short would stop the program with an error code.
    $line = @(& $command.Source @arguments 2>$null)[0]
    if ($LASTEXITCODE -eq 0 -and $line) { return ([string]$line).Trim() }
  } catch { }
  return $null
}

# Windows ships a fake python.exe that only opens the store, so the version must really answer.
function Find-Python {
  foreach ($name in @('python', 'py', 'python3')) {
    $version = Get-ToolVersion $name @('--version')
    if ($version -match '^Python (3\.\d+\S*)') { return [pscustomobject]@{ Command = $name; Version = $Matches[1] } }
  }
  return $null
}

function Find-UnityHub {
  $paths = @("$env:ProgramFiles\Unity Hub\Unity Hub.exe", "$env:LOCALAPPDATA\Programs\Unity Hub\Unity Hub.exe")
  foreach ($key in @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*')) {
    foreach ($entry in @(Get-ItemProperty $key -ErrorAction SilentlyContinue | Where-Object { $_.PSObject.Properties['DisplayName'] -and $_.DisplayName -like 'Unity Hub*' })) {
      return "instalado $(if ($entry.PSObject.Properties['DisplayVersion']) { $entry.DisplayVersion })".Trim()
    }
  }
  foreach ($path in $paths) { if (Test-Path -LiteralPath $path) { return 'instalado' } }
  if (Get-Command Get-AppxPackage -ErrorAction SilentlyContinue) {
    $package = Get-AppxPackage -Name '*Unity*Hub*' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($package) { return "instalado $($package.Version)" }
  }
  return $null
}

function Find-UnityEditors {
  $roots = @("$env:ProgramFiles\Unity\Hub\Editor")
  $custom = "$env:APPDATA\UnityHub\secondaryInstallPath.json"
  if (Test-Path -LiteralPath $custom) {
    $folder = Get-Content -LiteralPath $custom -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($folder) { $roots += [string]$folder }
  }
  foreach ($root in $roots) {
    foreach ($dir in @(Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending)) {
      $exe = Join-Path $dir.FullName 'Editor\Unity.exe'
      if (Test-Path -LiteralPath $exe) { [pscustomobject]@{ Version = $dir.Name; Path = $exe } }
    }
  }
}

function Find-Blender {
  $candidates = @()
  if ($env:BLENDER) { $candidates += $env:BLENDER }
  $candidates += @(Get-ChildItem -Path "$env:ProgramFiles\Blender Foundation\Blender *\blender.exe" -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | ForEach-Object { $_.FullName })
  $command = Get-Command blender -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($command) { $candidates += $command.Source }
  $found = @(foreach ($path in $candidates) {
      if (Test-Path -LiteralPath $path) { [pscustomobject]@{ Version = (Get-Item -LiteralPath $path).VersionInfo.ProductVersion; Path = $path } }
    })
  $preferred = $found | Where-Object { $_.Version -like '5.2*' } | Select-Object -First 1
  if ($preferred) { return $preferred }
  return $found | Select-Object -First 1
}

function Find-Browser {
  foreach ($path in @('Google\Chrome\Application\chrome.exe', 'Microsoft\Edge\Application\msedge.exe')) {
    foreach ($root in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)) {
      if ($root -and (Test-Path -LiteralPath "$root\$path")) { return "$(($path -split '\\')[1]) $((Get-Item -LiteralPath "$root\$path").VersionInfo.ProductVersion)" }
    }
  }
  return $null
}

# The Epic launcher writes there the engines that it installed.
function Find-Unreal {
  $list = "$env:ProgramData\Epic\UnrealEngineLauncher\LauncherInstalled.dat"
  if (Test-Path -LiteralPath $list) {
    $engine = ([IO.File]::ReadAllText($list) | ConvertFrom-Json).InstallationList | Where-Object { $_.AppName -match '^UE_5' } | Sort-Object AppName -Descending | Select-Object -First 1
    if ($engine -and (Test-Path -LiteralPath $engine.InstallLocation)) { return "$($engine.AppName -replace '^UE_', '') en $($engine.InstallLocation)" }
  }
  $found = Get-ChildItem -Path "$env:ProgramFiles\Epic Games\UE_5*" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
  if ($found) { return "$($found.Name -replace '^UE_', '') en $($found.FullName)" }
  return $null
}

# What Epic recommends: 32 GB of memory and 8 GB in the graphics card. Epic gives no number for the disk; 100 GB is a margin of this course.
# https://dev.epicgames.com/documentation/en-us/unreal-engine/hardware-and-software-specifications-for-unreal-engine
function Find-UnrealComputer {
  # Windows reports a little less than what is installed, so the limits leave some room.
  $memory = [Math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
  $cards = @(Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*' -ErrorAction SilentlyContinue | Where-Object { $_.PSObject.Properties['HardwareInformation.qwMemorySize'] } | ForEach-Object { [Math]::Round($_.'HardwareInformation.qwMemorySize' / 1GB) })
  $card = [int]($cards | Measure-Object -Maximum).Maximum
  $free = [int]([Math]::Floor((Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | Measure-Object FreeSpace -Maximum).Maximum / 1GB))
  [pscustomobject]@{ Id = 'memoria'; Name = 'Memoria'; Found = "$memory GB"; Ok = $memory -ge 31; Why = 'Epic recomienda 32 GB' }
  [pscustomobject]@{ Id = 'video'; Name = 'Memoria de la tarjeta gráfica'; Found = "$card GB"; Ok = $card -ge 8; Why = 'Epic recomienda 8 GB o más' }
  [pscustomobject]@{ Id = 'disco'; Name = 'Espacio libre'; Found = "$free GB en el disco con más lugar"; Ok = $free -ge 100; Why = 'Unreal y un juego ocupan mucho: el curso pide 100 GB libres' }
}
