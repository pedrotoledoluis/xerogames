<#
.SYNOPSIS
  Adds one type of game to a game made from the common base. Loaded by new-game.ps1 and set-type.ps1.

.DESCRIPTION
  A type is a guide in skills/tipos-de-juego/tipos/<type>.md. It has a playable base when plantilla/tipos/<type> exists.
  To add one, add those two: nothing here or in plantilla/comun changes.
#>

function Stop-WithMessage([string]$message) { [Console]::Error.WriteLine($message); exit 1 }

$templates = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\plantilla'))

function Assert-GameType([string]$type) {
  $known = @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot '..\skills\tipos-de-juego\tipos') -Filter '*.md' | Sort-Object Name | ForEach-Object { $_.BaseName })
  if ($type -cnotin $known) { Stop-WithMessage "No existe el tipo '$type'. Tipos: $($known -join ', ')." }
}

# In the browser and in Unreal the type only is written down: its files, if any, came with the game.
function Set-GameType([string]$game, [string]$type, [bool]$playable) {
  $state = Join-Path $game 'Docs\estado.md'
  $kind = if ($playable) { 'con base jugable' } else { 'sin base jugable todavía: parte de la base común y de su guía' }
  $line = if ($type) { "- Tipo de juego: $type ($kind)" } else { '- Tipo de juego: sin elegir' }
  [IO.File]::WriteAllText($state, ([IO.File]::ReadAllText($state) -replace '(?m)^- Tipo de juego: sin elegir[^\r\n]*', $line), (New-Object Text.UTF8Encoding($false)))
  return "Tipo '$type': $kind."
}

# Files of a type are new, with two exceptions: the layout of the first room replaces the one of the base, and the texts
# are added at the end of each language. Everything is checked before the first change.
function Add-GameType([string]$game, [string]$type) {
  $utf8 = New-Object Text.UTF8Encoding($false)
  $base = Join-Path $templates 'comun'
  $source = Join-Path $templates "tipos\$type"
  $state = Join-Path $game 'Docs\estado.md'
  $line = '(?m)^- Tipo de juego: sin elegir[^\r\n]*'
  $text = [IO.File]::ReadAllText($state)
  if ($text -notmatch $line) { Stop-WithMessage 'Este juego ya tiene un tipo o su Docs/estado.md cambió. No se cambió nada. Para probar otro tipo, crea otro juego.' }

  $playable = Test-Path -LiteralPath $source
  $work = @()
  if ($playable) {
    foreach ($file in Get-ChildItem -LiteralPath $source -Recurse -File -Force) {
      $relative = $file.FullName.Substring($source.Length).TrimStart('\')
      $target = Join-Path $game $relative
      $append = $relative -like 'Assets\Game\Text\*.txt'
      if (-not $append -and (Test-Path -LiteralPath $target)) {
        $original = Join-Path $base $relative
        if ($relative -notlike 'Assets\Art\*' -or -not (Test-Path -LiteralPath $original) -or [IO.File]::ReadAllText($original) -cne [IO.File]::ReadAllText($target)) {
          Stop-WithMessage "El juego ya cambió $relative, y el tipo '$type' trae el suyo. No se cambió nada."
        }
      }
      $work += [pscustomobject]@{ From = $file.FullName; To = $target; Append = $append }
    }
  }

  foreach ($item in $work) {
    if ($item.Append) {
      $before = if (Test-Path -LiteralPath $item.To) { [IO.File]::ReadAllText($item.To).TrimEnd() + "`n" } else { '' }
      [IO.File]::WriteAllText($item.To, $before + [IO.File]::ReadAllText($item.From), $utf8)
    }
    else {
      [IO.Directory]::CreateDirectory((Split-Path $item.To -Parent)) | Out-Null
      [IO.File]::Copy($item.From, $item.To, $true)
    }
  }
  $kind = if ($playable) { 'con base jugable' } else { 'sin base jugable todavía: parte de la base común y de su guía' }
  [IO.File]::WriteAllText($state, ($text -replace $line, "- Tipo de juego: $type ($kind)"), $utf8)
  if ($playable) { return "Tipo '$type': se agregó su base jugable." }
  return "Tipo '$type': TODAVÍA NO TIENE BASE JUGABLE. El juego parte de la base común (caminar por una sala, menú, pausa, idiomas y bot) y lo demás se construye con la guía del tipo."
}
