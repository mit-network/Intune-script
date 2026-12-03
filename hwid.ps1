@echo off
setlocal EnableExtensions
title Get Intune Autopilot Hardware ID

:: 1. Tu dong yeu cau quyen Administrator neu chua co
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Dang yeu cau quyen Administrator...
    set "ELEV_PATH=%~f0"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath $env:ELEV_PATH -Verb RunAs"
    exit /b
)

:: 2. Luu duong dan script va thu muc hien tai (tranh loi khoang trang / ky tu dac biet)
set "SCRIPT_PATH=%~f0"
set "SCRIPT_DIR=%~dp0"

echo ============================================================
echo   GET HARDWARE ID (HARDWARE HASH) CHO MICROSOFT INTUNE
echo ============================================================
echo.

:: 3. Chay truc tiep khoi PowerShell ben duoi voi ExecutionPolicy Bypass
powershell -NoProfile -ExecutionPolicy Bypass -Command "$c = Get-Content -LiteralPath $env:SCRIPT_PATH -Raw; $m = '#===' + 'PS_START==='; $i = $c.LastIndexOf($m); if ($i -ge 0) { & ([scriptblock]::Create($c.Substring($i + $m.Length))) }"

echo.
pause
exit /b

#===PS_START===
$ErrorActionPreference = 'Stop'

try {
    Write-Host "[1/3] Dang doc thong tin phan cung (WMI/CIM)..." -ForegroundColor Cyan

    # Lay Serial Number
    $bios = Get-CimInstance -ClassName Win32_BIOS -ErrorAction SilentlyContinue
    if (-not $bios) {
        $bios = Get-WmiObject -Class Win32_BIOS -ErrorAction SilentlyContinue
    }
    $serial = if ($bios -and $bios.SerialNumber) { $bios.SerialNumber.Trim() } else { "Unknown" }
    $serialClean = $serial -replace ',', ''

    # Lay Hardware Hash truc tiep tu MDM_DevDetail_Ext01 (khong can PowerShellGet/NuGet/Internet)
    $devDetail = Get-CimInstance -Namespace 'root/cimv2/mdm/dmmap' -ClassName 'MDM_DevDetail_Ext01' -Filter "InstanceID='Ext' AND ParentID='./DevDetail'" -ErrorAction SilentlyContinue
    if (-not $devDetail) {
        $devDetail = Get-WmiObject -Namespace 'root/cimv2/mdm/dmmap' -Class 'MDM_DevDetail_Ext01' -Filter "InstanceID='Ext' AND ParentID='./DevDetail'" -ErrorAction SilentlyContinue
    }

    $hash = if ($devDetail) { $devDetail.DeviceHardwareData } else { $null }

    if ([string]::IsNullOrWhiteSpace($hash)) {
        Write-Host ""
        Write-Host "[LOI] Khong the lay Hardware Hash tren may tinh nay!" -ForegroundColor Red
        Write-Host "Nguyen nhan thuong gap:" -ForegroundColor Yellow
        Write-Host " - May ao (VM) chua bat TPM hoac khong ho tro Autopilot."
        Write-Host " - Phien ban Windows khong ho tro (can Windows 10/11 Pro, Enterprise, Education)."
        exit 1
    }

    Write-Host "[2/3] Da lay thanh cong du lieu phan cung!" -ForegroundColor Green
    Write-Host " - Computer Name : $env:COMPUTERNAME"
    Write-Host " - Serial Number : $serialClean"
    Write-Host " - Hash Length   : $($hash.Length) ky tu"

    # Xac dinh thu muc luu file (uu tien cung thu muc voi file .bat, fallback sang C:\HWID)
    $targetDir = $env:SCRIPT_DIR.TrimEnd('\')
    $testFile = Join-Path $targetDir ".write_test_$([guid]::NewGuid().ToString('N')).tmp"
    try {
        [System.IO.File]::WriteAllText($testFile, "ok")
        Remove-Item -LiteralPath $testFile -Force -ErrorAction SilentlyContinue
    } catch {
        $targetDir = "C:\HWID"
        if (-not (Test-Path -LiteralPath $targetDir)) {
            New-Item -Path $targetDir -ItemType Directory -Force | Out-Null
        }
    }

    # Tao ten file an toan
    $safeHost = ($env:COMPUTERNAME -replace '[^a-zA-Z0-9\-_]', '_')
    $safeSerial = ($serialClean -replace '[^a-zA-Z0-9\-_]', '_')
    $fileName = "HWID_${safeHost}_${safeSerial}.csv"
    $outputPath = Join-Path $targetDir $fileName

    # Xuat file CSV chuan Microsoft Intune Autopilot (ASCII, khong BOM)
    Write-Host "[3/3] Dang xuat file CSV chuan Intune..." -ForegroundColor Cyan
    $csvLines = @(
        "Device Serial Number,Windows Product ID,Hardware Hash"
        "$serialClean,,$hash"
    )
    $csvLines | Out-File -LiteralPath $outputPath -Encoding ASCII -Force

    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host " THANH CONG! File da duoc luu tai:" -ForegroundColor Green
    Write-Host " $outputPath" -ForegroundColor White
    Write-Host "============================================================" -ForegroundColor Green
    Write-Host "Ban co the upload truc tiep file nay len Intune -> Devices -> Enrollment -> Windows Autopilot." -ForegroundColor Gray
}
catch {
    Write-Host ""
    Write-Host "[LOI] Da xay ra su co trong qua trinh chay:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
