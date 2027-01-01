param([switch]$NoPause)
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Host.UI.RawUI.WindowTitle = "ALASMAR TECH — Instant Workstation Health Report"

$cs   = Get-CimInstance Win32_ComputerSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$os   = Get-CimInstance Win32_OperatingSystem
$gpus = Get-CimInstance Win32_VideoController
$vols = Get-Volume | Where-Object { $_.DriveLetter } | Sort-Object DriveLetter
$ramTotal = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
$ramFree  = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
$ramUsed  = [math]::Round($ramTotal - $ramFree, 1)

Write-Host ""
Write-Host "======================================================================" -ForegroundColor DarkYellow
Write-Host "       ALASMAR TECH  //  WORKSTATION HEALTH DIAGNOSTIC                " -ForegroundColor Yellow
Write-Host "       Mohammed Alasmar  |  @alasmar.tech.eg  |  $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor DarkYellow
Write-Host ("  Device  : {0} {1}" -f $cs.Manufacturer, $cs.Model) -ForegroundColor White
Write-Host ("  OS      : {0} (Build {1})" -f $os.Caption, $os.BuildNumber) -ForegroundColor Gray
Write-Host ("  CPU     : {0} ({1}C / {2}T)" -f $cpu.Name.Trim(), $cpu.NumberOfCores, $cpu.NumberOfLogicalProcessors) -ForegroundColor White
Write-Host ("  RAM     : {0} GB Used / {1} GB Total ({2} GB Free)" -f $ramUsed, $ramTotal, $ramFree) -ForegroundColor Cyan
foreach ($g in $gpus) {
    Write-Host ("  GPU     : {0} (Driver {1})" -f $g.Name, $g.DriverVersion) -ForegroundColor White
}
try {
    $b = Get-CimInstance Win32_Battery -ErrorAction Stop | Select-Object -First 1
    $pwrState = if ($b.BatteryStatus -eq 2) { 'AC / Charging' } elseif ($b.BatteryStatus -eq 1) { 'On Battery' } else { 'AC Power' }
    $healthStr = ""
    try {
        $st = Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction Stop | Select-Object -First 1
        $fl = Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction Stop | Select-Object -First 1
        if ($st.DesignedCapacity -gt 0) {
            $hp = [math]::Round(($fl.FullChargedCapacity / $st.DesignedCapacity) * 100, 1)
            $healthStr = " | Health: ${hp}% ($($fl.FullChargedCapacity)/$($st.DesignedCapacity) mWh)"
        }
    } catch { }
    if ($b) {
        Write-Host ("  Battery : {0}% ({1}){2}" -f $b.EstimatedChargeRemaining, $pwrState, $healthStr) -ForegroundColor Green
    } else {
        Write-Host "  Battery : AC / Not detected" -ForegroundColor Gray
    }
} catch { Write-Host "  Battery : AC / Not detected" -ForegroundColor Gray }

Write-Host "----------------------------------------------------------------------" -ForegroundColor DarkGray
Write-Host "  Drives  :" -ForegroundColor Yellow
foreach ($v in $vols) {
    $sz = [math]::Round($v.Size / 1GB, 1)
    $fr = [math]::Round($v.SizeRemaining / 1GB, 1)
    Write-Host ("    {0}:\ [{1,-14}] ({2,-5})  Free: {3,6} GB / {4,6} GB" -f $v.DriveLetter, $v.FileSystemLabel, $v.FileSystem, $fr, $sz) -ForegroundColor White
}

$wifi = Get-NetAdapter | Where-Object { $_.Status -eq 'Up' -and $_.HardwareInterface } | Select-Object -First 1
if ($wifi) {
    $dns = (Get-DnsClientServerAddress -InterfaceIndex $wifi.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses -join ', '
    Write-Host ("  Network : {0} ({1}) | DNS: {2}" -f $wifi.InterfaceDescription, $wifi.LinkSpeed, $dns) -ForegroundColor Cyan
}
Write-Host "======================================================================" -ForegroundColor DarkYellow
if (-not $NoPause) { Write-Host ""; Pause }
