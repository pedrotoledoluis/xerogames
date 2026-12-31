<#
.SYNOPSIS
  Finds the course folder. Loaded by the hooks and by the scripts that create games. stage-strip/register.ts has the same rule.

.DESCRIPTION
  The course folder is the one that the person opens in Claude. It holds trabajo/.xerogames, which new-game.ps1 writes with
  the first game. A game that somebody moved elsewhere counts by itself.
#>
function Find-Course([string]$folder) {
  $dir = $folder.TrimEnd('\', '/')
  while ($dir) {
    if ([IO.File]::Exists("$dir\trabajo\.xerogames")) { return @{ Root = $dir; Lone = $false } }
    if ([IO.File]::Exists("$dir\Docs\aprobado.md") -and [IO.Path]::GetFileName([IO.Path]::GetDirectoryName($dir)) -ne 'trabajo') { return @{ Root = $dir; Lone = $true } }
    $dir = [IO.Path]::GetDirectoryName($dir)
  }
  return $null
}

# The technology of a game: unity, navegador or unreal. Games made before 0.6.0 do not say it, and all of them are Unity.
function Get-GameTech([string]$game) {
  $state = Join-Path $game 'Docs\estado.md'
  if ([IO.File]::Exists($state) -and [IO.File]::ReadAllText($state) -match '(?mi)^\s*[-*]\s*Tecnolog[ií]a\s*:\s*(navegador|unreal)') { return $Matches[1].ToLowerInvariant() }
  return 'unity'
}
