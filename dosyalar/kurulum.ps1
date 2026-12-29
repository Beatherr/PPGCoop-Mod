param(
    [switch]$DetectOnly,
    [switch]$AutoInstall,
    [switch]$AutoUninstall,
    [string]$TargetDir
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ModVersion = '1.3.0'
$RepoSlug = 'Beatherr/PPGCoop-Mod'
$PayloadItems = @('BepInEx', 'winhttp.dll', 'doorstop_config.ini', '.doorstop_version')
$UninstallExtraItems = @('KURULUM.txt')

function Write-Banner {
    Clear-Host
    Write-Host '============================================================' -ForegroundColor Cyan
    Write-Host "   PPG Co-op Multiplayer v$ModVersion - Otomatik Kurulum" -ForegroundColor White
    Write-Host '   People Playground (Tum Guncel Surumler / Windows x64)' -ForegroundColor DarkCyan
    Write-Host '============================================================' -ForegroundColor Cyan
    Write-Host ''
}

function Find-PeoplePlaygroundDir {
    $candidates = New-Object System.Collections.Generic.List[string]

    # 1) Read Steam installation path from Windows Registry
    $steamPaths = @()
    foreach ($regPath in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam')) {
        try {
            $item = Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue
            if ($item) {
                if ($item.SteamPath) { $steamPaths += ($item.SteamPath -replace '/', '\') }
                if ($item.InstallPath) { $steamPaths += ($item.InstallPath -replace '/', '\') }
            }
        } catch { }
    }

    # 2) Parse Steam libraryfolders.vdf to discover ALL Steam library drives
    foreach ($sp in ($steamPaths | Select-Object -Unique)) {
        if ([string]::IsNullOrWhiteSpace($sp)) { continue }
        $candidates.Add((Join-Path $sp 'steamapps\common\People Playground'))
        $vdf = Join-Path $sp 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            try {
                $vdfText = Get-Content -Path $vdf -Raw -ErrorAction SilentlyContinue
                $matches = [regex]::Matches($vdfText, '"path"\s+"([^"]+)"')
                foreach ($m in $matches) {
                    $libPath = $m.Groups[1].Value -replace '\\\\', '\'
                    $candidates.Add((Join-Path $libPath 'steamapps\common\People Playground'))
                }
            } catch { }
        }
    }

    # 3) Common fallback paths across drives
    foreach ($drive in @('C', 'D', 'E', 'F', 'G')) {
        $candidates.Add("${drive}:\SteamLibrary\steamapps\common\People Playground")
        $candidates.Add("${drive}:\Steam\steamapps\common\People Playground")
        $candidates.Add("${drive}:\Program Files (x86)\Steam\steamapps\common\People Playground")
        $candidates.Add("${drive}:\Games\Steam\steamapps\common\People Playground")
    }

    foreach ($dir in ($candidates | Select-Object -Unique)) {
        if (Test-Path (Join-Path $dir 'People Playground.exe')) {
            return $dir
        }
    }
    return $null
}

function Select-FolderManually {
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'People Playground.exe dosyasinin bulundugu klasoru secin'
        $dlg.ShowNewFolderButton = $false
        if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            if (Test-Path (Join-Path $dlg.SelectedPath 'People Playground.exe')) {
                return $dlg.SelectedPath
            }
            Write-Host '[UYARI] Secilen klasorde People Playground.exe bulunamadi.' -ForegroundColor Yellow
        }
    } catch { }
    return $null
}

function Ensure-GameClosed([string]$PpgDir, [bool]$NonInteractive) {
    $procs = Get-Process -Name 'People Playground' -ErrorAction SilentlyContinue
    if (-not $procs) { return $true }
    # Only require closing if the running executable is inside the target directory
    $normTarget = [IO.Path]::GetFullPath($PpgDir).TrimEnd('\')
    $matching = @()
    foreach ($p in $procs) {
        try {
            $exeDir = Split-Path -Parent $p.MainModule.FileName
            if ([IO.Path]::GetFullPath($exeDir).TrimEnd('\') -ieq $normTarget) { $matching += $p }
        } catch { $matching += $p }
    }
    if ($matching.Count -eq 0) { return $true }

    Write-Host '[!] People Playground su an acik! Kurulum/kaldirma icin oyunun kapanmasi gerekiyor.' -ForegroundColor Yellow
    if ($NonInteractive) {
        $matching | Stop-Process -Force
        Start-Sleep -Milliseconds 1200
        return $true
    }

    $ans = Read-Host 'Oyunu simdi otomatik kapatayim mi? (E/H)'
    if ($ans -match '^[eEyY]') {
        $matching | Stop-Process -Force
        Start-Sleep -Milliseconds 1200
        Write-Host '[OK] People Playground kapatildi.' -ForegroundColor Green
        return $true
    }
    Write-Host 'Lutfen once oyunu kapatip tekrar deneyin.' -ForegroundColor Red
    return $false
}

function Resolve-PayloadSource {
    # Offline mode 1: kurulum.ps1 is inside dosyalar/ alongside BepInEx & winhttp.dll
    if ((Test-Path (Join-Path $ScriptDir 'BepInEx\plugins\PPGCoop.dll')) -and (Test-Path (Join-Path $ScriptDir 'winhttp.dll'))) {
        return @{ Dir = $ScriptDir; IsTemp = $false }
    }

    # Offline mode 2: dosyalar/ subfolder next to kurulum.ps1
    $subDir = Join-Path $ScriptDir 'dosyalar'
    if ((Test-Path (Join-Path $subDir 'BepInEx\plugins\PPGCoop.dll')) -and (Test-Path (Join-Path $subDir 'winhttp.dll'))) {
        return @{ Dir = $subDir; IsTemp = $false }
    }

    # Online standalone mode: download latest official release ZIP from GitHub
    Write-Host '[*] Yerel mod dosyalari bulunamadi, GitHub Releases uzerinden indiriliyor...' -ForegroundColor Cyan
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    try {
        $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$RepoSlug/releases/latest" -Headers @{'User-Agent'='PPGCoopInstaller'}
        $asset = $rel.assets | Where-Object { $_.name -like 'PPGCoop-*.zip' } | Select-Object -First 1
        if (-not $asset) { throw 'Release icinde PPGCoop ZIP dosyasi bulunamadi.' }

        $tmpRoot = Join-Path $env:TEMP ("PPGCoop_Install_" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
        New-Item -ItemType Directory -Force -Path $tmpRoot | Out-Null
        $zipFile = Join-Path $tmpRoot $asset.name
        Write-Host "    Indiriliyor: $($asset.name)..." -ForegroundColor Gray
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipFile -UseBasicParsing
        $extractDir = Join-Path $tmpRoot 'extracted'
        Expand-Archive -Path $zipFile -DestinationPath $extractDir -Force
        $payloadDir = Join-Path $extractDir 'dosyalar'
        if (-not (Test-Path (Join-Path $payloadDir 'winhttp.dll'))) { $payloadDir = $extractDir }
        return @{ Dir = $payloadDir; IsTemp = $true; TempRoot = $tmpRoot }
    } catch {
        throw "GitHub'dan indirilemedi ($($_.Exception.Message)). Lutfen tam ZIP paketini indirip icindeki KURULUM_BASLAT.bat dosyasini calistirin."
    }
}

function Install-Mod([string]$PpgDir, [bool]$NonInteractive) {
    if (-not (Ensure-GameClosed $PpgDir $NonInteractive)) { return }

    $srcInfo = Resolve-PayloadSource
    $srcDir = $srcInfo.Dir
    try {
        $normSrc = [IO.Path]::GetFullPath($srcDir).TrimEnd('\')
        $normDst = [IO.Path]::GetFullPath($PpgDir).TrimEnd('\')

        if ($normSrc -ieq $normDst) {
            Write-Host '[OK] Mod dosyalari zaten People Playground klasorunun icinde!' -ForegroundColor Green
        } else {
            Write-Host "[*] Dosyalar kopyalaniyor -> $PpgDir" -ForegroundColor Cyan
            foreach ($item in $PayloadItems) {
                $from = Join-Path $srcDir $item
                if (Test-Path $from) {
                    Copy-Item -Path $from -Destination $PpgDir -Recurse -Force
                }
            }
        }

        $dllCheck = Join-Path $PpgDir 'BepInEx\plugins\PPGCoop.dll'
        $winhttpCheck = Join-Path $PpgDir 'winhttp.dll'
        if ((Test-Path $dllCheck) -and (Test-Path $winhttpCheck)) {
            Write-Host ''
            Write-Host '============================================================' -ForegroundColor Green
            Write-Host "   KURULUM BASARIYLA TAMAMLANDI! (v$ModVersion)" -ForegroundColor Green
            Write-Host '============================================================' -ForegroundColor Green
            Write-Host "  Konum   : $PpgDir" -ForegroundColor Gray
            Write-Host '  [F8]    : Co-op menusunu acar / gizler (tekerlekle kaydir)' -ForegroundColor White
            Write-Host '  [B]     : Haritada kendi renginde isaret (Ping) birakir' -ForegroundColor White
            Write-Host '  Host    : Haritaya gir -> F8 -> Steam Lobisi Kur -> Davet Et' -ForegroundColor Cyan
            Write-Host '  Arkadas : Steam davetine tikla veya F8 -> Lobby ID ile Katil' -ForegroundColor Yellow
            Write-Host ''

            if (-not $NonInteractive) {
                $launch = Read-Host 'People Playground oyununu simdi Steam uzerinden baslatayim mi? (E/H)'
                if ($launch -match '^[eEyY]') {
                    Start-Process 'steam://rungameid/1118200'
                }
            }
        } else {
            throw 'Kurulum sonrasi dogrulama basarisiz (PPGCoop.dll veya winhttp.dll eksik).'
        }
    } finally {
        if ($srcInfo.IsTemp -and $srcInfo.TempRoot -and (Test-Path $srcInfo.TempRoot)) {
            Remove-Item -Recurse -Force $srcInfo.TempRoot -ErrorAction SilentlyContinue
        }
    }
}

function Uninstall-Mod([string]$PpgDir, [bool]$NonInteractive) {
    if (-not (Ensure-GameClosed $PpgDir $NonInteractive)) { return }

    Write-Host "[*] PPG Co-op ve BepInEx kaldiriliyor -> $PpgDir" -ForegroundColor Yellow
    foreach ($item in ($PayloadItems + $UninstallExtraItems)) {
        $p = Join-Path $PpgDir $item
        if (Test-Path $p) {
            Remove-Item -Path $p -Recurse -Force
            Write-Host "    Silindi: $item" -ForegroundColor Gray
        }
    }
    Write-Host ''
    Write-Host '[OK] Kaldirma tamamlandi. Oyunun tum orijinal dosyalari korundu.' -ForegroundColor Green
}

# --- Entry Point ---
$detected = if (-not [string]::IsNullOrWhiteSpace($TargetDir)) { $TargetDir } else { Find-PeoplePlaygroundDir }

if ($DetectOnly) {
    if ($detected) {
        Write-Host "DETECTED=$detected"
        exit 0
    } else {
        Write-Host 'DETECTED=NONE'
        exit 1
    }
}

if ($AutoInstall) {
    if (-not $detected) { throw 'People Playground klasoru bulunamadi.' }
    Install-Mod -PpgDir $detected -NonInteractive $true
    exit 0
}

if ($AutoUninstall) {
    if (-not $detected) { throw 'People Playground klasoru bulunamadi.' }
    Uninstall-Mod -PpgDir $detected -NonInteractive $true
    exit 0
}

Write-Banner

if ($detected) {
    Write-Host "[OK] People Playground otomatik bulundu:" -ForegroundColor Green
    Write-Host "     $detected" -ForegroundColor White
    $exePath = Join-Path $detected 'People Playground.exe'
    try {
        $verInfo = (Get-Item $exePath -ErrorAction SilentlyContinue).VersionInfo
        if ($verInfo -and -not [string]::IsNullOrWhiteSpace($verInfo.ProductVersion)) {
            Write-Host "     Motor/Surum: $($verInfo.ProductVersion) (Tum guncel surumler desteklenir)" -ForegroundColor DarkCyan
        }
    } catch { }
} else {
    Write-Host '[!] People Playground otomatik bulunamadi. Lutfen oyun klasorunu secin.' -ForegroundColor Yellow
    $detected = Select-FolderManually
    if (-not $detected) {
        Write-Host 'Kurulum iptal edildi.' -ForegroundColor Red
        Read-Host 'Cikmak icin Enter tusuna basin'
        exit 1
    }
}

Write-Host ''
Write-Host '  [1] PPG Co-op Kur / Guncelle (Onerilen)' -ForegroundColor Cyan
Write-Host '  [2] PPG Co-op Kaldir (Uninstall)' -ForegroundColor Yellow
Write-Host '  [3] Farkli Oyun Klasoru Sec' -ForegroundColor Gray
Write-Host '  [0] Cikis' -ForegroundColor DarkGray
Write-Host ''

$choice = Read-Host 'Seciminiz (1/2/3/0)'
switch ($choice.Trim()) {
    '1' { Install-Mod -PpgDir $detected -NonInteractive $false }
    '2' { Uninstall-Mod -PpgDir $detected -NonInteractive $false }
    '3' {
        $manual = Select-FolderManually
        if ($manual) { Install-Mod -PpgDir $manual -NonInteractive $false }
    }
    default { Write-Host 'Cikis yapildi.' -ForegroundColor Gray }
}

Write-Host ''
Read-Host 'Kapatmak icin Enter tusuna basin'
