$ProjectRoot = $PSScriptRoot
$Url = 'http://localhost:4173'
$LocalHost = '127.0.0.1'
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
if (Test-Path -LiteralPath $StatePath) {
    try {
        $saved = Get-Content -LiteralPath $StatePath -Raw | ConvertFrom-Json
        $candidate = Get-CimInstance Win32_Process -Filter "ProcessId=$($saved.ProcessId)" -ErrorAction SilentlyContinue
        if (Test-ProjectViteProcess $candidate) { $projectProcess = $candidate }
    } catch { }
}
if (-not $projectProcess) { $projectProcess = Get-ProjectListenerProcess }

if (-not $projectProcess) {
    Write-Host "Not running: $Url"
    return
}

$projectPid = [int]$projectProcess.ProcessId
$listener = @(Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue | Where-Object { $_.OwningProcess -eq $projectPid })
if ($listener.Count -gt 0) {
    Write-Host "Running: $Url (PID $projectPid)"
    $listener | Select-Object LocalAddress,LocalPort,OwningProcess | Format-Table -AutoSize
} else {
    Write-Host "Project process detected but not listening on port $Port (PID $projectPid)"
}
Write-Host "Command: $($projectProcess.CommandLine)"
