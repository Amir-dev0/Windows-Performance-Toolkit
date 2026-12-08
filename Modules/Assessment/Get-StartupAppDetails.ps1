
# ==========================================
# Startup Application Details
# ==========================================

function Get-StartupAppDetails {

    param(
        [Parameter(Mandatory)]
        [array]$StartupApps
    )

    foreach ($App in $StartupApps) {

        $Command = [Environment]::ExpandEnvironmentVariables(
            [string]$App.Command
        )

        $ExecutablePath = $null

        # Extract executable path from command
        if ($Command -match '^\s*"([^"]+\.exe)"') {

            $ExecutablePath = $Matches[1]
        }
        elseif ($Command -match '(?i)^\s*(.+?\.exe)(?=\s|$)') {

            $ExecutablePath = $Matches[1].Trim()
        }

        $FileExists = $null
        $SignatureStatus = "Unresolved"
        $SignerSubject = $null

        if ($ExecutablePath) {

            # Resolve executable path
            if (Test-Path -LiteralPath $ExecutablePath -PathType Leaf) {

                $ResolvedPath = (Resolve-Path -LiteralPath $ExecutablePath).Path
            }
            else {

                $ResolvedCommand = Get-Command `
                    -Name $ExecutablePath `
                    -CommandType Application `
                    -ErrorAction SilentlyContinue

                if ($ResolvedCommand) {
                    $ResolvedPath = $ResolvedCommand.Source
                }
                else {
                    $ResolvedPath = $null
                }
            }

            if ($ResolvedPath) {

                $FileExists = $true

                # Check digital signature
                try {

                    $Signature = Get-AuthenticodeSignature `
                        -FilePath $ResolvedPath `
                        -ErrorAction Stop

                    $SignatureStatus = [string]$Signature.Status

                    if ($Signature.SignerCertificate) {
                        $SignerSubject = $Signature.SignerCertificate.Subject
                    }
                }
                catch {

                    $SignatureStatus = "CheckFailed"
                }
            }
            else {

                $FileExists = $false
                $SignatureStatus = "FileNotFound"
            }
        }

        [PSCustomObject]@{
            Name            = $App.Name
            Command         = $App.Command
            Location        = $App.Location
            User            = $App.User
            ExecutablePath  = $ExecutablePath
            FileExists      = $FileExists
            SignatureStatus = $SignatureStatus
            SignerSubject   = $SignerSubject
        }
    }
}
