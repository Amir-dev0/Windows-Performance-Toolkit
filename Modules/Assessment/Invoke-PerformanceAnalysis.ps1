function Invoke-PerformanceAnalysis {

    param(
        [Parameter(Mandatory)]
        $System,

        [Parameter(Mandatory)]
        $Processes,

        [Parameter(Mandatory)]
        $Chrome,

        [Parameter(Mandatory)]
        $Settings
    )

    $Findings = @()
    $Thresholds = $Settings.Thresholds

    # 1. RAM Analysis
    if ($System.RAM_Usage_Percent -ge $Thresholds.RAMUsagePercent) {

        $Findings += [PSCustomObject]@{
            Category = "Memory"
            Severity = "Warning"
            Title = "High RAM Usage"
            CurrentValue = "$($System.RAM_Usage_Percent)%"
            Recommendation = "Review high memory consuming processes."
        }
    }

    # 2. Disk Analysis
    foreach ($Disk in $System.Disks) {

        if ($Disk.FreePercent -lt $Thresholds.DiskFreePercent) {

            $Findings += [PSCustomObject]@{
                Category = "Storage"
                Severity = "Warning"
                Title = "Low Disk Space"
                CurrentValue = "$($Disk.Drive) - $($Disk.FreePercent)% Free"
                Recommendation = "Analyze disk usage and identify large files."
            }
        }
    }

    # 3. Chrome Analysis
    if (
        $Chrome.Running -and
        $Chrome.TotalMemory_MB -ge $Thresholds.ChromeMemoryMB
    ) {

        $Findings += [PSCustomObject]@{
            Category = "Browser"
            Severity = "Info"
            Title = "High Chrome Memory Usage"
            CurrentValue = "$($Chrome.TotalMemory_MB) MB"
            Recommendation = "Review Chrome tabs and extensions."
        }
    }

    # 4. Top Process Information
    if ($Processes.Count -gt 0) {

        $TopProcess = $Processes | Select-Object -First 1

        $Findings += [PSCustomObject]@{
            Category = "Process"
            Severity = "Info"
            Title = "Top Memory Consumer"
            CurrentValue = "$($TopProcess.ProcessName) - $($TopProcess.Memory_MB) MB"
            Recommendation = "Review this process if memory usage is unexpected."
        }
    }

    # 5. Per-Process Memory Analysis
    foreach ($Process in $Processes) {

        if ($Process.Memory_MB -ge $Thresholds.ProcessMemoryMB) {

            $Findings += [PSCustomObject]@{
                Category = "Process"
                Severity = "Warning"
                Title = "High Process Memory Usage"
                CurrentValue = "$($Process.ProcessName) (PID: $($Process.Id)) - $($Process.Memory_MB) MB"
                Recommendation = "Review this process and verify whether its memory usage is expected."
            }
        }
    }

    # 6. Per-Process CPU Analysis
    foreach ($Process in $Processes) {

        if (
            $null -ne $Process.CPU_Percent -and
            $Process.CPU_Percent -ge $Thresholds.ProcessCPUPercent
        ) {

            $Findings += [PSCustomObject]@{
                Category = "Process"
                Severity = "Warning"
                Title = "High Process CPU Usage"
                CurrentValue = "$($Process.ProcessName) (PID: $($Process.Id)) - $($Process.CPU_Percent)%"
                Recommendation = "Review this process and verify whether its CPU usage is expected."
            }
        }
    }

    return $Findings
}
