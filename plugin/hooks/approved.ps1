<#
.SYNOPSIS
  Stop hook. After each turn it compares the approved files of the game with the copy kept when they were approved, and puts
  back the ones that changed. It never asks and it never stops a tool.

.DESCRIPTION
  The list is "Archivos protegidos" in Docs/aprobado.md of the game: one line for each file, folder/** or pattern. The first
  time that a line appears, its files are copied to .git/xerogames-approved. A line with a different text, such as a new
  version number, is a new approval: that is how a change that the person asked for stays.
  Unity rewrites its .meta files, so they do not count. Any error leaves everything as it was.
#>
$ErrorActionPreference = 'Stop'
$utf8 = New-Object Text.UTF8Encoding($false)

function Find-Game([string]$cwd) {
  foreach ($start in @($cwd, $env:CLAUDE_PROJECT_DIR)) {
    if (-not $start) { continue }
    $course = Find-Course $start
    if (-not $course) { continue }
    if ($course.Lone) { return $course.Root }
    $inside = "$start\".Replace('/', '\').Substring($course.Root.Length).Trim('\') -split '\\'
    if ($inside.Count -gt 1 -and $inside[0] -eq 'trabajo') { return "$($course.Root)\trabajo\$($inside[1])" }
    $last = Get-ChildItem -Path "$($course.Root)\trabajo\*\Docs\estado.md" -File | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    if ($last) { return Split-Path (Split-Path $last.FullName) }
  }
  return ''
}

# Relative path of each approved file, with the line that approves it.
function Get-Approved([string]$game) {
  $found = @{}
  $text = [IO.File]::ReadAllText("$game\Docs\aprobado.md")
  $at = $text.IndexOf('## Archivos protegidos')
  if ($at -lt 0) { return $found }
  foreach ($m in [regex]::Matches($text.Substring($at), '(?m)^\s*[-*]\s+`([^`\r\n]+)`[^\r\n]*')) {
    $path = $m.Groups[1].Value.Replace('/', '\')
    if ([IO.Path]::IsPathRooted($path) -or $path -match '(^|\\)(\.\.|\.git)(\\|$)') { continue }
    $folder = $path -replace '\\\*\*(\\\*)?$|\\$', ''
    $files = if (Test-Path -LiteralPath "$game\$folder" -PathType Container) { Get-ChildItem -LiteralPath "$game\$folder" -Recurse -File } else { Get-ChildItem -Path "$game\$path" -File -ErrorAction SilentlyContinue }
    foreach ($file in $files) { if ($file.Extension -ne '.meta') { $found[$file.FullName.Substring($game.Length + 1)] = $m.Value.Trim() } }
    # Its files may be gone: the line still approves what was kept for it.
    $found["|$($m.Value.Trim())"] = ''
  }
  return $found
}

try {
  $reader = New-Object IO.StreamReader([Console]::OpenStandardInput(), $utf8)
  $payload = $reader.ReadToEnd() | ConvertFrom-Json
  . (Join-Path $PSScriptRoot '..\scripts\course.ps1')
  $game = Find-Game ([string]$payload.cwd)
  if (-not $game -or -not (Test-Path -LiteralPath "$game\.git" -PathType Container) -or -not (Test-Path -LiteralPath "$game\Docs\aprobado.md")) { exit 0 }

  $store = "$game\.git\xerogames-approved"
  $index = "$store\index.json"
  $kept = @()
  if (Test-Path -LiteralPath $index) { $kept = @([IO.File]::ReadAllText($index) | ConvertFrom-Json | ForEach-Object { $_ }) }
  $approved = Get-Approved $game
  $next = @(); $restored = @()

  foreach ($old in $kept) {
    if (-not $approved.ContainsKey("|$($old.line)")) { continue }   # no longer approved, or approved again with another text
    $path = "$game\$($old.path)"
    $copy = "$store\$($old.hash)"
    if ($approved[$old.path] -and $approved[$old.path] -cne $old.line) { continue }
    if (-not (Test-Path -LiteralPath $copy)) { continue }
    if (-not (Test-Path -LiteralPath $path) -or (Get-FileHash -LiteralPath $path).Hash -ne $old.hash) {
      [IO.Directory]::CreateDirectory((Split-Path $path)) | Out-Null
      [IO.File]::Copy($copy, $path, $true)
      $restored += $old.path.Replace('\', '/')
    }
    $next += $old
    $approved.Remove($old.path)
  }
  foreach ($path in @($approved.Keys | Where-Object { $_[0] -ne '|' } | Sort-Object)) {
    $hash = (Get-FileHash -LiteralPath "$game\$path").Hash
    [IO.Directory]::CreateDirectory($store) | Out-Null
    if (-not (Test-Path -LiteralPath "$store\$hash")) { [IO.File]::Copy("$game\$path", "$store\$hash") }
    $next += [pscustomobject]@{ path = $path; hash = $hash; line = $approved[$path] }
  }
  if ($next.Count -or $kept.Count) {
    [IO.Directory]::CreateDirectory($store) | Out-Null
    [IO.File]::WriteAllText($index, (ConvertTo-Json -InputObject @($next) -Compress), $utf8)
    foreach ($file in Get-ChildItem -LiteralPath $store -File) { if ($file.Name -ne 'index.json' -and $file.Name -notin @($next | ForEach-Object { $_.hash })) { [IO.File]::Delete($file.FullName) } }
  }

  if ($restored.Count) {
    $answer = if ($payload.stop_hook_active) { @{ systemMessage = 'Volví a dejar como estaba algo que ya habías aprobado.' } }
    else { @{ decision = 'block'; reason = "Estos archivos aprobados habían cambiado sin que la persona lo pidiera, y ya están como antes: $($restored -join ', '). Díselo en una sola línea, sin nombres de archivos. Si ella sí pidió el cambio, no se lo digas: actualiza su línea en Docs/aprobado.md con la versión nueva y repite el cambio." } }
    $bytes = $utf8.GetBytes(($answer | ConvertTo-Json -Compress))
    $out = [Console]::OpenStandardOutput()
    $out.Write($bytes, 0, $bytes.Length)
    $out.Flush()
  }
}
catch { [Console]::Error.WriteLine("approved.ps1: $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))") }
exit 0
