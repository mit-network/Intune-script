@echo off
setlocal

:: 1. Kiem tra va tu dong xin quyen Administrator (de ghi vao o C:\)
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Dang yeu cau quyen Administrator...
    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: 2. Chay PowerShell bypass ExecutionPolicy lay HWID Autopilot va xuat file CSV vao C:\
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; " ^
    "$tmp = \"$env:TEMP\autopilot.ps1\"; " ^
    "Write-Host 'Dang tai Get-WindowsAutopilotInfo tu Microsoft...' -ForegroundColor Cyan; " ^
    "(New-Object Net.WebClient).DownloadFile('https://raw.githubusercontent.com/microsoft/Intune-Config-Frameworks/master/Autopilot/Get-WindowsAutopilotInfo.ps1', $tmp); " ^
    "$outFile = \"C:\AutopilotHWID_$($env:COMPUTERNAME).csv\"; " ^
    "Write-Host 'Dang trich xuat Hardware Hash...' -ForegroundColor Yellow; " ^
    "& $tmp -OutputFile $outFile; " ^
    "Remove-Item $tmp -Force -ErrorAction SilentlyContinue; " ^
    "if (Test-Path $outFile) { " ^
    "    Write-Host '==========================================================' -ForegroundColor Green; " ^
    "    Write-Host \"[OK] Da tao thanh cong file CSV tai: $outFile\" -ForegroundColor Green; " ^
    "    Write-Host '==========================================================' -ForegroundColor Green; " ^
    "    explorer.exe /select,$outFile; " ^
    "} else { " ^
    "    Write-Host '[!] Khong tao duoc file CSV. Vui long kiem tra ket noi mang!' -ForegroundColor Red; " ^
    "}"

echo.
echo Nhan phim bat ky de dong cua so...
pause >nul
