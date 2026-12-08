
function Get-SystemInfo {

    $OS = Get-CimInstance Win32_OperatingSystem
    $CPU = Get-CimInstance Win32_Processor

    $TotalRAM = [math]::Round(
        $OS.TotalVisibleMemorySize / 1MB, 2
    )

    $FreeRAM = [math]::Round(
        $OS.FreePhysicalMemory / 1MB, 2
    )

    $UsedRAM = $TotalRAM - $FreeRAM

    $RAMUsage = if ($TotalRAM -gt 0) {
        [math]::Round(($UsedRAM / $TotalRAM) * 100, 2)
    } else {
        0
    }

    $Disks = Get-CimInstance Win32_LogicalDisk `
        -Filter "DriveType=3" |
        ForEach-Object {

            [PSCustomObject]@{
                Drive = $_.DeviceID
                TotalGB = [math]::Round($_.Size / 1GB, 2)
                FreeGB = [math]::Round($_.FreeSpace / 1GB, 2)
                FreePercent = if ($_.Size -gt 0) {
                    [math]::Round(
                        ($_.FreeSpace / $_.Size) * 100, 2
                    )
                } else { 0 }
            }
        }

    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        Windows = $OS.Caption
        Version = $OS.Version
        CPU = $CPU.Name
        RAM_Total_GB = $TotalRAM
        RAM_Free_GB = $FreeRAM
        RAM_Usage_Percent = $RAMUsage
        Disks = @($Disks)
    }
}
