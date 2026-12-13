# Wires agent-home into Claude Code, Codex, Gemini CLI, and Antigravity. Safe to re-run any time.
$ErrorActionPreference = 'Stop'
$home_ = Split-Path -Parent $MyInvocation.MyCommand.Path
$agents = Join-Path $home_ 'AGENTS.md'

function Ensure-HardLink([string]$targetPath, [string]$label) {
  $parent = Split-Path -Parent $targetPath
  New-Item -ItemType Directory -Force $parent | Out-Null
  $same = (Test-Path $targetPath) -and ((fsutil hardlink list $targetPath) -match 'agent-home\\AGENTS\.md')
  if (-not $same) {
    if ((Test-Path $targetPath) -and (Get-Item $targetPath).Length -gt 0) {
      Copy-Item $targetPath "$targetPath.bak" -Force
    }
    if (Test-Path $targetPath) { Remove-Item $targetPath -Force }
    New-Item -ItemType HardLink -Path $targetPath -Target $agents | Out-Null
    "$label`: linked -> $targetPath"
  }
}

# Claude: CLAUDE.md that imports the shared file
$claudeMd = "$env:USERPROFILE\.claude\CLAUDE.md"
$import = '@~/.t3/agent-home/AGENTS.md'
if (-not (Test-Path $claudeMd) -or ((Get-Content $claudeMd -Raw) -notmatch [regex]::Escape($import))) {
  if (Test-Path $claudeMd) { Copy-Item $claudeMd "$claudeMd.bak" -Force; [IO.File]::AppendAllText($claudeMd, "`n$import`n") }
  else { [IO.File]::WriteAllText($claudeMd, "$import`n") }
  "claude: CLAUDE.md imports agent-home"
}

# Codex, Gemini CLI, and Antigravity global rules: hard links (re-made if an editor broke them)
Ensure-HardLink "$env:USERPROFILE\.codex\AGENTS.md" "codex"
Ensure-HardLink "$env:USERPROFILE\.gemini\GEMINI.md" "gemini"
Ensure-HardLink "$env:USERPROFILE\.gemini\config\GEMINI.md" "antigravity"

# Skills: junction each skill into Claude, Codex (.agents/skills), Gemini CLI, and Antigravity
# Note: Codex reads ~/.agents/skills and ~/.codex/skills, so we only link into ~/.agents/skills to avoid duplicates.
$targets = @(
  "$env:USERPROFILE\.claude\skills",
  "$env:USERPROFILE\.agents\skills",
  "$env:USERPROFILE\.gemini\skills",
  "$env:USERPROFILE\.gemini\config\skills"
)
Get-ChildItem (Join-Path $home_ 'skills') -Directory | Where-Object { $_.Name -notlike '_*' } | ForEach-Object {
  foreach ($t in $targets) {
    New-Item -ItemType Directory -Force $t | Out-Null
    $link = Join-Path $t $_.Name
    if (-not (Test-Path $link)) {
      New-Item -ItemType Junction -Path $link -Target $_.FullName | Out-Null
      "skill: $($_.Name) -> $t"
    } elseif (-not (Get-Item $link).LinkType) {
      Write-Warning "$link is a real folder; skipped (move it into agent-home/skills to manage it here)"
    }
  }
}
"done"
