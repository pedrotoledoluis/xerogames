<#
.SYNOPSIS
  Reports which programs of the flow are installed, only for the technology of the game. It installs nothing.

.PARAMETER Tech
  unity, navegador or unreal. With -Game it is read from Docs/estado.md, and a game that does not say it is Unity.

.PARAMETER Json
  Prints JSON instead of a table.
.PARAMETER Open
  Opens the official download page of one program in the browser.
#>
param(
  [switch]$Json,
  [ValidateSet('unity', 'navegador', 'unreal')][string]$Tech = 'unity',
  [string]$Game = '',
  [ValidateSet('unityhub', 'unity', 'blender', 'python', 'git', 'ffmpeg', 'node', 'edge', 'unreal')][string]$Open
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)   # accents

$pages = @{
  unityhub = 'https://unity.com/download'
  unity    = 'https://unity.com/releases/editor/archive'
  blender  = 'https://www.blender.org/download/'
  python   = 'https://www.python.org/downloads/windows/'
  git      = 'https://git-scm.com/downloads/win'
  ffmpeg   = 'https://ffmpeg.org/download.html'
  node     = 'https://nodejs.org/en/download'
  edge     = 'https://www.microsoft.com/edge/download'
  unreal   = 'https://www.unrealengine.com/download'
}
if ($Open) { Start-Process $pages[$Open]; Write-Output "Página abierta: $($pages[$Open])"; exit 0 }

. (Join-Path $PSScriptRoot 'find-programs.ps1')
. (Join-Path $PSScriptRoot 'course.ps1')
if ($Game) { $Tech = Get-GameTech $Game }

function New-Row([string]$id, [string]$name, [string]$found, [bool]$ok, [string]$why, [bool]$optional = $false) {
  return [pscustomobject]@{ id = $id; programa = $name; listo = $ok; opcional = $optional; encontrado = $(if ($found) { $found } else { 'no' }); para = $why; pagina = $pages[$id] }
}

# Each program is looked for only when the technology uses it.
$rows = @(
  $git = Get-ToolVersion 'git' @('--version')
  if ($Tech -eq 'unity') {
    $hub = Find-UnityHub
    $unity = @(Find-UnityEditors | Where-Object { $_.Version -like '6000.7.*' } | Select-Object -First 1)
    New-Row 'unityhub' 'Unity Hub' $hub ([bool]$hub) 'Instala Unity y guarda tu licencia'
    New-Row 'unity' 'Unity 6.7 LTS' $(if ($unity) { $unity[0].Version }) ([bool]$unity) 'El programa donde vive el juego'
  }
  if ($Tech -eq 'navegador') {
    $node = Get-ToolVersion 'node' @('--version')
    $browser = Find-Browser
    New-Row 'node' 'Node.js 20 o más nuevo' $node ($node -match '^v(\d+)' -and [int]$Matches[1] -ge 20) 'Arma el juego en un solo archivo'
    New-Row 'edge' 'Chrome o Edge' $browser ([bool]$browser) 'Abre el juego y lo prueba sin mostrarlo'
  }
  if ($Tech -eq 'unreal') {
    $engine = Find-Unreal
    New-Row 'unreal' 'Unreal Engine 5' $engine ([bool]$engine) 'El programa donde vive el juego'
    Find-UnrealComputer | ForEach-Object { New-Row $_.Id $_.Name $_.Found $_.Ok $_.Why }
  }
  if ($Tech -ne 'navegador') {
    $blender = Find-Blender
    New-Row 'blender' 'Blender 5.2' $(if ($blender) { $blender.Version }) ([bool]($blender -and $blender.Version -like '5.2*')) 'Crea los modelos y las imágenes' ($Tech -eq 'unreal')
    $python = Find-Python
    New-Row 'python' 'Python 3' $(if ($python) { $python.Version }) ([bool]$python) 'Ejecuta las herramientas de arte y sonido' ($Tech -eq 'unreal')
  }
  New-Row 'git' 'Git' $git ([bool]$git) 'Guarda cada avance para poder volver atrás'
  $ffmpeg = (Get-ToolVersion 'ffmpeg' @('-version')) -replace '^ffmpeg version (\S+).*$', '$1'
  New-Row 'ffmpeg' 'ffmpeg' $ffmpeg ([bool]$ffmpeg) 'Solo si usas un video de referencia' $true
)
if ($Json) { $rows | ConvertTo-Json -Depth 3; exit 0 }
$rows | Format-Table @{ L = 'Programa'; E = { $_.programa } }, @{ L = 'Listo'; E = { if ($_.listo) { 'sí' } elseif ($_.opcional) { 'opcional' } else { 'FALTA' } } }, @{ L = 'Encontrado'; E = { $_.encontrado } }, @{ L = 'Para qué sirve'; E = { $_.para } } -AutoSize | Out-String -Width 200
$short = @($rows | Where-Object { -not $_.listo -and $_.id -in @('memoria', 'video', 'disco') } | ForEach-Object { $_.programa.ToLowerInvariant() })
if ($short.Count) { Write-Output "A esta PC le falta para Unreal: $($short -join ', '). Recomienda Unity." }
