$ErrorActionPreference = 'Stop'
$ProjectRoot = $PSScriptRoot
$Url = 'http://localhost:4173'
$BrowserUrl = 'http://localhost:4173/?welcome=0'
$LocalHost = '127.0.0.1'
$Port = 4173
$HealthUrl = "http://${LocalHost}:$Port/"
$VitePath = Join-Path $ProjectRoot 'node_modules\vite\bin\vite.js'
$StatePath = Join-Path $ProjectRoot '.gev-logs\launcher.json'
$StdoutPath = Join-Path $ProjectRoot '.gev-logs\dev.stdout.log'
$StderrPath = Join-Path $ProjectRoot '.gev-logs\dev.stderr.log'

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

if (-not (Test-Path -LiteralPath $VitePath)) { throw "Dependencies are missing. Run npm ci in $ProjectRoot first." }
New-Item -ItemType Directory -Force -Path (Split-Path $StatePath) | Out-Null

$ownedProcess = $null
if (Test-Path -LiteralPath $StatePath) {
    try {
        $saved = Get-Content -LiteralPath $StatePath -Raw | ConvertFrom-Json
        $candidate = Get-CimInstance Win32_Process -Filter "ProcessId=$($saved.ProcessId)" -ErrorAction SilentlyContinue
        if (Test-ProjectViteProcess $candidate) { $ownedProcess = $candidate }
    } catch { }
}

# Recover the project process from its exact Vite path and loopback port if the
# generated PID file was removed or became stale. Never adopt another listener.
if (-not $ownedProcess) { $ownedProcess = Get-ProjectListenerProcess }
if ($ownedProcess) {
    [pscustomobject]@{ ProcessId = [int]$ownedProcess.ProcessId; VitePath = $VitePath; StartedAt = (Get-Date).ToString('o') } |
        ConvertTo-Json | Set-Content -LiteralPath $StatePath -Encoding UTF8
}

if (-not $ownedProcess) {
    $listeners = @(Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue)
    if ($listeners.Count -gt 0) { throw "Port $Port is already in use. The listener is not this project's loopback Vite process; stop it manually after identifying it." }

    $node = (Get-Command node.exe -ErrorAction Stop).Source
    $arguments = '"{0}" --host {1} --port {2} --strictPort' -f $VitePath, $LocalHost, $Port
    $process = Start-Process -FilePath $node -ArgumentList $arguments -WorkingDirectory $ProjectRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput $StdoutPath -RedirectStandardError $StderrPath
    $projectPid = $process.Id
    [pscustomobject]@{ ProcessId = $projectPid; VitePath = $VitePath; StartedAt = (Get-Date).ToString('o') } |
        ConvertTo-Json | Set-Content -LiteralPath $StatePath -Encoding UTF8

    $ready = $false
    for ($i = 0; $i -lt 40; $i++) {
        Start-Sleep -Milliseconds 500
        try {
            $response = Invoke-WebRequest -Uri $HealthUrl -UseBasicParsing -TimeoutSec 2
            if ($response.StatusCode -eq 200) { $ready = $true; break }
        } catch { }
        if ($process.HasExited) { break }
    }
    if (-not $ready) {
        Write-Host "Server did not become ready. See $StderrPath and $StdoutPath" -ForegroundColor Red
        throw "Server did not become ready; inspect $StderrPath and $StdoutPath"
    }
} else {
    $projectPid = [int]$ownedProcess.ProcessId
    $ready = $false
    for ($i = 0; $i -lt 20; $i++) {
        $listener = @(Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue | Where-Object { $_.OwningProcess -eq $projectPid })
        if ($listener.Count -gt 0) { $ready = $true; break }
        Start-Sleep -Milliseconds 500
    }
    if (-not $ready) { throw "This project's Vite process (PID $projectPid) exists but is not listening on port $Port. Check $StderrPath and $StdoutPath." }
}

Write-Host "God's Eye View is running at $Url"
Write-Host "Project PID: $projectPid"
Start-Process $BrowserUrl
