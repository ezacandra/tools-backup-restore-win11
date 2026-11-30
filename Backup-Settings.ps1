param(
    [ValidateSet('Backup', 'Restore', 'Rename', 'RemoveShortcut', 'AddShortcut', 'UseClassicMenu', 'UseModernMenu', 'SetHighPerformance')]$Mode,
    [string]$Dest,
    [string]$PrinterName,
    [string]$Items,
    [string]$ComputerName,
    [string]$Profile,
    [switch]$Revert
)

$ErrorActionPreference = 'Stop'

if (-not $Dest) { $Dest = Join-Path $PSScriptRoot 'Backup-Settings' }

$profiles = @()
if (Test-Path $Dest) {
    $profiles = @(Get-ChildItem $Dest -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $pc = $_.Name
        Get-ChildItem $_.FullName -Directory -ErrorAction SilentlyContinue | ForEach-Object {
            if (Test-Path (Join-Path $_.FullName 'Printer')) { "$pc\$($_.Name)" }
        }
    })
}
if ($Mode -eq 'Restore') {
    if (-not $Profile -and $profiles.Count -eq 1) { $Profile = $profiles[0] }
    if (-not $Profile) {
        if ($profiles.Count -eq 0) { throw 'Tidak ada backup. Jalankan Backup dulu.' }
        Write-Host 'Backup tersedia:'
        for ($i = 0; $i -lt $profiles.Count; $i++) { Write-Host "  [$($i + 1)] $($profiles[$i])" }
        $answer = (Read-Host 'Pilih nomor').Trim()
        $index = 0
        if (-not [int]::TryParse($answer, [ref]$index) -or $index -lt 1 -or $index -gt $profiles.Count) { throw 'Pilihan tidak valid.' }
        $Profile = $profiles[$index - 1]
    }
    $root = Join-Path $Dest $Profile
} else {
    $root = Join-Path $Dest "$env:COMPUTERNAME\$env:USERNAME"
}

$brm = "$env:windir\System32\spool\tools\PrintBRM.exe"
$tempBrm = Join-Path $env:TEMP 'printers.printerExport'
$tempFw = Join-Path $env:TEMP 'firewall.fwpolicy'
$brmFile = Join-Path $root 'Printer\printers.printerExport'
$work = Join-Path $root 'Printer'
$smbWork = Join-Path $root 'SMB'
$quickWork = Join-Path $root 'QuickAccess'
$credWork = Join-Path $root 'Credentials'
$mappedWork = Join-Path $root 'MappedDrives'
$chromeWork = Join-Path $root 'Chrome'
$taskbarWork = Join-Path $root 'TaskbarStart'
$desktopWork = Join-Path $root 'Desktop'
$explorerWork = Join-Path $root 'Explorer'
$fontsWork = Join-Path $root 'Fonts'
$envWork = Join-Path $root 'Environment'
$hostsWork = Join-Path $root 'Hosts'
$powerWork = Join-Path $root 'PowerPlan'
$tasksWork = Join-Path $root 'ScheduledTasks'
$firewallWork = Join-Path $root 'Firewall'
$edgeWork = Join-Path $root 'Edge'
$smb1Work = Join-Path $root 'SMB1'
$wifiWork = Join-Path $root 'WiFi'
$regionWork = Join-Path $root 'Region'
$identityWork = Join-Path $root 'Identity'
$recent = Join-Path $env:APPDATA 'Microsoft\Windows\Recent'
$localAppData = $env:LOCALAPPDATA
$chromeData = Join-Path $localAppData 'Google\Chrome\User Data'
$edgeData = Join-Path $localAppData 'Microsoft\Edge\User Data'
$pinnedTaskbar = Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar'
$vendors = @('HP','Hewlett-Packard','Hewlett Packard','Canon','Brother','Lexmark','Xerox','Ricoh','Kyocera','Samsung','Panasonic','Konica','Sharp','OKI','Oki','Toshiba','Dell','Fuji','Fujifilm','IBM','Epson')

$smbKeys = @(
    'HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters',
    'HKLM\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation',
    'HKLM\SOFTWARE\WOW6432Node\Policies\Microsoft\Windows\LanmanWorkstation',
    'HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Printers\RPC',
    'HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters'
)

function Select-Mode {
    if ($Mode) { return }
    Write-Host '1. Backup'
    Write-Host '2. Restore'
    $a = (Read-Host 'Pilih mode').Trim()
    if ($a -eq '1') { $script:Mode = 'Backup' }
    elseif ($a -eq '2') { $script:Mode = 'Restore' }
    else { throw 'Mode tidak valid.' }
}

