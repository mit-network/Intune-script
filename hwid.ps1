#Requires -RunAsAdministrator

try {
    Write-Host "Dang khoi tao..." -ForegroundColor Cyan

    # TLS 1.2
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    # Cho phep script chay trong session hien tai
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

    # Cai dat script neu chua co
    if (-not (Get-Command Get-WindowsAutopilotInfo.ps1 -ErrorAction SilentlyContinue)) {
        Write-Host "Dang cai dat Get-WindowsAutopilotInfo..." -ForegroundColor Yellow

        Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -ErrorAction Stop

        if (-not (Get-PSRepository -Name PSGallery).InstallationPolicy -eq "Trusted") {
            Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
        }

        Install-Script -Name Get-WindowsAutopilotInfo -Force -ErrorAction Stop
    }

    # Tao thu muc output
    $OutputFolder = "C:\HWID"

    if (-not (Test-Path $OutputFolder)) {
        New-Item -Path $OutputFolder -ItemType Directory | Out-Null
    }

    $OutputFile = Join-Path $OutputFolder "AutopilotHWID.csv"

    Write-Host "Dang thu thap Hardware Hash..." -ForegroundColor Green

    Get-WindowsAutopilotInfo.ps1 -OutputFile $OutputFile -ErrorAction Stop

    Write-Host ""
    Write-Host "Thanh cong!" -ForegroundColor Green
    Write-Host "File da luu tai: $OutputFile" -ForegroundColor Green
}
catch {
    Write-Host ""
    Write-Host "Da xay ra loi:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}