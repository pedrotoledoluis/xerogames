<#
.SYNOPSIS
  Creates trabajo/<game>/ in the course folder from plantilla/comun and, with -Type, adds that type. The first game turns the
  open folder into the course folder. It never overwrites an existing game.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File plugin\scripts\new-game.ps1 -Name "El faro" -Type accion
#>
param(
  [Parameter(Mandatory = $true)][string]$Name,
  [string]$Root = (Get-Location).Path,
  [string]$Studio = 'Mi estudio',
  [string]$Type = ''
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)   # accents

. (Join-Path $PSScriptRoot 'game-type.ps1')
. (Join-Path $PSScriptRoot 'course.ps1')

# "El Niño y la Luna" becomes "el-nino-y-la-luna", which is safe as a folder name everywhere.
function Get-Slug([string]$text) {
  $plain = -join ($text.Normalize([Text.NormalizationForm]::FormD).ToCharArray() | Where-Object { [Globalization.CharUnicodeInfo]::GetUnicodeCategory($_) -ne 'NonSpacingMark' })
  $slug = ($plain.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
  if ($slug.Length -gt 40) { $slug = $slug.Substring(0, 40).Trim('-') }
  return $slug
}

$Name = $Name.Trim()
if ($Name -match '[\r\n:"''\\#{}<>`]') { Stop-WithMessage 'El nombre no puede llevar : " '' \ # { } < > ni acentos graves. Usa letras, números y espacios.' }
if ($Studio -match '[\r\n:"''\\#{}<>`]') { Stop-WithMessage 'El nombre del estudio lleva un signo que no se puede usar.' }
$slug = Get-Slug $Name
if (-not $slug) { Stop-WithMessage 'El nombre necesita al menos una letra o un número.' }
if ($slug -match '^(con|prn|aux|nul|com\d|lpt\d)$') { $slug = "juego-$slug" }

if ($Type) { Assert-GameType $Type }
$Root = [IO.Path]::GetFullPath($Root).TrimEnd('\')
$course = Find-Course $Root
if ($course -and -not $course.Lone) { $Root = $course.Root }
if ("$Root\".StartsWith((Split-Path $PSScriptRoot -Parent) + '\', [StringComparison]::OrdinalIgnoreCase)) { Stop-WithMessage 'Abre Claude en una carpeta tuya, no en la del plugin.' }
$template = Join-Path $templates 'comun'
$target = Join-Path $Root "trabajo\$slug"
if (Test-Path -LiteralPath $target) { Stop-WithMessage "Ya existe trabajo\$slug. No se cambió nada. Elige otro nombre o continúa ese juego." }

$skip = @('Library', 'Temp', 'Logs', 'obj', 'Builds', 'UserSettings', '__pycache__')
$utf8 = New-Object Text.UTF8Encoding($false)
$tokens = @{
  '__GAME_NAME__'    = $Name
  '__STUDIO_NAME__'  = $Studio
  '__PRODUCT_GUID__' = [guid]::NewGuid().ToString('N')
  '__DATE__'         = (Get-Date).ToString('yyyy-MM-dd')
}
$count = 0
foreach ($file in Get-ChildItem -LiteralPath $template -Recurse -File -Force) {
  $relative = $file.FullName.Substring($template.Length).TrimStart('\')
  if (@($relative -split '\\' | Where-Object { $_ -in $skip }).Count) { continue }
  # _gitignore keeps its real name only in the game: some tools drop hidden files from a package.
  $destination = Join-Path $target ($relative -replace '^_git', '.git')
  [IO.Directory]::CreateDirectory((Split-Path $destination -Parent)) | Out-Null
  if ($file.Extension -in @('.md', '.asset', '.txt', '.json') -and $file.Length -lt 200KB) {
    $text = [IO.File]::ReadAllText($file.FullName)
    if ($text -match '__(GAME_NAME|STUDIO_NAME|PRODUCT_GUID|DATE)__') {
      foreach ($token in $tokens.Keys) { $text = $text.Replace($token, $tokens[$token]) }
      [IO.File]::WriteAllText($destination, $text, $utf8)
      $count++
      continue
    }
  }
  [IO.File]::Copy($file.FullName, $destination)
  $count++
}

[IO.File]::WriteAllText((Join-Path $Root 'trabajo\.xerogames'), "Marca la carpeta del curso. No lo borres.`n", $utf8)
$typeNote = if ($Type) { Add-GameType $target $Type } else { "Tipo sin elegir: se elige con set-type.ps1." }

# Each game has its own local history. Nothing is uploaded.
$history = 'sin historial: falta Git'
if (Get-Command git -ErrorAction SilentlyContinue) {
  $ErrorActionPreference = 'Continue'
  & git -C $target init -q -b main 2>$null
  if (-not (& git -C $target config user.name)) { & git -C $target config user.name $Studio }
  if (-not (& git -C $target config user.email)) { & git -C $target config user.email 'juego@example.invalid' }
  & git -C $target add -A 2>$null
  & git -C $target commit -q -m 'chore: create the game from the template' 2>$null
  $history = if ($LASTEXITCODE -eq 0) { 'historial local creado' } else { 'no se pudo guardar el primer avance' }
  $ErrorActionPreference = 'Stop'
}
Write-Output "Juego creado: trabajo/$slug ($count archivos de la base común, $history)."
Write-Output $typeNote
