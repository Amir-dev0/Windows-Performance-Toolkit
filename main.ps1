
# ==========================================
# Windows Performance Toolkit
# Phase 2 - Performance Analysis
# ==========================================

$ErrorActionPreference = "Stop"

$Root = $PSScriptRoot

# Load modules
. "$Root\Modules\System\Get-SystemInfo.ps1"
. "$Root\Modules\Assessment\Get-TopProcesses.ps1"
. "$Root\Modules\Assessment\Invoke-PerformanceAnalysis.ps1"
. "$Root\Modules\Browser\Get-ChromeUsage.ps1"
. "$Root\Modules\Assessment\Get-StartupApps.ps1"
. "$Root\Modules\Assessment\Invoke-StartupAnalysis.ps1"
. "$Root\Modules\Assessment\Get-StartupAppDetails.ps1"
. "$Root\Modules\Assessment\Invoke-StartupDetailsAnalysis.ps1"

Write-Host ""
Write-Host "Windows Performance Toolkit" -ForegroundColor Cyan
Write-Host "Starting Performance Assessment..." -ForegroundColor Yellow

# Load configuration
$SettingsPath = Join-Path $Root "Config\settings.json"

if (-not (Test-Path $SettingsPath)) {
    throw "Settings file not found: $SettingsPath"
}

$Settings = Get-Content $SettingsPath -Raw |
    ConvertFrom-Json

# Collect system information
$System = Get-SystemInfo

# Collect top processes
$Processes = @(Get-TopProcesses)

# Collect Chrome information
$Chrome = Get-ChromeUsage

# Collect Startup Applications
$StartupApps = @(Get-StartupApps)

$StartupDetails = @(
    Get-StartupAppDetails -StartupApps $StartupApps
)

$StartupSecurityFindings = @(
    Invoke-StartupDetailsAnalysis -StartupDetails $StartupDetails
)

# Analyze Startup Applications
$StartupFindings = @(
    Invoke-StartupAnalysis -StartupApps $StartupApps
)

Write-Host "Startup Findings: $($StartupFindings.Count)" -ForegroundColor Cyan

Write-Host "Startup Applications Found: $($StartupApps.Count)" -ForegroundColor Cyan

# Run Performance Analysis
$Findings = @(
    Invoke-PerformanceAnalysis `
        -System $System `
        -Processes $Processes `
        -Chrome $Chrome `
        -Settings $Settings
)

# Build report
$Report = [PSCustomObject]@{
    ScanDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    System = $System
    TopProcesses = $Processes
    Chrome = $Chrome
    StartupApps = $StartupApps
    Findings = $Findings
    StartupFindings = $StartupFindings
    StartupDetails  = $StartupDetails
    StartupSecurityFindings = $StartupSecurityFindings
}

# Create Reports directory
$ReportPath = Join-Path $Root "Reports"

if (-not (Test-Path $ReportPath)) {
    New-Item -ItemType Directory `
        -Path $ReportPath -Force | Out-Null
}

# Export JSON
$FileName = "Assessment_$(Get-Date -Format 'yyyyMMdd_HHmmss').json"

$FullPath = Join-Path $ReportPath $FileName

$Report | ConvertTo-Json -Depth 6 |
    Set-Content -Path $FullPath -Encoding UTF8

# Display findings
Write-Host ""
Write-Host "========== ANALYSIS RESULTS ==========" -ForegroundColor Cyan

if ($Findings.Count -eq 0) {

    Write-Host "No findings detected." -ForegroundColor Green

} else {

    foreach ($Finding in $Findings) {

        $Color = switch ($Finding.Severity) {
            "Warning" { "Yellow" }
            "Info"    { "Cyan" }
            default   { "White" }
        }

        Write-Host ""
        Write-Host "[$($Finding.Severity)] $($Finding.Title)" -ForegroundColor $Color
        Write-Host "Current Value: $($Finding.CurrentValue)"
        Write-Host "Recommendation: $($Finding.Recommendation)"
    }
}

Write-Host ""
Write-Host "Assessment Completed!" -ForegroundColor Green
Write-Host "Report saved: $FullPath" -ForegroundColor Cyan