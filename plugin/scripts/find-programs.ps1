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