function Select-Items {
    if ($selItems) { return }
    Write-Host 'Pilih yang diproses (pisah koma, misal 1,3,9):'
    Write-Host '  [1] Preset printer (semua merk)'
    Write-Host '  [2] Konfigurasi printer (PrintBRM)'
    Write-Host '  [3] Share SMB'
    Write-Host '  [4] Quick Access'
    Write-Host '  [5] Setting SMB compatibility (menurunkan keamanan)'
    Write-Host '  [6] Kredensial jaringan'
    Write-Host '  [7] Map drive jaringan'
    Write-Host '  [8] Chrome, bookmark & setting'
    Write-Host '  [9] Taskbar + Start pin'
    Write-Host '  [10] Desktop icon, posisi, wallpaper, theme'
    Write-Host '  [11] Tampilan File Explorer'
    Write-Host '  [12] Font'
    Write-Host '  [13] Environment variable user'
    Write-Host '  [14] File hosts'
    Write-Host '  [15] Power plan'
    Write-Host '  [16] Scheduled task'
    Write-Host '  [17] Rule firewall'
    Write-Host '  [18] Edge, bookmark & setting'
    Write-Host '  [19] SMB1 untuk sharing lokal kantor (TIDAK AMAN di jaringan publik)'
    Write-Host '  [20] Profil Wi-Fi (password plaintext)'
    Write-Host '  [21] Timezone + region'
    Write-Host '  [22] Identitas komputer dan user'
    Write-Host '  [A] Semua'
    $answer = (Read-Host 'Pilihan').Trim().ToUpper()
    $all = @('Preset', 'Printer', 'Shares', 'QuickAccess', 'Smb', 'Credentials', 'MappedDrives', 'Chrome', 'TaskbarStart', 'Desktop', 'Explorer', 'Fonts', 'Environment', 'Hosts', 'PowerPlan', 'ScheduledTasks', 'Firewall', 'Edge', 'Smb1', 'Wifi', 'Region', 'Identity')
    if ($answer -eq 'A') { $script:selItems = $all; return }

    $map = @{}
    for ($i = 0; $i -lt $all.Count; $i++) { $map[[string]($i + 1)] = $all[$i] }
    $result = @()
    foreach ($part in ($answer -split ',')) {
        $key = $part.Trim()
        if (-not $map.ContainsKey($key)) { throw "Pilihan tidak valid: $key" }
        $result += $map[$key]
    }
    if ($result.Count -eq 0) { throw 'Tidak ada pilihan.' }
    $script:selItems = @($result | Select-Object -Unique)
}

function Get-EpsonPrinters {
    $fromReg = @(Get-ChildItem 'HKCU:\Software\Epson\PRINTER' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty PSChildName)
    $fromDisk = @(Get-ChildItem 'C:\ProgramData\Epson' -Directory -ErrorAction SilentlyContinue |
        Where-Object { @(Get-ChildItem $_.FullName -Filter '*.UCB' -ErrorAction SilentlyContinue).Count -gt 0 } |
        Select-Object -ExpandProperty Name)
    @($fromReg + $fromDisk | Sort-Object -Unique)
}

function Select-EpsonPrinter {
    $candidates = Get-EpsonPrinters
    if ($candidates.Count -eq 0) { throw 'Tidak ada printer Epson yang terdeteksi.' }
    if ($PrinterName) { return @($PrinterName) }
    if ($candidates.Count -eq 1) { return $candidates }

    Write-Host 'Printer Epson terdeteksi:'
    for ($i = 0; $i -lt $candidates.Count; $i++) { Write-Host "  [$($i + 1)] $($candidates[$i])" }
    Write-Host '  [A] Semua'
    $answer = (Read-Host 'Pilih nomor atau A').Trim().ToUpper()
    if ($answer -eq 'A') { return $candidates }
    $index = 0
    if (-not [int]::TryParse($answer, [ref]$index) -or $index -lt 1 -or $index -gt $candidates.Count) {
        throw 'Pilihan tidak valid.'
    }
    return @($candidates[$index - 1])
}

function Apply-SmbCompat {
    reg add 'HKLM\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters' /f /v RequireSecuritySignature /t REG_DWORD /d 0 | Out-Null
    reg add 'HKLM\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation' /f /v AllowInsecureGuestAuth /t REG_DWORD /d 1 | Out-Null
    reg add 'HKLM\SOFTWARE\WOW6432Node\Policies\Microsoft\Windows\LanmanWorkstation' /f /v AllowInsecureGuestAuth /t REG_DWORD /d 1 | Out-Null
    reg add 'HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Printers\RPC' /f /v RpcUseNamedPipeProtocol /t REG_DWORD /d 1 | Out-Null
    reg add 'HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Printers\RPC' /f /v RpcProtocols /t REG_DWORD /d 7 | Out-Null
    reg add 'HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Printers\RPC' /f /v ForceKerberosForRpc /t REG_DWORD /d 1 | Out-Null
    Set-SmbClientConfiguration -EnableInsecureGuestLogons $true -Force
    Set-SmbClientConfiguration -RequireSecuritySignature $false -Force
    Set-SmbServerConfiguration -RequireSecuritySignature $false -Force
}

