# secp-triage one-line installer for Windows (PowerShell 5.1+)
# Usage:
#   irm https://cdn.jsdelivr.net/gh/xxxl112/secp-triage@main/install-windows.ps1 | iex
# Override: $env:SECP_TRIAGE_BIN, $env:SECP_TRIAGE_SKILL_DIR, $env:SECP_DIST_BASE
$ErrorActionPreference = 'Stop'

$DistBase = if ($env:SECP_DIST_BASE) { $env:SECP_DIST_BASE } else { 'https://cdn.jsdelivr.net/gh/xxxl112/secp-triage@main' }
$Mirrors = @($DistBase, 'https://raw.githubusercontent.com/xxxl112/secp-triage/main')

function Get-DistFile {
    param([string]$Name, [string]$Dest)
    foreach ($m in $Mirrors) {
        try {
            Invoke-WebRequest -Uri "$m/$Name" -OutFile $Dest -UseBasicParsing
            if ((Get-Item -LiteralPath $Dest).Length -gt 0) { return $true }
        } catch { }
    }
    return $false
}

$bin = if ($env:SECP_TRIAGE_BIN) { $env:SECP_TRIAGE_BIN } else { Join-Path $HOME 'bin' }
$skillDir = if ($env:SECP_TRIAGE_SKILL_DIR) { $env:SECP_TRIAGE_SKILL_DIR } else { Join-Path $HOME '.agents\skills\secp-triage' }
New-Item -ItemType Directory -Force -Path $bin, $skillDir | Out-Null

$cli = Join-Path $bin 'secp-triage-CLI.py'
$skl = Join-Path $skillDir 'SKILL.md'

Write-Host 'Downloading secp-triage ...'
if (-not (Get-DistFile 'secp-triage-CLI' $cli)) { throw 'Download failed: secp-triage-CLI (set SECP_DIST_BASE to a reachable mirror)' }
if (-not (Get-DistFile 'SKILL.md' $skl)) { throw 'Download failed: SKILL.md' }

# launcher: prefer Python Launcher (py -3), fall back to python
$cmdPath = Join-Path $bin 'secp-triage-CLI.cmd'
$lines = @(
    '@echo off',
    'set "PY=python"',
    'where py >nul 2>nul && set "PY=py -3"',
    '%PY% "%~dp0secp-triage-CLI.py" %*'
)
Set-Content -Path $cmdPath -Value $lines -Encoding ASCII

Write-Host "CLI   : $cli"
Write-Host "SKILL : $skl"

# add to user PATH if missing (only for default install location)
$isDefaultBin = -not $env:SECP_TRIAGE_BIN
if ($isDefaultBin) {
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ([string]::IsNullOrEmpty($userPath)) { $userPath = '' }
    $parts = $userPath -split ';' | Where-Object { $_ -ne '' }
    if ($parts -notcontains $bin) {
        $newPath = ($parts + $bin) -join ';'
        [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
        Write-Host "Added to user PATH: $bin (open a new terminal to take effect)"
    }
}
if (($env:PATH -split ';') -notcontains $bin) { $env:PATH = "$env:PATH;$bin" }

# probe a real Python 3.8+ (skip Windows Store stub aliases)
$pyExe = $null
$usePy3 = $false
foreach ($cand in @('python', 'python3', 'py')) {
    $g = Get-Command $cand -CommandType Application -ErrorAction SilentlyContinue
    if ($null -eq $g) { continue }
    $pyArgs = @()
    if ($cand -eq 'py') { $pyArgs = @('-3') }
    try {
        $ver = & $g.Source @pyArgs -c "import sys;print(sys.version_info[0])" 2>$null
        if ($LASTEXITCODE -eq 0 -and "$ver".Trim() -eq '3') {
            $pyExe = $g.Source
            if ($cand -eq 'py') { $usePy3 = $true }
            break
        }
    } catch { }
}

Write-Host 'Done.'
if ($pyExe) {
    if ($usePy3) { & $pyExe -3 $cli about } else { & $pyExe $cli about }
} else {
    Write-Host 'NOTE: Python 3.8+ not found on this machine.'
    Write-Host '      Install from https://www.python.org/downloads/ (tick "Add python.exe to PATH"),'
    Write-Host '      then run: secp-triage-CLI about'
}
