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