function Copy-DataDir($source, $target) {
    if (-not (Test-Path $source)) { return }
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    try { Copy-Item "$source\*" $target -Recurse -Force -ErrorAction SilentlyContinue } catch { }
}
function Copy-BrowserSettings($userData, $store, [bool]$restore) {
    $default = Join-Path $userData 'Default'
    $names = @('Bookmarks', 'Preferences', 'Bookmarks.bak')
    if ($restore) {
        if (-not (Test-Path $store)) { return }
        New-Item -ItemType Directory -Force -Path $default | Out-Null
        foreach ($name in $names) {
            $src = Join-Path $store $name
            if (Test-Path $src) { Copy-Item $src $default -Force -ErrorAction SilentlyContinue }
        }
    } else {
        if (-not (Test-Path $default)) { return }
        New-Item -ItemType Directory -Force -Path $store | Out-Null
        foreach ($name in $names) {
            $src = Join-Path $default $name
            if (Test-Path $src) { Copy-Item $src $store -Force -ErrorAction SilentlyContinue }
        }
    }
}
function Import-RegFile($path) {
    if (-not (Test-Path $path)) { return }
    try { & reg import $path 2>$null | Out-Null } catch { }
}
function Restart-ServiceQuiet($name) {
    try { Restart-Service $name -Force -ErrorAction Stop } catch { Write-Host "Service $name tidak bisa di-restart." }
}

if ($Mode -eq 'UseClassicMenu' -or $Mode -eq 'UseModernMenu') {
    $key = 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32'
    if ($Mode -eq 'UseClassicMenu') {
        New-Item -Path $key -Force | Out-Null
        Set-Item -Path $key -Value '' -Force
        $msg = 'Menu klik kanan klasik Windows 10 diaktifkan.'
    } else {
        Remove-Item $key -Recurse -Force -ErrorAction SilentlyContinue
        $msg = 'Menu klik kanan modern Windows 11 dikembalikan.'
    }
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Process explorer.exe
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
    try { [System.Windows.Forms.MessageBox]::Show($msg, 'Tools backup - restore setting windows 11', 'OK', 'Information') | Out-Null } catch { }
    Write-Host $msg
    [Environment]::Exit(0)
}
if ($Mode -eq 'RemoveShortcut' -or $Mode -eq 'AddShortcut') {
    $modern = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\ContextMenu\Preferences\verbs\link'
    $paths = @('Software\Classes\*\shell\link', 'Software\Classes\Folder\shell\link')
    if ($Mode -eq 'RemoveShortcut') {
        New-Item -Path $modern -Force | Out-Null
        New-ItemProperty -Path $modern -Name Enabled -Value 0 -PropertyType DWord -Force | Out-Null
        foreach ($sub in $paths) {
            $k = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($sub)
            $k.SetValue('AppliesTo', 'System.ItemName:"__never_match__"', [Microsoft.Win32.RegistryValueKind]::String)
            $k.SetValue('MuiVerb', ' ', [Microsoft.Win32.RegistryValueKind]::String)
            $k.Close()
        }
        $msg = 'Create shortcut disembunyikan di menu modern dan klasik, sebagai upaya terbaik.'
    } else {
        New-Item -Path $modern -Force | Out-Null
        New-ItemProperty -Path $modern -Name Enabled -Value 1 -PropertyType DWord -Force | Out-Null
        foreach ($sub in $paths) {
            [Microsoft.Win32.Registry]::CurrentUser.DeleteSubKeyTree($sub, $false)
        }
        $msg = 'Create shortcut dikembalikan.'
    }
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Process explorer.exe
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
    try { [System.Windows.Forms.MessageBox]::Show($msg, 'Tools backup - restore setting windows 11', 'OK', 'Information') | Out-Null } catch { }
    Write-Host $msg
    [Environment]::Exit(0)
}
if ($Mode -eq 'Rename') {
    $idFile = Join-Path $identityWork 'identity.txt'
    if ($Revert) {
        if (-not (Test-Path $idFile)) { throw "File identitas tidak ditemukan: $idFile" }
        $ComputerName = ((Get-Content $idFile | Where-Object { $_ -like 'ComputerName=*' } | Select-Object -First 1) -replace '^ComputerName=', '')
    }
    if (-not $ComputerName) { throw 'Berikan ComputerName atau gunakan Revert.' }
    if ($ComputerName -notmatch '^[A-Za-z0-9][A-Za-z0-9-]{0,14}$') { throw 'Nama komputer harus 1-15 karakter, huruf, angka, atau tanda hubung.' }
    Rename-Computer -NewName $ComputerName -Force -ErrorAction Stop
    $msg = "Nama komputer diubah ke $ComputerName.`nRestart diperlukan."
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
    try { [System.Windows.Forms.MessageBox]::Show($msg, 'Tools backup - restore setting windows 11', 'OK', 'Information') | Out-Null } catch { }
    Write-Host ($msg -replace "`n", ' | ')
    return
}
if ($Mode -eq 'SetHighPerformance') {
    $guid = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
    try {
        & powercfg -s $guid 2>$null | Out-Null
        $msg = 'Power plan High Performance diaktifkan.'
    } catch {
        $msg = "Gagal mengaktifkan power plan: $($_.Exception.Message)"
    }
    Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
    try { [System.Windows.Forms.MessageBox]::Show($msg, 'Tools backup - restore setting windows 11', 'OK', 'Information') | Out-Null } catch { }
    Write-Host $msg
    [Environment]::Exit(0)
}
Select-Mode
if ($Items) { $selItems = @($Items -split ',' | ForEach-Object { $_.Trim() }) }
Select-Items

