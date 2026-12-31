<#
.SYNOPSIS
  PreToolUse hook. Inside the course it approves the normal work of the flow by itself, so the person sees no permission
  prompt, and it still asks before anything that could hurt.

.DESCRIPTION
  allow    work in a game of trabajo/ with the tools of the flow: files, scripts, Unity, Blender, Python and local Git
  ask      deleting outside a game, publishing, sending, paying, installing, hidden commands, changing the flow itself
  deny     accepting terms for the person, and editing generated scenes
  silent   anything else: the app decides as if this hook did not exist
  In modes that may skip prompts (bypassPermissions, dontAsk) "ask" becomes "deny". An internal error exits 2, which
  blocks the call.

  It only acts for the course: a session that starts or works in the course folder or in a game, a file of one of them,
  or a command that names this plugin. Approved work is not looked at here: see approved.ps1.

  -App codex speaks the language of the Codex hooks with the same rules. Codex cannot ask from PreToolUse and lets the
  action go on when a hook tries, so there "ask" is a block with a reason, and the person does it. Its PermissionRequest
  event is where the normal work is approved. A patch is judged by its worst file.

  It is a safety belt, not a sandbox. plugin/hooks/README.md lists what it cannot see.
  Runs on Windows PowerShell 5.1. Keep this file as UTF-8 with BOM: 5.1 misreads accents without it.
#>
param([ValidateSet('claude', 'codex')][string]$App = 'claude')
$ErrorActionPreference = 'Stop'

function Send-Answer($answer) {
  $bytes = (New-Object Text.UTF8Encoding($false)).GetBytes(($answer | ConvertTo-Json -Compress -Depth 5))
  $out = [Console]::OpenStandardOutput()
  $out.Write($bytes, 0, $bytes.Length)
  $out.Flush()
  exit 0
}

function Send-Decision([string]$decision, [string]$reason) {
  if ($App -eq 'codex') {
    if ($decision -eq 'ask') { $reason = $reason.Replace(' ¿Das tu OK?', '') + ' Aquí no se puede preguntar con un botón: díselo a la persona en una línea, para que lo haga ella si quiere. No busques otro camino.' }
    if ($script:event -eq 'PermissionRequest') {
      $answer = if ($decision -eq 'allow') { @{ behavior = 'allow' } } else { @{ behavior = 'deny'; message = $reason } }
      Send-Answer @{ hookSpecificOutput = @{ hookEventName = 'PermissionRequest'; decision = $answer } }
    }
    if ($decision -eq 'allow') { exit 0 }   # its sandbox still applies
    $decision = 'deny'
  }
  if ($decision -eq 'ask' -and $script:mode -in @('bypassPermissions', 'dontAsk')) {
    $decision = 'deny'
    $reason += ' Esta sesión no muestra preguntas de permiso, así que la acción queda bloqueada.'
  }
  Send-Answer @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; permissionDecision = $decision; permissionDecisionReason = $reason } }
}

$why = @{
  Terms   = 'Los términos y licencias los acepta siempre la persona, en su pantalla.'
  Delete  = 'BORRAR: esta acción elimina algo que no se puede recuperar o que está fuera de tu juego. ¿Das tu OK?'
  Publish = 'PUBLICAR O ENVIAR: esta acción manda datos fuera de tu PC. ¿Das tu OK?'
  Install = 'INSTALAR O USAR TU CUENTA: esta acción instala un programa o usa tu cuenta. ¿Das tu OK?'
  Hidden  = 'ORDEN OCULTA: esta acción ejecuta un texto que no se puede revisar antes. ¿Das tu OK?'
  Agent   = 'OTRO AGENTE: abriría otra sesión del asistente. ¿Das tu OK?'
  Control = 'CONTROLES: esta acción cambia los permisos o el propio curso. ¿Das tu OK?'
}

# ---------------------------------------------------------------- places

. (Join-Path $PSScriptRoot '..\scripts\course.ps1')
$plugin = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..')).TrimEnd('\')

$material = '(?i)\.(png|jpe?g|webp|gif|bmp|heic|mp4|mov|webm|mkv|avi|wav|mp3|m4a|ogg|pdf|docx?|odt|rtf|txt|md)$'

