
# ==========================================
# Windows Performance Toolkit
# Phase 1 - System Assessment
# ==========================================

$ErrorActionPreference = "Stop"

$Root = $PSScriptRoot

# Load modules
. "$Root\Modules\System\Get-SystemInfo.ps1"
. "$Root\Modules\Assessment\Get-TopProcesses.ps1"
. "$Root\Modules\Browser\Get-ChromeUsage.ps1"

Write-Host ""
Write-Host "Windows Performance Toolkit" -ForegroundColor Cyan
Write-Host "Starting System Assessment..." -ForegroundColor Yellow

# Collect system information
$System = Get-SystemInfo

# Collect top processes
$Processes = @(Get-TopProcesses)

# Collect Chrome information
$Chrome = Get-ChromeUsage

# Build report
$Report = [PSCustomObject]@{
    ScanDate = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    System = $System
    TopProcesses = $Processes
    Chrome = $Chrome
}

# Create Reports directory
$ReportPath = Join-Path $Root "Reports"

if (-not (Test-Path $ReportPath)) {
    New-Item -ItemType Directory `
        -Path $ReportPath | Out-Null
}

# Export JSON
$FileName = "Assessment_$(Get-Date -Format 'yyyyMMdd_HHmmss').json"

$Report | ConvertTo-Json -Depth 5 |
    Set-Content -Path (
        Join-Path $ReportPath $FileName
    ) -Encoding UTF8

Write-Host ""
Write-Host "Assessment Completed!" -ForegroundColor Green

Write-Host "RAM Usage: $($System.RAM_Usage_Percent)%"
Write-Host "Chrome Running: $($Chrome.Running)"
Write-Host "Chrome Memory: $($Chrome.TotalMemory_MB) MB"
Write-Host ""
Write-Host "Report saved: Reports\$FileName" -ForegroundColor Cyan