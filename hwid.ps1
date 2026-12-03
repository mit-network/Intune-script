@echo off
:: ==============================================================================
:: 1. Tự động kiểm tra và nâng quyền Administrator
:: ==============================================================================
fltmc >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Dang yeu cau quyen Administrator...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: ==============================================================================
:: 2. Sửa lỗi PowerShellGet, PackageManagement, PSGallery & Chạy script
:: ==============================================================================
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; " ^
    "Write-Host '[1/4] Dang sua va reset module PackageManagement / PowerShellGet...' -ForegroundColor Yellow; " ^
    "Remove-Module PowerShellGet, PackageManagement -Force -ErrorAction SilentlyContinue; " ^
    "$baseModule = 'C:\Program Files\WindowsPowerShell\Modules\PowerShellGet\1.0.0.1\PowerShellGet.psd1'; " ^
    "if (Test-Path $baseModule) { Import-Module $baseModule -Force -ErrorAction SilentlyContinue } else { Import-Module PowerShellGet -Force -ErrorAction SilentlyContinue }; " ^
    "Write-Host '[2/4] Kiem tra va dang ky lai PSGallery repository...' -ForegroundColor Yellow; " ^
    "try { " ^
    "    if (-not (Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue)) { " ^
    "        Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Confirm:$false -ErrorAction Stop | Out-Null " ^
    "    } " ^
    "    $psg = Get-PSRepository -Name PSGallery -ErrorAction SilentlyContinue; " ^
    "    if (-not $psg -or $psg.InstallationPolicy -ne 'Trusted') { " ^
    "        Register-PSRepository -Default -ErrorAction SilentlyContinue; " ^
    "        Set-PSRepository -Name PSGallery -InstallationPolicy Trusted -ErrorAction SilentlyContinue " ^
    "    } " ^
    "} catch { " ^
    "    Write-Warning \"Thong bao PackageProvider: $_\" " ^
    "} " ^
    "Write-Host '[3/4] Dang chay script HWID tu https://mit-network.github.io/hwid/hwid.ps1...' -ForegroundColor Cyan; " ^
    "try { " ^
    "    iex (irm 'https://mit-network.github.io/hwid/hwid.ps1') " ^
    "} catch { " ^
    "    Write-Host \"[X] Loi khi thuc thi script: $_\" -ForegroundColor Red " ^
    "} " ^
    "Write-Host '[4/4] Hoan tat quy trinh!' -ForegroundColor Green; "

echo.
echo ==============================================================================
echo Nhan phim bat ky de thoat...
pause >nul