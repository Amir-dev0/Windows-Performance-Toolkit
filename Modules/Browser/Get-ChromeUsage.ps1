
function Get-ChromeUsage {

    $Chrome = Get-Process -Name chrome `
        -ErrorAction SilentlyContinue

    if (-not $Chrome) {

        return [PSCustomObject]@{
            Running = $false
            ProcessCount = 0
            TotalMemory_MB = 0
        }
    }

    $TotalMemory = (
        $Chrome | Measure-Object `
            -Property WorkingSet64 -Sum
    ).Sum

    [PSCustomObject]@{
        Running = $true
        ProcessCount = $Chrome.Count
        TotalMemory_MB = [math]::Round(
            $TotalMemory / 1MB, 2
        )
    }
}