if ($Mode -eq 'Backup') {
    if ($selItems -contains 'Preset') {
        foreach ($printer in (Select-EpsonPrinter)) {
            $out = Join-Path $work $printer
            New-Item -ItemType Directory -Force -Path (Join-Path $out 'Files') | Out-Null
            reg export "HKCU\Software\Epson\PRINTER\$printer" (Join-Path $out 'epson-presets.reg') /y | Out-Null
            Copy-DataDir (Join-Path 'C:\ProgramData\Epson' $printer) (Join-Path $out 'Files')
            Write-Host "Preset tersimpan: $printer"
        }

        $vendorRoot = Join-Path $work 'Vendors'
        $winRoot = Join-Path $work 'Windows'
        New-Item -ItemType Directory -Force -Path (Join-Path $vendorRoot 'HKCU'), (Join-Path $vendorRoot 'ProgramData'), (Join-Path $vendorRoot 'AppData'), (Join-Path $winRoot 'Printers') | Out-Null
        foreach ($vendor in $vendors) {
            $key = "HKCU\Software\$vendor"
            if (Test-Path "Registry::$key") { reg export $key (Join-Path $vendorRoot "HKCU\$vendor.reg") /y 2>$null | Out-Null }
            Copy-DataDir (Join-Path 'C:\ProgramData' $vendor) (Join-Path $vendorRoot "ProgramData\$vendor")
            Copy-DataDir (Join-Path $env:APPDATA $vendor) (Join-Path $vendorRoot "AppData\$vendor")
        }
        foreach ($key in @('HKCU\Software\Microsoft\Windows NT\CurrentVersion\PrinterPorts','HKCU\Software\Microsoft\Windows NT\CurrentVersion\Devices')) {
            reg export $key (Join-Path $winRoot (($key -replace '[\\ ]','_') + '.reg')) /y 2>$null | Out-Null
        }
        foreach ($printer in @(Get-Printer -ErrorAction SilentlyContinue)) {
            $key = "HKLM\SYSTEM\CurrentControlSet\Control\Print\Printers\$($printer.Name)"
            if (Test-Path "Registry::$key") { reg export $key (Join-Path $winRoot ('Printers\' + ($printer.Name -replace '[\\/:*?<>]','_') + '.reg')) /y 2>$null | Out-Null }
        }
        Write-Host 'Preset printer semua merk tersimpan.'
    }

    if ($selItems -contains 'Printer') {
        $printers = @(Get-Printer -ErrorAction SilentlyContinue)
        $tempShare = $null
        if (@($printers | Where-Object { $_.Shared }).Count -eq 0 -and $printers.Count -gt 0) {
            $candidate = @($printers | Where-Object { $_.Name -match 'EPSON|L14150' } | Select-Object -First 1)
            if ($candidate.Count -eq 0) { $candidate = @($printers | Select-Object -First 1) }
            $tempShare = $candidate[0].Name
            Set-Printer -Name $tempShare -Shared $true -ShareName 'TEMPBRM'
        }
        try {
            $log = & $brm -B -S $env:COMPUTERNAME -F $tempBrm -O FORCE 2>&1 | Out-String
            if (-not (Test-Path $tempBrm)) { throw "PrintBRM gagal: $log" }
            Copy-Item $tempBrm $brmFile -Force
            Remove-Item $tempBrm -Force -ErrorAction SilentlyContinue
            Write-Host 'Konfigurasi printer tersimpan.'
        } finally {
            if ($tempShare) { Set-Printer -Name $tempShare -Shared $false }
        }
    }

    if ($selItems -contains 'Shares') {
        reg export 'HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Shares' (Join-Path $work 'shares.reg') /y | Out-Null
        Write-Host 'Share SMB tersimpan.'
    }

    if ($selItems -contains 'QuickAccess') {
        New-Item -ItemType Directory -Force -Path $quickWork | Out-Null
        foreach ($sub in @('AutomaticDestinations', 'CustomDestinations')) {
            Copy-DataDir (Join-Path $recent $sub) (Join-Path $quickWork $sub)
        }
        Write-Host 'Quick Access tersimpan.'
    }

    if ($selItems -contains 'Smb') {
        New-Item -ItemType Directory -Force -Path $smbWork | Out-Null
        foreach ($key in $smbKeys) {
            if (-not (Test-Path "Registry::$key")) { continue }
            try { reg export $key (Join-Path $smbWork (($key -replace '[\\ ]', '_') + '.reg')) /y 2>$null | Out-Null } catch { }
        }
        Write-Host 'PERINGATAN: opsi SMB menurunkan keamanan (guest login, signing mati).'
    }

    if ($selItems -contains 'Credentials') {
        New-Item -ItemType Directory -Force -Path $credWork | Out-Null
        cmdkey /list 2>$null | Out-File (Join-Path $credWork 'cmdkey-list.txt') -Encoding UTF8
        foreach ($sub in @('Credentials', 'Vault')) { Copy-DataDir (Join-Path $localAppData "Microsoft\$sub") (Join-Path $credWork $sub) }
        $notes = @(
            'Jalankan credwiz.exe di PC tujuan.',
            'Pilih Restore your stored user names and passwords, pilih file .crd, tekan Ctrl+Alt+Del, masukkan password.',
            'File .crd dibuat manual: credwiz.exe -> Back up credentials -> simpan di folder Credentials ini.',
            'Salinan folder Credentials/Vault hanya berguna untuk user + password Windows yang sama persis.'
        )
        [IO.File]::WriteAllLines((Join-Path $credWork 'CATATAN.txt'), $notes)
        Write-Host 'Kredensial tersimpan. Buat juga file .crd lewat credwiz.exe (manual).'
    }

    if ($selItems -contains 'MappedDrives') {
        New-Item -ItemType Directory -Force -Path $mappedWork | Out-Null
        $mruKey = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Map Network Drive MRU'
        if (Test-Path "Registry::$mruKey") { reg export $mruKey (Join-Path $mappedWork 'mapnetworkdrive.reg') /y 2>$null | Out-Null }
        $lines = @('@echo off')
        foreach ($m in @(Get-SmbMapping -ErrorAction SilentlyContinue)) {
            if ($m.LocalPath -and $m.RemotePath) { $lines += "net use $($m.LocalPath) `"$($m.RemotePath)`" /persistent:yes" }
        }
        [IO.File]::WriteAllLines((Join-Path $mappedWork 'restore-mapped-drives.cmd'), $lines)
        Write-Host 'Map drive tersimpan.'
    }

    if ($selItems -contains 'Chrome' -and (Test-Path $chromeData)) {
        Copy-BrowserSettings $chromeData $chromeWork $false
        Write-Host 'Bookmark & setting Chrome tersimpan, tanpa cache dan data login.'
        
    }

    if ($selItems -contains 'TaskbarStart') {
        New-Item -ItemType Directory -Force -Path $taskbarWork | Out-Null
        try { Export-StartLayout -Path (Join-Path $taskbarWork 'StartLayout.txt') -ErrorAction Stop } catch { Write-Host "Export-StartLayout dilewati: $($_.Exception.Message)" }
        reg export 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband' (Join-Path $taskbarWork 'taskband.reg') /y 2>$null | Out-Null
        Copy-DataDir $pinnedTaskbar (Join-Path $taskbarWork 'TaskBar')
        Write-Host 'Taskbar + Start tersimpan.'
    }

    if ($selItems -contains 'Desktop') {
        New-Item -ItemType Directory -Force -Path $desktopWork | Out-Null
        foreach ($key in @('HKCU\Control Panel\Desktop', 'HKCU\Software\Microsoft\Windows\CurrentVersion\Themes', 'HKCU\Software\Microsoft\Windows\Shell\Bags\1\Desktop')) {
            reg export $key (Join-Path $desktopWork (($key -replace '[\\ ]', '_') + '.reg')) /y 2>$null | Out-Null
        }
        Copy-DataDir (Join-Path $env:APPDATA 'Microsoft\Windows\Themes') (Join-Path $desktopWork 'Themes')
        Write-Host 'Desktop + theme tersimpan.'
    }

    if ($selItems -contains 'Explorer') {
        New-Item -ItemType Directory -Force -Path $explorerWork | Out-Null
        foreach ($key in @('HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced', 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\CabinetState')) {
            reg export $key (Join-Path $explorerWork (($key -replace '[\\ ]', '_') + '.reg')) /y 2>$null | Out-Null
        }
        Write-Host 'Tampilan Explorer tersimpan.'
    }

    if ($selItems -contains 'Fonts') {
        New-Item -ItemType Directory -Force -Path $fontsWork | Out-Null
        Copy-DataDir (Join-Path $env:windir 'Fonts') (Join-Path $fontsWork 'Fonts')
        reg export 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' (Join-Path $fontsWork 'fonts.reg') /y | Out-Null
        Write-Host 'Font tersimpan.'
    }

    if ($selItems -contains 'Environment') {
        New-Item -ItemType Directory -Force -Path $envWork | Out-Null
        reg export 'HKCU\Environment' (Join-Path $envWork 'environment.reg') /y | Out-Null
        Write-Host 'Environment variable tersimpan.'
    }

    if ($selItems -contains 'Hosts') {
        New-Item -ItemType Directory -Force -Path $hostsWork | Out-Null
        Copy-Item (Join-Path $env:windir 'System32\drivers\etc\hosts') (Join-Path $hostsWork 'hosts') -Force
        Write-Host 'File hosts tersimpan.'
    }

    if ($selItems -contains 'PowerPlan') {
        New-Item -ItemType Directory -Force -Path $powerWork | Out-Null
        $active = $null
        try { $active = (& powercfg /getactivescheme 2>$null | Select-String '([0-9a-f-]{36})').Matches[0].Value } catch { }
        if ($active) {
            try { & powercfg /export (Join-Path $powerWork 'powerplan.pow') $active 2>$null | Out-Null } catch { Write-Host 'Power plan dilewati (butuh hak admin).' }
            if (-not (Test-Path (Join-Path $powerWork 'powerplan.pow'))) { Write-Host 'Power plan dilewati (export butuh hak admin).' }
        }
        & powercfg /list 2>$null | Out-File (Join-Path $powerWork 'powercfg-list.txt') -Encoding UTF8
        if (Test-Path (Join-Path $powerWork 'powerplan.pow')) { Write-Host 'Power plan tersimpan.' } else { Write-Host 'Power plan dilewati (skema tidak tersedia).' }
    }

    if ($selItems -contains 'ScheduledTasks') {
        New-Item -ItemType Directory -Force -Path $tasksWork | Out-Null
        Copy-DataDir (Join-Path $env:windir 'System32\Tasks') (Join-Path $tasksWork 'Tasks')
        Write-Host 'Scheduled task tersimpan.'
    }

    if ($selItems -contains 'Firewall') {
        New-Item -ItemType Directory -Force -Path $firewallWork | Out-Null
        & netsh advfirewall export $tempFw | Out-Null
        if (Test-Path $tempFw) {
            Copy-Item $tempFw (Join-Path $firewallWork 'firewall.fwpolicy') -Force
            Remove-Item $tempFw -Force -ErrorAction SilentlyContinue
        }
        if (Test-Path (Join-Path $firewallWork 'firewall.fwpolicy')) { Write-Host 'Rule firewall tersimpan.' } else { Write-Host 'Rule firewall dilewati (butuh hak admin).' }
    }

    if ($selItems -contains 'Edge' -and (Test-Path $edgeData)) {
        Copy-BrowserSettings $edgeData $edgeWork $false
        Write-Host 'Bookmark & setting Edge tersimpan, tanpa cache dan data login.'
        
    }
    if ($selItems -contains 'Smb1') {
        New-Item -ItemType Directory -Force -Path $smb1Work | Out-Null
        $lines = @()
        foreach ($feature in @('SMB1Protocol','SMB1ProtocolClient','SMB1ProtocolServer','FS-SMB1')) {
            try {
                $state = (Get-WindowsOptionalFeature -Online -FeatureName $feature -ErrorAction SilentlyContinue).State
                if ($state) { $lines += "$feature=$state" }
            } catch { }
        }
        [IO.File]::WriteAllLines((Join-Path $smb1Work 'smb1-state.txt'), $lines)
        Write-Host 'Status SMB1 tersimpan. PERINGATAN: SMB1 tidak aman untuk jaringan publik.'
    }

    if ($selItems -contains 'Wifi') {
        New-Item -ItemType Directory -Force -Path $wifiWork | Out-Null
        & netsh wlan export profile key=clear folder=$wifiWork 2>$null | Out-Null
        & netsh wlan show profiles 2>$null | Out-File (Join-Path $wifiWork 'wifi-profiles.txt') -Encoding UTF8
        Write-Host 'PERINGATAN: profil Wi-Fi mengandung password dalam teks terbaca.'
    }

    if ($selItems -contains 'Region') {
        New-Item -ItemType Directory -Force -Path $regionWork | Out-Null
        reg export 'HKCU\Control Panel\International' (Join-Path $regionWork 'region.reg') /y 2>$null | Out-Null
        $info = @('TimeZone=' + (Get-TimeZone).Id, 'Culture=' + (Get-Culture).Name, 'UICulture=' + (Get-UICulture).Name, 'SystemLocale=' + (Get-WinSystemLocale).Name)
        [IO.File]::WriteAllLines((Join-Path $regionWork 'region-info.txt'), $info)
        Write-Host 'Timezone + region tersimpan.'
    }
    if ($selItems -contains 'Identity') {
        New-Item -ItemType Directory -Force -Path $identityWork | Out-Null
        $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
        $profileKey = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\$sid"
        $oldPath = (Get-ItemProperty -Path $profileKey -ErrorAction SilentlyContinue).ProfileImagePath
        $idLines = @(
            'ComputerName=' + $env:COMPUTERNAME,
            'UserName=' + $env:USERNAME,
            'UserSid=' + $sid,
            'ProfilePath=' + $oldPath,
            'Domain=' + $env:USERDOMAIN,
            'Captured=' + (Get-Date).ToString('s')
        )
        [IO.File]::WriteAllLines((Join-Path $identityWork 'identity.txt'), $idLines)
        reg export 'HKLM\SYSTEM\CurrentControlSet\Control\ComputerName\ComputerName' (Join-Path $identityWork 'computername.reg') /y 2>$null | Out-Null
        Write-Host 'Identitas tersimpan.'
    }
    Write-Host "Backup selesai: $root"
} else {
    if ($selItems -contains 'Preset') {
        foreach ($dir in (Get-ChildItem $work -Directory -ErrorAction SilentlyContinue)) {
            if ($dir.Name -in @('Vendors','Windows')) { continue }
            $regFile = Join-Path $dir.FullName 'epson-presets.reg'
            if (Test-Path $regFile) { Import-RegFile $regFile }
            Copy-DataDir (Join-Path $dir.FullName 'Files') (Join-Path 'C:\ProgramData\Epson' $dir.Name)
            Write-Host "Preset dipulihkan: $($dir.Name)"
        }
        $vendorRoot = Join-Path $work 'Vendors'
        $winRoot = Join-Path $work 'Windows'
        foreach ($file in (Get-ChildItem $vendorRoot,$winRoot -Recurse -Filter '*.reg' -ErrorAction SilentlyContinue)) { Import-RegFile $file.FullName }
        foreach ($dir in (Get-ChildItem (Join-Path $vendorRoot 'ProgramData') -Directory -ErrorAction SilentlyContinue)) { Copy-DataDir $dir.FullName (Join-Path 'C:\ProgramData' $dir.Name) }
        foreach ($dir in (Get-ChildItem (Join-Path $vendorRoot 'AppData') -Directory -ErrorAction SilentlyContinue)) { Copy-DataDir $dir.FullName (Join-Path $env:APPDATA $dir.Name) }
        Write-Host 'Preset printer semua merk dipulihkan.'
    }

    if ($selItems -contains 'Printer' -and (Test-Path $brmFile)) {
        Copy-Item $brmFile $tempBrm -Force
        & $brm -R -S $env:COMPUTERNAME -F $tempBrm -O FORCE | Out-Null
        Remove-Item $tempBrm -Force -ErrorAction SilentlyContinue
        Write-Host 'Konfigurasi printer dipulihkan.'
    }

    if ($selItems -contains 'Shares') { Import-RegFile (Join-Path $work 'shares.reg'); Write-Host 'Share SMB dipulihkan.' }

    if ($selItems -contains 'QuickAccess' -and (Test-Path $quickWork)) {
        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        foreach ($dir in (Get-ChildItem $quickWork -Directory)) { Copy-DataDir $dir.FullName (Join-Path $recent $dir.Name) }
        Start-Process explorer.exe
        Write-Host 'Quick Access dipulihkan.'
    }

    if ($selItems -contains 'Credentials' -and (Test-Path $credWork)) {
        foreach ($dir in (Get-ChildItem $credWork -Directory)) { Copy-DataDir $dir.FullName (Join-Path $localAppData "Microsoft\$($dir.Name)") }
        Write-Host 'Kredensial dipulihkan. Baca CATATAN.txt untuk .crd.'
    }

    if ($selItems -contains 'MappedDrives' -and (Test-Path $mappedWork)) {
        $regFile = Join-Path $mappedWork 'mapnetworkdrive.reg'
        if (Test-Path $regFile) { Import-RegFile $regFile }
        Write-Host 'Map drive dipulihkan. Jalankan restore-mapped-drives.cmd bila perlu.'
    }

    if ($selItems -contains 'Chrome' -and (Test-Path $chromeWork)) {
        Copy-BrowserSettings $chromeData $chromeWork $true
        Write-Host 'Bookmark & setting Chrome dipulihkan, login Google tetap diperlukan.'
        
        
    }

    if ($selItems -contains 'TaskbarStart' -and (Test-Path $taskbarWork)) {
        Import-RegFile (Join-Path $taskbarWork 'taskband.reg')
        Copy-DataDir (Join-Path $taskbarWork 'TaskBar') $pinnedTaskbar
        Write-Host 'Taskbar dipulihkan. Start pin mungkin perlu di-pin ulang manual.'
    }

    if ($selItems -contains 'Desktop' -and (Test-Path $desktopWork)) {
        foreach ($file in (Get-ChildItem $desktopWork -Filter '*.reg')) { Import-RegFile $file.FullName }
        Copy-DataDir (Join-Path $desktopWork 'Themes') (Join-Path $env:APPDATA 'Microsoft\Windows\Themes')
        Write-Host 'Desktop + theme dipulihkan.'
    }

    if ($selItems -contains 'Explorer' -and (Test-Path $explorerWork)) {
        foreach ($file in (Get-ChildItem $explorerWork -Filter '*.reg')) { Import-RegFile $file.FullName }
        Write-Host 'Tampilan Explorer dipulihkan.'
    }

    if ($selItems -contains 'Fonts' -and (Test-Path $fontsWork)) {
        Copy-DataDir (Join-Path $fontsWork 'Fonts') (Join-Path $env:windir 'Fonts')
        Import-RegFile (Join-Path $fontsWork 'fonts.reg')
        Write-Host 'Font dipulihkan. Logout/login untuk effek.'
    }

    if ($selItems -contains 'Environment' -and (Test-Path $envWork)) {
        Import-RegFile (Join-Path $envWork 'environment.reg')
        Write-Host 'Environment variable dipulihkan.'
    }

    if ($selItems -contains 'Hosts' -and (Test-Path (Join-Path $hostsWork 'hosts'))) {
        Copy-Item (Join-Path $hostsWork 'hosts') (Join-Path $env:windir 'System32\drivers\etc\hosts') -Force
        Write-Host 'File hosts dipulihkan.'
    }

    if ($selItems -contains 'PowerPlan' -and (Test-Path (Join-Path $powerWork 'powerplan.pow'))) {
        try { $guid = (& powercfg /import (Join-Path $powerWork 'powerplan.pow') 2>$null | Select-String '([0-9a-f-]{36})').Matches[0].Value } catch { $guid = $null }
        if ($guid) { powercfg /setactive $guid }
        Write-Host 'Power plan dipulihkan.'
    }

    if ($selItems -contains 'ScheduledTasks' -and (Test-Path (Join-Path $tasksWork 'Tasks'))) {
        Copy-DataDir (Join-Path $tasksWork 'Tasks') (Join-Path $env:windir 'System32\Tasks')
        Write-Host 'Scheduled task dipulihkan.'
    }

    if ($selItems -contains 'Firewall' -and (Test-Path (Join-Path $firewallWork 'firewall.fwpolicy'))) {
        Copy-Item (Join-Path $firewallWork 'firewall.fwpolicy') $tempFw -Force
        & netsh advfirewall import $tempFw | Out-Null
        Remove-Item $tempFw -Force -ErrorAction SilentlyContinue
        Write-Host 'Rule firewall dipulihkan.'
    }

    if ($selItems -contains 'Edge' -and (Test-Path $edgeWork)) {
        Copy-BrowserSettings $edgeData $edgeWork $true
        Write-Host 'Bookmark & setting Edge dipulihkan, login tetap diperlukan.'
        
        
    }

    if ($selItems -contains 'Smb1' -and (Test-Path (Join-Path $smb1Work 'smb1-state.txt'))) {
        foreach ($line in (Get-Content (Join-Path $smb1Work 'smb1-state.txt'))) {
            $parts = $line -split '=', 2
            if ($parts.Count -ne 2) { continue }
            try {
                if ($parts[1] -eq 'Enabled') { Enable-WindowsOptionalFeature -Online -FeatureName $parts[0] -NoRestart -ErrorAction Stop | Out-Null }
                elseif ($parts[1] -eq 'Disabled') { Disable-WindowsOptionalFeature -Online -FeatureName $parts[0] -NoRestart -ErrorAction Stop | Out-Null }
            } catch { Write-Host "Gagal mengubah fitur $($parts[0]): $($_.Exception.Message)" }
        }
        Write-Host 'PERINGATAN: perubahan SMB1 mungkin perlu restart.'
    }

    if ($selItems -contains 'Wifi' -and (Test-Path $wifiWork)) {
        $tempProfile = Join-Path $env:TEMP 'wifi-profile.xml'
        foreach ($file in (Get-ChildItem $wifiWork -Filter '*.xml')) {
            try {
                Copy-Item $file.FullName $tempProfile -Force
                & netsh wlan add profile filename=$tempProfile 2>$null | Out-Null
            } catch { }
        }
        Remove-Item $tempProfile -Force -ErrorAction SilentlyContinue
        Write-Host 'Profil Wi-Fi dipulihkan.'
    }

    if ($selItems -contains 'Region' -and (Test-Path $regionWork)) {
        Import-RegFile (Join-Path $regionWork 'region.reg')
        $infoFile = Join-Path $regionWork 'region-info.txt'
        if (Test-Path $infoFile) {
            foreach ($line in (Get-Content $infoFile)) {
                if ($line -like 'TimeZone=*') {
                    $tz = $line.Substring(9)
                    try { Set-TimeZone -Id $tz -ErrorAction Stop } catch { Write-Host "Gagal set timezone: $tz" }
                }
            }
        }
        Write-Host 'Timezone + region dipulihkan.'
    }
    if ($selItems -contains 'Identity') {
        Write-Host "Identitas saat ini: $env:COMPUTERNAME / $env:USERNAME."
    }
    if ($selItems -contains 'Smb') { Apply-SmbCompat; Write-Host 'PERINGATAN: SMB compatibility diterapkan.' }

    Restart-ServiceQuiet Spooler
    Restart-ServiceQuiet LanmanServer
    Restart-ServiceQuiet LanmanWorkstation
    Write-Host 'Restore selesai. Logout/login ulang agar preset Epson dimuat.'
}

Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
$summary = if ($Mode -eq 'Backup') { "Backup selesai.`nLokasi: $root" } else { "Restore selesai.`nSumber: $root" }
$summary += "`nItem: " + ($selItems -join ', ')
try { [System.Windows.Forms.MessageBox]::Show($summary, 'Tools backup - restore setting windows 11', 'OK', 'Information') | Out-Null } catch { }
Write-Host ''
Write-Host 'Selesai. Tekan sembarang kunci untuk menutup jendela ini.'
try { [Console]::ReadKey($true) | Out-Null } catch { try { Read-Host 'Tekan ENTER untuk menutup.' | Out-Null } catch { } }
[Environment]::Exit(0)