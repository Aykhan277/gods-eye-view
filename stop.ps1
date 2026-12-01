$ErrorActionPreference = 'Stop'
$ProjectRoot = $PSScriptRoot
$Port = 4173
$StatePath = Join-Path $ProjectRoot '.gev-logs\launcher.json'
$VitePath = Join-Path $ProjectRoot 'node_modules\vite\bin\vite.js'

function Test-ProjectViteProcess {
    param($Candidate)
    if (-not $Candidate -or -not $Candidate.CommandLine) { return $false }
    $command = [string]$Candidate.CommandLine
    $hasProjectVite = $command.IndexOf($VitePath, [System.StringComparison]::OrdinalIgnoreCase) -ge 0
    $hasLoopback = $command -match '(?i)--host(?:=|\s+)127\.0\.0\.1(?:\s|$)'
    $hasPort = $command -match "(?i)--port(?:=|\s+)$Port(?:\s|$)"
    return $hasProjectVite -and $hasLoopback -and $hasPort
}

function Get-ProjectListenerProcess {
    $listeners = @(Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue)
    foreach ($listener in $listeners) {
        $candidate = Get-CimInstance Win32_Process -Filter "ProcessId=$($listener.OwningProcess)" -ErrorAction SilentlyContinue
        if (Test-ProjectViteProcess $candidate) { return $candidate }
    }
    return $null
}

$projectProcess = $null
if (-not (Test-Path -LiteralPath $StatePath)) {
    $projectProcess = Get-ProjectListenerProcess
} else {
    try { $saved = Get-Content -LiteralPath $StatePath -Raw | ConvertFrom-Json }
    catch { throw "Launcher state is unreadable: $StatePath" }
    $candidate = Get-CimInstance Win32_Process -Filter "ProcessId=$($saved.ProcessId)" -ErrorAction SilentlyContinue
    if (Test-ProjectViteProcess $candidate) { $projectProcess = $candidate }
    if (-not $projectProcess) { $projectProcess = Get-ProjectListenerProcess }
}

if (-not $projectProcess) {
    if (Test-Path -LiteralPath $StatePath) { Remove-Item -LiteralPath $StatePath -Force }
    Write-Host "God's Eye View is not running on port $Port."
    return
}

Stop-Process -Id ([int]$projectProcess.ProcessId) -ErrorAction Stop
if (Test-Path -LiteralPath $StatePath) { Remove-Item -LiteralPath $StatePath -Force }
Write-Host "Stopped this project's Vite process (PID $($projectProcess.ProcessId))."
