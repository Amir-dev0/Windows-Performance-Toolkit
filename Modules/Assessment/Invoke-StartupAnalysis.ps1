
# ==========================================
# Startup Applications Analysis
# ==========================================

function Invoke-StartupAnalysis {

    param(
        [Parameter(Mandatory)]
        [array]$StartupApps
    )

    $Findings = @()

    # 1. Check incomplete entries
    foreach ($App in $StartupApps) {

        if ([string]::IsNullOrWhiteSpace($App.Name)) {

            $Findings += [PSCustomObject]@{
                Category = "Startup"
                Severity = "Warning"
                Title = "Missing Application Name"
                CurrentValue = $App.Command
                Recommendation = "Review this startup entry."
            }
        }

        if ([string]::IsNullOrWhiteSpace($App.Command)) {

            $Findings += [PSCustomObject]@{
                Category = "Startup"
                Severity = "Warning"
                Title = "Missing Startup Command"
                CurrentValue = $App.Name
                Recommendation = "Review the startup entry configuration."
            }
        }
    }

    # 2. Check duplicate commands
    $ValidApps = @(
        $StartupApps | Where-Object {
            -not [string]::IsNullOrWhiteSpace($_.Command)
        }
    )

    $DuplicateGroups = $ValidApps |
        Group-Object {
            $_.Command.Trim().ToLowerInvariant()
        } |
        Where-Object { $_.Count -gt 1 }

    foreach ($Group in $DuplicateGroups) {

        $Findings += [PSCustomObject]@{
            Category = "Startup"
            Severity = "Info"
            Title = "Duplicate Startup Command"
            CurrentValue = "$($Group.Count) entries"
            Recommendation = "Review entries with the same startup command."
        }
    }

    return $Findings
}