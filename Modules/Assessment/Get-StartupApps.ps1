
# ==========================================
# Startup Applications Assessment
# ==========================================

function Get-StartupApps {

    try {

        $StartupApps = Get-CimInstance `
            -ClassName Win32_StartupCommand `
            -ErrorAction Stop

        $Results = foreach ($App in $StartupApps) {

            [PSCustomObject]@{
                Name     = $App.Name
                Command  = $App.Command
                Location = $App.Location
                User     = $App.User
            }
        }

        return @($Results)
    }
    catch {

        Write-Error "Failed to collect startup applications: $($_.Exception.Message)"
    }
}
