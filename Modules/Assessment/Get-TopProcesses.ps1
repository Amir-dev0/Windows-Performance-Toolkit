
function Get-TopProcesses {

    Get-Process |
        Sort-Object WorkingSet64 -Descending |
        Select-Object -First 10 `
            ProcessName,
            Id,
            @{
                Name = "Memory_MB"
                Expression = {
                    [math]::Round(
                        $_.WorkingSet64 / 1MB, 2
                    )
                }
            },
            @{
                Name = "CPU_Total_Seconds"
                Expression = {
                    [math]::Round(
                        $_.CPU, 2
                    )
                }
            }
}