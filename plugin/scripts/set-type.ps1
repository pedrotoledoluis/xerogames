<#
.SYNOPSIS
  Gives a type to a game that new-game.ps1 made without one. It changes nothing when the game already has a type.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File plugin\scripts\set-type.ps1 -Game trabajo\el-faro -Type accion
#>
param(
  [Parameter(Mandatory = $true)][string]$Game,
  [Parameter(Mandatory = $true)][string]$Type
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)   # accents
. (Join-Path $PSScriptRoot 'game-type.ps1')

if (-not (Test-Path -LiteralPath (Join-Path $Game 'Docs\estado.md'))) { Stop-WithMessage "No encuentro un juego en '$Game'." }
$Game = (Resolve-Path -LiteralPath $Game).ProviderPath.TrimEnd('\')
Assert-GameType $Type
Write-Output (Add-GameType $Game $Type)
Write-Output 'Revisa el cambio con git status y guárdalo con un commit local.'