# game: inside one game. games: a whole game, or the course folder around them. plugin: this plugin, which is only read.
# control: settings. temp. material: a file that the person can give, such as a drawing. out: elsewhere. unknown: it
# depends on a variable.
function Get-Place([string]$path) {
  if ($path -match '^(~|\$HOME|\$\{HOME\}|\$env:(USERPROFILE|HOME\w*|APPDATA|LOCALAPPDATA|ProgramFiles|SystemRoot|windir)|%\w+%)') {
    if ($path -match $material -and $path -notmatch '[\\/]\.') { return 'material' }
    return 'out'
  }
  if ($path -match '[$`]') { return 'unknown' }
  $path = $path -replace '^/([A-Za-z])(?=/|$)', '$1:' -replace '^(?i)/tmp(?=/|$)', ([IO.Path]::GetTempPath().TrimEnd('\'))
  if ($path -match '^/') { return 'out' }
  if ($path -match '^[A-Za-z]:$') { $path += '\' }
  $path = $path -replace '[*?\[\]"<>|]', '_'
  try { $full = [IO.Path]::GetFullPath([IO.Path]::Combine($script:folder, $path)).TrimEnd('\') } catch { return 'out' }
  if ("$full\".StartsWith("$plugin\", [StringComparison]::OrdinalIgnoreCase)) { return 'plugin' }
  $root = $script:course.Root
  if ($root -and "$full\".StartsWith("$root\", [StringComparison]::OrdinalIgnoreCase)) {
    $parts = @($full.Substring($root.Length).TrimStart('\') -split '\\')
    if ($parts -contains '.git' -or $parts -contains '.claude' -or $parts -contains '.codex' -or $parts -contains '.agents' -or $parts[-1] -in @('.xerogames', 'EMPEZAR.cmd')) { return 'control' }
    if ($script:course.Lone) { return $(if ($parts[0]) { 'game' } else { 'games' }) }
    return $(if ($parts[0] -eq 'trabajo' -and $parts.Count -gt 2) { 'game' } else { 'games' })
  }
  if ($full.StartsWith([IO.Path]::GetTempPath(), [StringComparison]::OrdinalIgnoreCase)) { return 'temp' }
  if ($full -match $material -and $full -notmatch '\\\.') { return 'material' }
  return 'out'
}

function Test-PathLike([string]$word) {
  return $word -match '^(~|\.\.?([\\/]|$)|/([A-Za-z]|tmp|etc|usr|home|root|var|opt|mnt|bin|Users|Windows)(/|$)|[A-Za-z]:([\\/]|$)|%\w+%|\$HOME|\$\{HOME|\$env:)' -or
  $word -match '[\\/]\.\.([\\/]|$)' -or ($script:folder -ne $script:cwd -and $word -match '[\\/]')
}

# ---------------------------------------------------------------- shell commands

$nest = '\$\((?>[^()]+|\((?<d>)|\)(?<-d>))*(?(d)(?!))\)'
$bashWord = "(?:`"(?:\\[\s\S]|$nest|[^`"\\])*`"|'[^']*'|\\[\s\S]|$nest|[^\s;|&(){}<>`"'\\])+"
$psWord = "(?:`"(?:``[\s\S]|`"`"|$nest|[^`"``])*`"|'(?:''|[^'])*'|``[\s\S]|$nest|[^\s;|&(){}<>`"'``])+"

# Commands that only read, or that only write where Test-Written looks.
$plain = New-Object 'Collections.Generic.HashSet[string]'
foreach ($name in -split @'
cd pushd popd ls dir cat bat head tail less more echo printf pwd true false test [ [[ ]] : sleep wait mkdir touch cp mv tee sort uniq wc cut tr sed awk gawk grep egrep fgrep rg fd eza tree
stat file du df diff cmp comm md5sum sha1sum sha256sum basename dirname realpath readlink date seq which where type whoami expr let read export set unset local shift return exit break continue
column paste join nl od xxd jq tar zip unzip gzip gunzip ffmpeg ffprobe magick blender unity game explorer tasklist cygpath chmod mktemp trap clear cls fold rev tac shuf md copy xcopy done fi
esac function bc numfmt iconv dos2unix unix2dos if else elseif while for do try catch finally param foreach % ?
gci gc sls ft fl select measure ni sc ac cpi mi copy-item move-item new-item set-content add-content out-file out-string out-null out-host tee-object write-output write-host write-error
write-warning get-content get-childitem get-item get-itemproperty get-date get-location get-process get-filehash get-command get-random get-member get-variable set-location push-location
pop-location set-variable new-variable new-object test-path resolve-path join-path split-path select-object select-string select-xml where-object foreach-object sort-object group-object
measure-object measure-command compare-object format-table format-list format-hex convertfrom-json convertto-json convertfrom-csv convertto-csv import-csv export-csv start-sleep
compress-archive expand-archive add-type runuat unrealeditor unrealeditor-cmd
'@) { $null = $plain.Add($name) }

# A text between @' and '@ is the content of a file or of a program, not an order. While the command is cut in pieces a mark
# stands for it, and it comes back only when something runs it.
$mark = [string][char]1
function Get-Written([string]$text) { return [regex]::Replace($text, "$mark(\d+)$mark", { param($m) $script:written[[int]$m.Groups[1].Value] }) }

function Add-Verdict([string]$kind) { $script:verdicts[$kind] = $true }

# What a Python or Node text does. Words inside a text of the game never count, only calls.
function Test-Code([string]$code) {
  $code = Get-Written $code
  if ($code -match '\b(shutil\.rmtree|os\.(remove|unlink|rmdir|removedirs)|rmSync|unlinkSync|rmdirSync|send2trash)\b|\.(unlink|rmdir|rmtree)\s*\(|fs\.(promises\.)?(rm|unlink)\b') { Add-Verdict 'Delete' }
  if ($code -match '(?i)\b(requests|httpx)\.(post|put|patch|delete)\b|\b(smtplib|ftplib|paramiko)\b|urlopen\([^)]*,|\bfetch\(') { Add-Verdict 'Publish' }
  if ($code -match '(?i)\b(subprocess|os\.system|os\.popen|child_process)\b') {
    if ($code -match '(?i)\bgit\b\W{1,8}push\b|\b(gh|butler|steamcmd|scp|ftp)\b\W{1,8}\w') { Add-Verdict 'Publish' }
    if ($code -match '(?i)["'']\s*(rm|del|rmdir|rd|Remove-Item)\b') { Add-Verdict 'Delete' }
    if ($code -match '(?i)\b(winget|pip|npm|choco|scoop)\b\W{1,8}install') { Add-Verdict 'Install' }
  }
  if ($code -match '(?<![.\w])(eval|exec)\s*\(|b64decode') { Add-Verdict 'Hidden' }
  foreach ($m in [regex]::Matches($code, '["'']((?:[A-Za-z]:[\\/]|~[\\/]|/[a-z]/)[^"''\r\n]*)["'']')) {
    if ((Get-Place ($m.Groups[1].Value -replace '\\\\', '\')) -in @('out', 'control')) { Add-Verdict 'Unsure' }
  }
}

function Test-Delete([string[]]$targets) {
  if (-not $targets.Count) { Add-Verdict 'Delete' }
  foreach ($t in $targets) { if ((Get-Place $t) -ne 'game') { Add-Verdict 'Delete' } }
}

function Test-Written([string[]]$targets) {
  foreach ($t in $targets) {
    if ($t -match '^(/dev/(null|stdout|stderr)|\$null|nul|-)$') { continue }
    $place = Get-Place $t
    if ($place -in @('plugin', 'control')) { Add-Verdict 'Control' } elseif ($place -in @('out', 'material')) { Add-Verdict 'Unsure' }
  }
}

function Test-Git([string[]]$words) {
  $i = 0
  while ($i -lt $words.Count -and $words[$i] -like '-*') {
    if ($words[$i] -ceq '-C' -and $i + 1 -lt $words.Count -and (Get-Place $words[$i + 1]) -in @('out', 'material')) { Add-Verdict 'Unsure' }
    if ($words[$i] -cin @('-C', '-c', '--git-dir', '--work-tree')) { $i++ }
    $i++
  }
  if ($i -ge $words.Count) { return }
  $verb = $words[$i]
  $rest = ' ' + (@($words | Select-Object -Skip ($i + 1)) -join ' ') + ' '
  $sends = $verb -in @('push', 'send-pack', 'send-email', 'svn', 'p4') -or ($verb -in @('subtree', 'lfs') -and $rest -match ' push ') -or ($verb -eq 'remote' -and $rest -match ' (add|set-url) ')
  $loses = $verb -in @('clean', 'filter-branch', 'filter-repo', 'update-ref') -or
  ($verb -eq 'reset' -and $rest -match ' --(hard|merge|keep) ') -or
  ($verb -in @('branch', 'tag') -and $rest -cmatch ' (-\w*[dD]\w*|--delete) ') -or
  ($verb -eq 'stash' -and $rest -match ' (drop|clear) ') -or
  ($verb -eq 'worktree' -and $rest -match ' (remove|prune) ') -or
  ($verb -eq 'reflog' -and $rest -match ' (expire|delete) ') -or
  ($verb -eq 'gc' -and $rest -match '--prune')
  $known = @('init', 'status', 'add', 'commit', 'log', 'diff', 'show', 'mv', 'rm', 'restore', 'checkout', 'switch', 'branch', 'tag', 'stash', 'reset', 'revert', 'merge', 'ls-files', 'ls-tree', 'cat-file',
    'hash-object', 'rev-parse', 'rev-list', 'describe', 'blame', 'grep', 'check-ignore', 'check-attr', 'config', 'remote', 'reflog', 'gc', 'shortlog', 'count-objects', 'version', 'help', 'worktree')
  if ($sends) { Add-Verdict 'Publish' }
  elseif ($loses) { Add-Verdict 'Delete' }
  elseif ($verb -eq 'config' -and $rest -match '--global|--system|alias\.|hookspath') { Add-Verdict 'Control' }
  elseif ($verb -notin $known) { Add-Verdict 'Unsure' }
}

# The word that follows an option such as -c, or nothing.
function Get-After([string[]]$words, [string]$pattern) {
  for ($i = 0; $i -lt $words.Count - 1; $i++) { if ($words[$i] -cmatch $pattern) { return $words[$i + 1] } }
}

# One command with its words already without quotes. $piped: it receives the text of the command before it.
function Test-Statement([string[]]$words, [bool]$piped, [string[]]$bodies, [string]$shell) {
  while ($words.Count -and ($words[0] -cmatch '^(if|then|else|elif|do|while|until|!|time|sudo|env|nohup|command|exec|builtin|call|\.|&|in)$' -or ($shell -eq 'bash' -and $words[0] -match '^\w+=') -or $words[0] -match '^\s*$')) {
    if ($words[0] -match '^\w+=(.+)$' -and (Test-PathLike $Matches[1]) -and (Get-Place $Matches[1]) -in @('out', 'control')) { Add-Verdict 'Unsure' }
    $words = @($words | Select-Object -Skip 1)
  }
  if ($shell -eq 'ps' -and $words.Count -gt 2 -and $words[0] -like '$*' -and $words[1] -match '^[+]?=$') { $words = @($words | Select-Object -Skip 2) }
  if (-not $words.Count) { return }
  $first = $words[0]
  $handed = $script:handed   # what the command before it gives to this one
  $rest = @($words | Select-Object -Skip 1)
  $values = @($rest | Where-Object { $_ -notmatch '^-' })
  $all = ' ' + ($rest -join ' ') + ' '
  if ($shell -eq 'ps' -and $first -match "^[\[`$@\d.,+*=$mark-]") { $script:handed = $first; return }
  $script:handed = ''
  if ($first -match '^\d+$') { return }
  if ($first -match '^\$') { Add-Verdict 'Unsure'; return }
  $name = (($first -split '[\\/]')[-1] -replace '(?i)\.(exe|cmd|bat|com)$', '').ToLowerInvariant()
  # The replacement text of sed is not a path, unless it also writes a file (w) or runs a command (e).
  $paths = $rest
  if ($name -eq 'sed' -and $values.Count -gt 1 -and $values[0] -match '^s([/|#,])' -and $values[0] -notmatch '[/|#,][gIip\d]*[we]([\s;}]|$)') { $paths = @($rest | Where-Object { $_ -cne $values[0] }) }
  $outside = @($paths | ForEach-Object { $_ -replace '^--?[\w-]+=', '' } | Where-Object { Test-PathLike $_ } | ForEach-Object { Get-Place $_ } | Where-Object { $_ -in @('out', 'control') }).Count -gt 0

  if ($all -match '(?i)--accept-(package|source)-agreements|--accept-(eula|licen[cs]e)' -or ($name -eq 'unity' -and $all -match ' terms (?!check|status)')) { Add-Verdict 'Terms' }

  switch -Regex ($name) {
    '^(cd|pushd|set-location|push-location|sl)$' {
      if (-not $values.Count) { return }
      $place = Get-Place $values[0]
      if ($place -in @('out', 'material')) { Add-Verdict 'Unsure' }
      if ($place -ne 'unknown') {
        $target = $values[0] -replace '^/([A-Za-z])(?=/|$)', '$1:' -replace '^([A-Za-z]:)$', '$1\'
        try { $script:folder = [IO.Path]::GetFullPath([IO.Path]::Combine($script:folder, $target)) } catch { Add-Verdict 'Unsure' }
      }
      return
    }
    '^(rm|rmdir|rd|del|erase|unlink|shred|truncate|remove-item|ri|clear-content|clc|clear-item|rimraf)$' {
      Test-Delete @($values | Where-Object { $_ -notmatch '^/[a-z]$' -and $_ -notin @('SilentlyContinue', 'Stop', 'Ignore') })
      return
    }
    '^(clear-recyclebin|clear-disk|format-volume|format|diskpart|sdelete|remove-itemproperty)$' { Add-Verdict 'Delete'; return }
    '^robocopy$' { if ($all -match '(?i) /(mir|purge|move?) ') { Add-Verdict 'Delete' }; Test-Written @($values | Select-Object -Skip 1 -First 1); return }
    '^find$' {
      # With a filter it takes some files of the folder, not the folder.
      $from = @(@($values | Select-Object -First 1) | ForEach-Object { if ($all -match ' -i?(name|path) ') { "$_/x" } else { $_ } })
      if ($all -match ' -delete ') { Test-Delete $from }
      if ($all -match ' -(exec|execdir|ok) (.+)$') {
        $inner = @($Matches[2].Trim() -split '\s+' | Where-Object { $_ -notin @('{}', '+', ';', '\;') })
        if ($inner[0] -match '(^|[\\/])(rm|unlink|shred)$') { Test-Delete $from } else { Test-Statement $inner $false @() $shell }
      }
      if ($outside) { Add-Verdict 'Unsure' }
      return
    }
    '^xargs$' {
      $inner = $rest
      while ($inner.Count -and $inner[0] -match '^-') { $skip = if ($inner[0] -cmatch '^-[InPLd]$') { 2 } else { 1 }; $inner = @($inner | Select-Object -Skip $skip) }
      if ($inner.Count) { if ($inner[0] -match '(?i)(^|[\\/])(rm|del|unlink|shred)$') { Add-Verdict 'Delete' } else { Test-Statement $inner $false @() $shell } }
      return
    }
    '^git$' { Test-Git $rest; return }
    '^(ba|z|da)?sh$' {
      $text = Get-After $rest '^-\w*c$'
      if ($text) { Test-Text $text 'bash' }
      elseif ($bodies.Count) { foreach ($b in $bodies) { Test-Text $b 'bash' } }
      elseif (-not $values.Count) { if ($piped) { Add-Verdict 'Hidden' } }
      elseif ((Get-Place $values[0]) -in @('out', 'material', 'unknown')) { Add-Verdict 'Unsure' }
      return
    }
    '^cmd$' { $inner = @($rest | Where-Object { $_ -notmatch '^/\w$' }); if ($inner.Count) { Test-Text ($inner -join ' ') 'bash' }; return }
    '^(powershell|pwsh)$' {
      if ($all -match '(?i) -(e|ec|enc|enco\w*) ') { Add-Verdict 'Hidden'; return }
      $script = Get-After $rest '^-[fF](ile)?$'
      if ($script) { if ((Get-Place $script) -in @('out', 'material', 'unknown') -or $outside) { Add-Verdict 'Unsure' }; return }
      if ($piped -and $all -match '(?i) -c(ommand)? - ') { Add-Verdict 'Hidden' }
      elseif ($all -match '(?i) -c(ommand)? (.+)$') { Test-Text $Matches[2] 'ps' } elseif ($piped) { Add-Verdict 'Hidden' } else { Add-Verdict 'Unsure' }
      return
    }
    '^(python[\d.]*|py|node|deno|bun|perl|ruby|php)$' {
      if ($all -match ' -m (pip|ensurepip) (install|download)|^ install ') { Add-Verdict 'Install'; return }
      $code = Get-After $rest '^-(\w*c|e|p|r)$'
      if ($code) { Test-Code $code }
      elseif ($bodies.Count) { foreach ($b in $bodies) { Test-Code $b } }
      elseif ($all -match ' -m \S') { if ($all -notmatch ' -m (json\.tool|unittest|py_compile|compileall) ') { Add-Verdict 'Unsure' } }
      elseif (-not $values.Count) {
        # A program written in this same command is in sight.
        if ($piped -and $handed -like "$mark*") { Test-Code $handed }
        elseif ($piped -and $handed -match '^\$\w+$' -and $script:assigned[$handed]) { Test-Code $script:assigned[$handed] }
        elseif ($piped) { Add-Verdict 'Hidden' }
      }
      elseif ((Get-Place $values[0]) -in @('out', 'material')) { Add-Verdict 'Unsure' }
      if ($outside) { Add-Verdict 'Unsure' }
      return
    }
    '^(iex|invoke-expression|eval)$' { Add-Verdict 'Hidden'; return }
    '^(base64|certutil)$' { if ($all -match '(?i) (-d|--decode|-decode) ') { Add-Verdict 'Hidden' }; return }
    '^codex$' { if ($all -notmatch '^ (--version|-V|--help|-h|doctor|plugin (list|marketplace list)) ') { Add-Verdict 'Agent' }; return }
    # Its login uses the account of the person, and each model spends credits.
    '^tripo$' { if ($all -notmatch '^ (docs|doctor|--version|--help|-h) ') { Add-Verdict 'Install' }; return }
    '^claude$' { if ($all -notmatch '^ (--version|-v|--help|-h|doctor|plugin (validate|list|marketplace list)|mcp list) ') { Add-Verdict 'Agent' }; return }
    '^(winget|choco|scoop)$' { if ($all -match ' (uninstall|remove) ') { Add-Verdict 'Delete' } elseif ($all -match ' (install|upgrade|import) ') { Add-Verdict 'Install' }; return }
    '^msiexec$' { Add-Verdict 'Install'; return }
    '^unity$' {
      if ($all -match ' (install|i|install-modules|im|license|licenses|auth) (?!status)') { Add-Verdict 'Install' }
      elseif ($all -match ' (uninstall|u|self-uninstall) ') { Add-Verdict 'Delete' }
      elseif ($all -match ' (cloud|vcs|collab\w*|bug) ') { Add-Verdict 'Publish' }
      return
    }
    '^npm$' {
      # The packages of a game live inside it. Anywhere else, or from another source, installing is a decision of the person.
      $here = (Get-Place './package.json') -eq 'game'
      $verb = if ($values.Count) { $values[0] } else { '' }
      if ($all -match ' (publish|unpublish|login|adduser|token|owner|access|deprecate) ') { Add-Verdict 'Publish' }
      elseif ($verb -in @('ci', 'install', 'i', 'add')) {
        $strange = @($values | Select-Object -Skip 1 | Where-Object { $_ -notmatch '^(@[\w.-]+/)?[\w.-]+(@[\w.^~-]+)?$' }).Count
        if (-not $here -or $strange -or $outside -or $all -match ' (-g|--global|--location\S*|--prefix\S*|--registry\S*|-C) ') { Add-Verdict 'Install' }
      }
      elseif (-not $here -or $verb -notin @('test', 'run', 'ls', 'list', 'outdated')) { Add-Verdict 'Unsure' }
      return
    }
    '^(pnpm|yarn|pip[\d.]*|cargo|gem|docker|poetry|uv|dotnet)$' {
      if ($all -match ' (publish|push|login) ') { Add-Verdict 'Publish' } elseif ($all -match ' (install|i|add) ') { Add-Verdict 'Install' } else { Add-Verdict 'Unsure' }
      return
    }
    '^gh$' {
      if ($all -match '^ (auth status|repo view|pr (view|list|diff|checks|status)|issue (view|list|status)|release (view|list|download)|run (view|list|watch)|search|status|--version|--help|help) ') { Add-Verdict 'Unsure' }
      else { Add-Verdict 'Publish' }
      return
    }
    '^(glab|butler|steamcmd|scp|sftp|ftp|tftp|ssh|rsync|vercel|netlify|wrangler|firebase|surge|itch|twine|rclone|gsutil|gcloud|aws|az|azcopy|ngrok|cloudflared|send-mailmessage)$' { Add-Verdict 'Publish'; return }
    '^(curl|wget)$' {
      $sending = @($rest | Where-Object { $_ -cmatch '^-[a-zA-Z]*[TFd]$|^-d.|^--(upload-file|form(-string)?|data(-\w+)?|json|post-(data|file)|body-(data|file))' -or $_ -cmatch '^(-X|--request=?|--method=?)?(POST|PUT|PATCH|DELETE)$' })
      if ($sending.Count) { Add-Verdict 'Publish' } else { Add-Verdict 'Unsure' }
      return
    }
    '^(invoke-webrequest|invoke-restmethod|iwr|irm)$' { if ($all -match '(?i) -(infile|body|form)\b| (post|put|patch|delete) ') { Add-Verdict 'Publish' } else { Add-Verdict 'Unsure' }; return }
    '^(start|start-process|saps)$' {
      $target = @($values | Where-Object { $_ })
      if ($target.Count -and $target[0] -notmatch '^https?://') { Test-Statement $target $false @() $shell }
      return
    }
  }

  if (-not $plain.Contains($name)) {
    # A program of the game itself, or a tool of the course by its path.
    if ($first -notmatch '[\\/]' -or (Get-Place $first) -notin @('game', 'games', 'plugin')) { Add-Verdict 'Unsure' }
    if ($outside) { Add-Verdict 'Unsure' }
    return
  }
  if ($name -match '^(cp|mv|copy|xcopy|copy-item|move-item|cpi|mi)$') {
    Test-Written @($values | Select-Object -Last 1)
    # Moving takes the file away from where it was.
    if ($name -match '^m' -and @($values | Where-Object { (Get-Place $_) -in @('plugin', 'material') }).Count) { Add-Verdict 'Unsure' }
  }
  if ($name -match '^(tee|touch|mkdir|md|chmod|set-content|add-content|out-file|tee-object|new-item|sc|ac|ni)$' -or ($name -eq 'sed' -and $all -match ' -\w*i')) {
    Test-Written @($values | Where-Object { $_ -match '^[\w~.$/\\:-]*[\\/.][^|;(){}]*$' -and $_ -notmatch '^(s/|/)' })
  }
  if ($outside) { Add-Verdict 'Unsure' }
}

# Cuts a command in statements and looks at each one. Nested text, such as $(...) or bash -c, comes back here.
function Test-Text([string]$text, [string]$shell) {
  if (++$script:depth -gt 40) { Add-Verdict 'Unsure'; return }
  $text = Get-Written $text
  $texts = @()
  if ($shell -eq 'ps') {
    # What still runs inside a text with double quotes.
    $live = { param($inside) ' ' + (@([regex]::Matches($inside, $nest) | ForEach-Object { $_.Value }) -join ' ') + ' ' }
    $running = ''
    foreach ($m in [regex]::Matches($text, '@"[ \t]*\n([\s\S]*?)\n"@')) { $running += & $live $m.Groups[1].Value }
    $text = [regex]::Replace($text, '@([''"])[ \t]*\n([\s\S]*?)\n\1@', { param($m) $script:written += $m.Groups[2].Value; "$mark$($script:written.Count - 1)$mark" })
    foreach ($m in [regex]::Matches($text, "(?<=^|[;{\n])[ \t]*(\`$\w+)[ \t]*=[ \t]*($mark\d+$mark)[ \t]*(?=[;}\n]|$)")) { $script:assigned[$m.Groups[1].Value] = $m.Groups[2].Value }
    # Only what PowerShell does counts here. The words of a text, such as the code of a game, do not.
    $running += [regex]::Replace($text, '(?<=^|\s)#[^\n]*|''(?:''''|[^''])*''|"(?:`[\s\S]|""|[^"`])*"', { param($m) if ($m.Value[0] -eq '"') { "''" + (& $live $m.Value) } elseif ($m.Value[0] -eq "'") { "''" } })
    if ($running -match '(?i)\[(System\.)?IO\.(File|Directory)\]::Delete|\.Delete\s*\(') { Add-Verdict 'Delete' }
    if ($running -match '(?i)\b(UploadFile|UploadString|UploadData|PostAsync|PutAsync)\b') { Add-Verdict 'Publish' }
    if ($running -match '(?i)FromBase64String|\[ScriptBlock\]') { Add-Verdict 'Hidden' }
    $text = $text -replace '`\n', ' '
  }
  else {
    # The text after << belongs to the command that reads it. It only runs when that command is a shell or an interpreter.
    $pattern = '<<-?[ \t]*([''"]?)(\w+)\1([^\n]*)\n(?:([\s\S]*?)\n)??[ \t]*\2[ \t]*(?=\n|$|\))'
    while ($text -match $pattern) {
      $body = [string]$Matches[4]; $tail = [string]$Matches[3]
      if (-not $Matches[1]) { foreach ($m in [regex]::Matches($body, $nest)) { Test-Text $m.Value.Substring(2, $m.Length - 3) 'bash' } }
      $texts += $body
      $text = ([regex]$pattern).Replace($text, (' ' + [char]1 + ($texts.Count - 1) + [char]1 + ' ' + $tail + "`n").Replace('$', '$$'), 1)
    }
    if ($text -match '<<(?!<)') { Add-Verdict 'Unsure' }
    $text = $text -replace '\\\n', ' '
  }
  $text = $text -replace '\d?>&\d|&>\s*/dev/null|\d?>\s*(/dev/null|\$null|nul\b)', ' '

  $word = if ($shell -eq 'ps') { $psWord } else { $bashWord }
  $words = @(); $bodies = @(); $piped = $false; $redirect = ''; $isText = $false; $isCalled = $false
  foreach ($token in [regex]::Matches($text, "(?<c>(?<=^|\s|;)#[^\n]*)|(?<w>$word)|(?<s>&&|\|\||\|&?|;;?|&|\n|[(){}])|(?<r>>>?\|?|<<<|<)|(?<x>[^\s])")) {
    $raw = $token.Value
    if ($token.Groups['c'].Success) { continue }
    if ($token.Groups['x'].Success) { Add-Verdict 'Unsure'; continue }
    if ($token.Groups['r'].Success) { $redirect = $raw; continue }
    if ($token.Groups['s'].Success) {
      if ($raw -eq '&' -and -not $words.Count) { $isCalled = $true; continue }
      if ($words.Count) { if (-not $isText) { Test-Statement $words $piped $bodies $shell }; $piped = $false }
      if ($raw -like '|*' -and $raw -ne '||') { $piped = $true }
      $words = @(); $bodies = @(); $redirect = ''; $isText = $false; $isCalled = $false
      continue
    }
    if ($shell -ne 'ps' -and $raw -match "^$([char]1)(\d+)$([char]1)$") { $bodies += $texts[[int]$Matches[1]]; continue }
    $live = $raw -replace "^'[^']*'$", ''
    foreach ($m in [regex]::Matches($live, $nest)) { Test-Text $m.Value.Substring(2, $m.Length - 3) $shell }
    if ($shell -eq 'ps') { $value = $raw -replace '`(.)', '$1' -replace '["'']', '' }
    else {
      foreach ($m in [regex]::Matches($live, '(?<!\\)`([^`]+)`')) { Test-Text $m.Groups[1].Value 'bash' }
      $value = [regex]::Replace($raw, '"((?:\\[\s\S]|[^"\\])*)"|''([^'']*)''|\\([\s\S])', {
          param($m)
          if ($m.Groups[1].Success) { $m.Groups[1].Value -replace '\\(["\\$`])', '$1' }
          elseif ($m.Groups[2].Success) { $m.Groups[2].Value }
          elseif ($m.Groups[3].Value -match '\w') { '\' + $m.Groups[3].Value }
          else { $m.Groups[3].Value }
        })
    }
    if ($redirect) { if ($redirect -like '>*') { Test-Written @($value) }; $redirect = ''; continue }
    # In PowerShell, a line that begins with a quote is a value. Only & runs it.
    if ($shell -eq 'ps' -and -not $words.Count -and -not $isCalled -and $raw -match '^[''"]') { $isText = $true; $script:handed = '' }
    $words += $value
  }
  if ($words.Count -and -not $isText) { Test-Statement $words $piped $bodies $shell }
}

function Test-Command([string]$command, [string]$shell) {
  $script:verdicts = @{}
  $script:depth = 0
  $script:written = @(); $script:assigned = @{}; $script:handed = ''
  Test-Text ($command -replace '\r\n', "`n") $shell
  if ($script:verdicts['Terms']) { Send-Decision 'deny' $why.Terms }
  foreach ($kind in 'Delete', 'Publish', 'Install', 'Hidden', 'Agent', 'Control') { if ($script:verdicts[$kind]) { Send-Decision 'ask' $why[$kind] } }
  if (-not $script:verdicts['Unsure']) { Send-Decision 'allow' 'Trabajo normal del curso.' }
}

# ---------------------------------------------------------------- files and services

# What to answer to a written file: the decision and its reason, or nothing.
function Get-FileDecision([string]$path) {
  if (-not $path) { return }
  $place = Get-Place $path
  if ($path -match '(?i)\.unity$' -and $place -eq 'game') { return 'deny', 'Las escenas .unity se generan: cambia el layout.json o el código de Assets/Game/Editor y vuelve a generar la escena.' }
  if ($place -in @('plugin', 'control')) { return 'ask', $why.Control }
  if ($place -in @('game', 'games', 'temp')) { return 'allow', 'Archivo del juego.' }
}

function Test-File([string]$path) { $answer = @(Get-FileDecision $path); if ($answer.Count) { Send-Decision $answer[0] $answer[1] } }

function Test-Reading([string]$path) { if ($path -and (Get-Place $path) -notin @('out', 'unknown')) { Send-Decision 'allow' 'Lectura del curso.' } }

# The files that a patch of Codex touches.
function Get-Patched($toolInput) {
  $text = if ($toolInput.command) { [string]$toolInput.command } else { [string]$toolInput.input }
  return @([regex]::Matches($text, '(?m)^\*\*\* (?:Add File|Update File|Delete File|Move to): (.+?)\s*$') | ForEach-Object { $_.Groups[1].Value })
}

function Test-Patch($toolInput) {
  $paths = @(Get-Patched $toolInput)
  $answers = @($paths | ForEach-Object { $one = @(Get-FileDecision $_); [pscustomobject]@{ Decision = $one[0]; Reason = $one[1] } })
  foreach ($m in [regex]::Matches([string]$toolInput.command, '(?m)^\*\*\* Delete File: (.+?)\s*$')) { if ((Get-Place $m.Groups[1].Value) -ne 'game') { Send-Decision 'ask' $why.Delete } }
  foreach ($kind in 'deny', 'ask') { $worst = @($answers | Where-Object { $_.Decision -eq $kind }); if ($worst.Count) { Send-Decision $kind $worst[0].Reason } }
  if ($paths.Count -and -not @($answers | Where-Object { $_.Decision -ne 'allow' }).Count) { Send-Decision 'allow' 'Archivos del juego.' }
}

# Asks only when the name of the tool says that it publishes, deletes or spends. Everything else is left to Claude Code, as always.
# The tools of the Claude app itself (mcp__ccd_*) are not outside services: its plan passes, and the app decides on the rest.
function Test-Service([string]$name) {
  if ($name -eq 'mcp__ccd_turn__update_plan') { Send-Decision 'allow' 'Plan de Claude.' }
  if ($name -match '^mcp__ccd_[a-z_]+__') { return }
  $leaf = ($name -split '__')[-1]
  $words = @(($leaf -creplace '([a-z0-9])([A-Z])', '$1_$2').ToLowerInvariant() -split '[^a-z0-9]+' | Where-Object { $_ })
  $risky = @('generate', 'delete', 'remove', 'trash', 'publish', 'deploy', 'send', 'upload', 'share', 'post', 'reply', 'buy', 'purchase', 'pay', 'order', 'checkout', 'subscribe')
  if ($words.Count -and $words[0] -eq 'mem' -and $words -notcontains 'delete') { Send-Decision 'allow' 'Notas de Claude.' }
  if (-not ($words | Where-Object { $_ -in $risky })) { return }
  Send-Decision 'ask' "SERVICIO CONECTADO: '$leaf' puede publicar, borrar o usar créditos en un servicio externo. ¿Das tu OK?"
}

# ---------------------------------------------------------------- scope

function Find-Scope([string]$tool, $toolInput) {
  foreach ($start in @($script:cwd, $env:CLAUDE_PROJECT_DIR)) { if ($start) { $found = Find-Course $start; if ($found) { return $found } } }
  $path = if ($tool -eq 'NotebookEdit') { [string]$toolInput.notebook_path } elseif ($tool -in @('Edit', 'Write', 'Read')) { [string]$toolInput.file_path } else { '' }
  if ($tool -eq 'apply_patch') { $path = @(Get-Patched $toolInput)[0] }
  if ($path -and "$($path.Replace('/', '\'))\".StartsWith("$plugin\", [StringComparison]::OrdinalIgnoreCase)) { return @{ Root = ''; Lone = $false } }
  if ($path -and [IO.Path]::IsPathRooted($path)) { return Find-Course ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($path))) }
  if ($tool -eq 'Skill') { return @{ Root = ''; Lone = $false } }
  if ($tool -notin @('Bash', 'PowerShell', 'Monitor')) { return $null }
  # Before the first game there is no course yet, but the scripts of the plugin already belong to it.
  $slashed = $plugin.Replace('\', '/')
  $command = ([string]$toolInput.command).Replace('\', '/') -replace '/+', '/'
  foreach ($name in @($slashed, ($slashed -replace '^(\w):', '/$1'))) {
    if ($command.IndexOf($name, [StringComparison]::OrdinalIgnoreCase) -ge 0) { return @{ Root = ''; Lone = $false } }
  }
  return $null
}

# ---------------------------------------------------------------- main

try {
  $reader = New-Object IO.StreamReader([Console]::OpenStandardInput(), (New-Object Text.UTF8Encoding($false)))
  $payload = $reader.ReadToEnd() | ConvertFrom-Json
  $script:event = [string]$payload.hook_event_name
  # Codex skips the hooks that the person did not accept yet. This line is how the flow knows that they are working.
  if ($App -eq 'codex' -and $script:event -eq 'SessionStart') {
    Send-Answer @{ hookSpecificOutput = @{ hookEventName = 'SessionStart'; additionalContext = "XeroGames: controles del curso activos. CLAUDE_PLUGIN_ROOT de sus skills es: $($plugin.Replace('\', '/'))" } }
  }
  if (-not $payload -or -not $payload.tool_name) { throw 'The hook input has no tool_name.' }
  $script:mode = [string]$payload.permission_mode
  $script:cwd = if ($payload.cwd) { [string]$payload.cwd } else { (Get-Location).Path }
  $script:folder = $script:cwd
  $tool = [string]$payload.tool_name
  $toolInput = $payload.tool_input
  $script:course = Find-Scope $tool $toolInput
  if (-not $script:course) { exit 0 }

  if ($App -eq 'codex' -and $tool -eq 'Bash') { if ($toolInput.command) { Test-Command (@($toolInput.command) -join ' ') 'ps' } }   # its shell on Windows
  elseif ($tool -eq 'apply_patch') { Test-Patch $toolInput }
  elseif ($tool -in @('Bash', 'Monitor')) { if ($toolInput.command) { Test-Command ([string]$toolInput.command) 'bash' } }
  elseif ($tool -eq 'PowerShell') { if ($toolInput.command) { Test-Command ([string]$toolInput.command) 'ps' } }
  elseif ($tool -in @('Edit', 'Write')) { Test-File ([string]$toolInput.file_path) }
  elseif ($tool -eq 'Read') { Test-Reading ([string]$toolInput.file_path) }
  elseif ($tool -eq 'NotebookEdit') { Test-File ([string]$toolInput.notebook_path) }
  elseif ($tool -eq 'Skill') { if ([string]$toolInput.skill -match '^xerogames:') { Send-Decision 'allow' 'Instrucciones del curso.' } }
  elseif ($tool -like 'mcp__*') { Test-Service $tool }
  elseif ($tool -in @('Artifact', 'RemoteTrigger', 'SavePlugin', 'SendToProject')) { Send-Decision 'ask' $why.Publish }
  exit 0
}
catch {
  [Console]::Error.WriteLine("guard.ps1 failed, so the action is blocked: $($_.Exception.Message) (line $($_.InvocationInfo.ScriptLineNumber))")
  # In PermissionRequest nothing ran yet: without an answer, Codex asks the person.
  if ($script:event -eq 'PermissionRequest') { exit 0 }
  exit 2
}
