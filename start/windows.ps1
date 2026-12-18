# Built-in Windows PowerShell launcher. No Go/Node runtime is required.
$ErrorActionPreference = 'Stop'
try {
    $localchatRoot = Split-Path -Parent $PSScriptRoot
    $localchatPort = $env:LOCALCHAT_PORT
    if ([string]::IsNullOrWhiteSpace($localchatPort)) {
        $localchatEnv = Join-Path $localchatRoot '.env'
        if (Test-Path -LiteralPath $localchatEnv) {
            foreach ($line in Get-Content -LiteralPath $localchatEnv) {
                if ($line -match '^\s*(?:export\s+)?LOCALCHAT_PORT\s*=(.*)$') {
                    $localchatPort = ($Matches[1] -split '#', 2)[0].Trim().Trim('"').Trim("'")
                }
            }
        }
    }
    if ([string]::IsNullOrWhiteSpace($localchatPort)) { $localchatPort = '8787' }
    if ($localchatPort -notmatch '^\d{1,5}$' -or [int]$localchatPort -lt 1 -or [int]$localchatPort -gt 65535) {
        throw 'LOCALCHAT_PORT must be a number from 1 to 65535.'
    }
    $localchatArchitecture = $env:PROCESSOR_ARCHITEW6432
    if ([string]::IsNullOrWhiteSpace($localchatArchitecture)) { $localchatArchitecture = $env:PROCESSOR_ARCHITECTURE }
    switch ($localchatArchitecture.ToUpperInvariant()) {
        'AMD64' { $localchatArch = 'amd64' }
        'ARM64' { $localchatArch = 'arm64' }
        default { throw 'Supported Windows CPU architectures: amd64 and arm64.' }
    }
    $localchatFilename = "lumen-windows-$localchatArch.exe"
    $localchatBinary = $null
    $candidates = @(
        'lumen.exe', $localchatFilename, "release\$localchatFilename",
        'easylan.exe', "easylan-windows-$localchatArch.exe", "release\easylan-windows-$localchatArch.exe",
        'localchat.exe', "localchat-windows-$localchatArch.exe", "release\localchat-windows-$localchatArch.exe"
    )
    foreach ($relative in $candidates) {
        $candidate = Join-Path $localchatRoot $relative
        if (Test-Path -LiteralPath $candidate -PathType Leaf) { $localchatBinary = $candidate; break }
    }
    if (-not $localchatBinary) {
        throw "Missing $localchatFilename. Put it in the project root or release/, or build the project first (see README.md)."
    }
    Write-Host "Starting Lumen on port $localchatPort..."
    Write-Host "Binary: $localchatBinary"
    Set-Location -LiteralPath $localchatRoot
    & $localchatBinary -addr "0.0.0.0:$localchatPort" @args
    exit $LASTEXITCODE
} catch {
    Write-Host "Lumen: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
