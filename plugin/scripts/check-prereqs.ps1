<#
.SYNOPSIS
  Reports which programs of the flow are installed. It installs nothing.

.PARAMETER Json
  Prints JSON instead of a table.
.PARAMETER Open
  Opens the official download page of one program in the browser.
#>
param(
  [switch]$Json,
  [ValidateSet('claude', 'unityhub', 'unity', 'blender', 'python', 'git', 'ffmpeg')][string]$Open
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)   # accents

$pages = @{
  claude   = 'https://code.claude.com/docs/en/setup'
  unityhub = 'https://unity.com/download'
  unity    = 'https://unity.com/releases/editor/archive'
  blender  = 'https://www.blender.org/download/'
  python   = 'https://www.python.org/downloads/windows/'
  git      = 'https://git-scm.com/downloads/win'
  ffmpeg   = 'https://ffmpeg.org/download.html'
}
if ($Open) { Start-Process $pages[$Open]; Write-Output "Página abierta: $($pages[$Open])"; exit 0 }

. (Join-Path $PSScriptRoot 'find-programs.ps1')

function New-Row([string]$id, [string]$name, [string]$found, [bool]$ok, [string]$why, [bool]$optional = $false) {
  return [pscustomobject]@{ id = $id; programa = $name; listo = $ok; opcional = $optional; encontrado = $(if ($found) { $found } else { 'no' }); para = $why; pagina = $pages[$id] }
}

$claude = Get-ToolVersion 'claude' @('--version')
$git = Get-ToolVersion 'git' @('--version')
$ffmpeg = (Get-ToolVersion 'ffmpeg' @('-version')) -replace '^ffmpeg version (\S+).*$', '$1'
$python = Find-Python
$hub = Find-UnityHub
$unity = @(Find-UnityEditors | Where-Object { $_.Version -like '6000.7.*' } | Select-Object -First 1)
$blender = Find-Blender

$rows = @(
  (New-Row 'claude' 'Claude Code' $claude ([bool]$claude) 'El asistente que construye el juego contigo')
  (New-Row 'unityhub' 'Unity Hub' $hub ([bool]$hub) 'Instala Unity y guarda tu licencia')
  (New-Row 'unity' 'Unity 6.7 LTS' $(if ($unity) { $unity[0].Version }) ([bool]$unity) 'El programa donde vive el juego')
  (New-Row 'blender' 'Blender 5.2' $(if ($blender) { $blender.Version }) ([bool]($blender -and $blender.Version -like '5.2*')) 'Crea los modelos y las imágenes')
  (New-Row 'python' 'Python 3' $(if ($python) { $python.Version }) ([bool]$python) 'Ejecuta las herramientas de arte y sonido')
  (New-Row 'git' 'Git' $git ([bool]$git) 'Guarda cada avance para poder volver atrás')
  (New-Row 'ffmpeg' 'ffmpeg' $ffmpeg ([bool]$ffmpeg) 'Solo si usas un video de referencia' $true)
)
if ($Json) { $rows | ConvertTo-Json -Depth 3; exit 0 }
$rows | Format-Table @{ L = 'Programa'; E = { $_.programa } }, @{ L = 'Listo'; E = { if ($_.listo) { 'sí' } elseif ($_.opcional) { 'opcional' } else { 'FALTA' } } }, @{ L = 'Encontrado'; E = { $_.encontrado } }, @{ L = 'Para qué sirve'; E = { $_.para } } -AutoSize | Out-String -Width 200
