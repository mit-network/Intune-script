@echo off
:: ==============================================================================
:: 1. Tự động kiểm tra và nâng quyền Administrator (để ghi file vào C:\)
:: ==============================================================================
fltmc >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Dang yeu cau quyen Administrator de ghi file vao C:\...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: ==============================================================================
:: 2. Chạy khối lệnh PowerShell nhúng để lấy HWID và xuất file CSV
:: ==============================================================================
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "[Console]::OutputEncoding = [System.Text.Encoding]::UTF8; " ^
    "$ErrorActionPreference = 'SilentlyContinue'; " ^
    "function Get-HW { param($c) if (Get-Command Get-CimInstance -EA SilentlyContinue) { Get-CimInstance $c -EA Stop } else { Get-WmiObject $c -EA Stop } }; " ^
    "$cs = Get-HW Win32_ComputerSystemProduct; " ^
    "$sys = Get-HW Win32_ComputerSystem; " ^
    "$bb = Get-HW Win32_BaseBoard; " ^
    "$bios = Get-HW Win32_BIOS; " ^
    "$cpu = Get-HW Win32_Processor | Select-Object -First 1; " ^
    "$disk = Get-HW Win32_DiskDrive | Where-Object { $_.Index -eq 0 } | Select-Object -First 1; " ^
    "$nic = Get-HW Win32_NetworkAdapterConfiguration | Where-Object { $_.IPEnabled -eq $true -and $_.MACAddress -ne $null } | Select-Object -First 1; " ^
    "$uuid = if ($cs.UUID) { $cs.UUID } else { 'N/A' }; " ^
    "$mbSerial = if ($bb.SerialNumber) { $bb.SerialNumber } else { 'N/A' }; " ^
    "$cpuId = if ($cpu.ProcessorId) { $cpu.ProcessorId } else { 'N/A' }; " ^
    "$diskSerial = if ($disk.SerialNumber) { $disk.SerialNumber.Trim() } else { 'N/A' }; " ^
    "$raw = \"$uuid|$mbSerial|$cpuId|$diskSerial\"; " ^
    "$sha = [System.Security.Cryptography.SHA256]::Create(); " ^
    "$hash = -join ($sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($raw)) | ForEach-Object { '{0:X2}' -f $_ }); " ^
    "$obj = [PSCustomObject]@{ " ^
    "    ExportTimestamp      = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); " ^
    "    ComputerName         = $env:COMPUTERNAME; " ^
    "    PCModel              = \"$($sys.Manufacturer) - $($sys.Model)\"; " ^
    "    SystemUUID           = $uuid; " ^
    "    MotherboardVendor    = $bb.Manufacturer; " ^
    "    MotherboardSerial    = $mbSerial; " ^
    "    BIOSSerial           = $bios.SerialNumber; " ^
    "    ProcessorName        = $cpu.Name.Trim(); " ^
    "    ProcessorID          = $cpuId; " ^
    "    DiskModel            = $disk.Model.Trim(); " ^
    "    DiskSerial           = $diskSerial; " ^
    "    PrimaryMACAddress    = $nic.MACAddress; " ^
    "    CompositeHWID_SHA256 = $hash " ^
    "}; " ^
    "$outPath = \"C:\HardwareID_$($env:COMPUTERNAME).csv\"; " ^
    "$obj | Export-Csv -Path $outPath -NoTypeInformation -Encoding UTF8; " ^
    "Write-Host '==========================================================' -ForegroundColor Green; " ^
    "Write-Host ' [OK] Da xuat Hardware ID thanh cong ra file CSV!' -ForegroundColor Yellow; " ^
    "Write-Host \" Vi tri file: $outPath\" -ForegroundColor Cyan; " ^
    "Write-Host \" Unique HWID: $hash\" -ForegroundColor White; " ^
    "Write-Host '==========================================================' -ForegroundColor Green; " ^
    "$obj | Format-List; "

echo.
echo Nhan phim bat ky de thoat...
pause >nul