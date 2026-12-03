$now = Get-Date -Format "MMddyy"
install-packageProvider -Name NuGet -MinimumVersion 2.8.5.201 -force
Install-Script -Name Get-WindowsAutoPilotInfo -force
& 'C:\Program Files\WindowsPowerShell\Scripts\Get-WindowsAutoPilotInfo.ps1' -OutputFile "$PSScriptRoot\AutoPilotHWID_$now.csv" -append
read-host -prompt "Click Enter to close"