
function Invoke-StartupDetailsAnalysis {

    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [array]$StartupDetails
    )

    $Findings = foreach ($App in $StartupDetails) {

        # 1. بررسی وجود فایل اجرایی
        if ($App.FileExists -eq $false) {

            [PSCustomObject]@{
                Category     = "Startup Security"
                Severity     = "Warning"
                Title        = "Startup Executable Not Found"
                CurrentValue = $App.ExecutablePath
                Recommendation = "Review the startup entry and verify whether the missing executable is still required."
            }

            continue
        }

        # 2. بررسی وضعیت امضای دیجیتال
        switch ($App.SignatureStatus) {

            "NotSigned" {
                [PSCustomObject]@{
                    Category       = "Startup Security"
                    Severity       = "Info"
                    Title          = "Unsigned Startup Application"
                    CurrentValue   = $App.Name
                    Recommendation = "Verify the application source and publisher before trusting it."
                }
            }

            "HashMismatch" {
                [PSCustomObject]@{
                    Category       = "Startup Security"
                    Severity       = "Critical"
                    Title          = "Startup Signature Hash Mismatch"
                    CurrentValue   = $App.Name
                    Recommendation = "Do not trust the file until its integrity and source have been verified."
                }
            }

            "NotTrusted" {
                [PSCustomObject]@{
                    Category       = "Startup Security"
                    Severity       = "Warning"
                    Title          = "Untrusted Startup Signature"
                    CurrentValue   = $App.Name
                    Recommendation = "Verify the certificate chain and application publisher."
                }
            }

            { $_ -in "UnknownError", "CheckFailed" } {
                [PSCustomObject]@{
                    Category       = "Startup Security"
                    Severity       = "Warning"
                    Title          = "Startup Signature Check Failed"
                    CurrentValue   = $App.Name
                    Recommendation = "Repeat the signature check and investigate the cause of the failure."
                }
            }

            "Unresolved" {
                [PSCustomObject]@{
                    Category       = "Startup Security"
                    Severity       = "Info"
                    Title          = "Startup Executable Could Not Be Identified"
                    CurrentValue   = $App.Command
                    Recommendation = "Review the startup command to identify its executable or script."
                }
            }
        }
    }

    return @($Findings)
}
