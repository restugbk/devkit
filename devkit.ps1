# =====================================================================
#   DEVKIT (Windows) - Auto Install Bahan Ngoding via winget
#   POWERED BY RESTUGBK  -  github.com/restugbk
# =====================================================================
#
#   Jalanin (disaranin Run as Administrator):
#     powershell -ExecutionPolicy Bypass -File devkit.ps1
#   Atau tanpa PowerShell: pakai devkit.bat (dobel-klik / jalanin di CMD)
#
#   Catatan: file ini ASCII-only biar gak error encoding di Windows PowerShell 5.1.

# ──────────────────────────────────────────────────────────────────────
$ErrorActionPreference = "Continue"

function Write-Info { param($m) Write-Host "  > $m" -ForegroundColor Cyan }
function Write-Ok   { param($m) Write-Host "  [OK] $m" -ForegroundColor Green }
function Write-Warn { param($m) Write-Host "  [!] $m" -ForegroundColor Yellow }
function Write-Err  { param($m) Write-Host "  [X] $m" -ForegroundColor Red }

function Test-Admin {
    $p = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Has-Cmd { param($c) return [bool](Get-Command $c -ErrorAction SilentlyContinue) }

function Ensure-Winget {
    if (-not (Has-Cmd winget)) {
        Write-Err "winget gak ketemu. Update 'App Installer' dari Microsoft Store dulu."
        Write-Warn "Butuh Windows 10 1709+ / Windows 11."
        return $false
    }
    return $true
}

function Winget-Install {
    param([string]$Id, [string]$Name)
    Write-Info "Install $Name ($Id)..."
    winget install --id $Id --exact --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -eq 0) { Write-Ok "$Name terpasang." }
    else { Write-Warn "$Name mungkin gagal / udah ada (exit $LASTEXITCODE)." }
}

function Pause-Menu { Read-Host "`n  Tekan ENTER buat balik ke menu" | Out-Null }

function Install-Git    { if (Ensure-Winget) { Winget-Install "Git.Git" "Git" }; Pause-Menu }
function Install-Node   { if (Ensure-Winget) { Winget-Install "OpenJS.NodeJS.LTS" "Node.js LTS" }; Pause-Menu }
function Install-Python { if (Ensure-Winget) { Winget-Install "Python.Python.3.12" "Python 3.12" }; Pause-Menu }
function Install-Gh     { if (Ensure-Winget) { Winget-Install "GitHub.cli" "GitHub CLI" }; Pause-Menu }
function Install-Go     { if (Ensure-Winget) { Winget-Install "GoLang.Go" "Go" }; Pause-Menu }
function Install-Rust   { if (Ensure-Winget) { Winget-Install "Rustlang.Rustup" "Rust (rustup)" }; Pause-Menu }
function Install-Java   { if (Ensure-Winget) { Winget-Install "EclipseAdoptium.Temurin.21.JDK" "Java JDK 21 (Temurin)" }; Pause-Menu }
function Install-MySQL  { if (Ensure-Winget) { Winget-Install "Oracle.MySQL" "MySQL" }; Pause-Menu }
function Install-Pg     { if (Ensure-Winget) { Winget-Install "PostgreSQL.PostgreSQL" "PostgreSQL" }; Pause-Menu }

function Install-Docker {
    if (-not (Ensure-Winget)) { Pause-Menu; return }
    if (-not (Test-Admin)) { Write-Warn "Docker Desktop butuh Administrator. Jalanin PowerShell as Admin." }
    Winget-Install "Docker.DockerDesktop" "Docker Desktop"
    Write-Warn "Setelah install, buka Docker Desktop & aktifin WSL2 backend."
    Pause-Menu
}

function Install-PhpComposer {
    if (-not (Ensure-Winget)) { Pause-Menu; return }
    Write-Info "Install PHP via winget..."
    winget install --id "PHP.PHP" --exact --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        Write-Warn "PHP via winget gagal/gak tersedia. Di Windows paling gampang pakai Laragon"
        Write-Warn "(https://laragon.org) - bundle PHP + Composer + Node + MySQL."
        Pause-Menu; return
    }
    Write-Ok "PHP terpasang."
    $env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
    if (-not (Has-Cmd php)) { Write-Warn "php belum kebaca di PATH; buka PowerShell baru lalu ulangi (menu 3)."; Pause-Menu; return }

    Write-Info "Install Composer (resmi getcomposer.org)..."
    $dir = "$env:ProgramData\ComposerBin"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    try {
        php -r "copy('https://getcomposer.org/installer', getenv('TEMP').'\composer-setup.php');"
        php "$env:TEMP\composer-setup.php" --install-dir="$dir" --filename=composer.phar
        Remove-Item "$env:TEMP\composer-setup.php" -ErrorAction SilentlyContinue
        $bat = @'
@echo off
php "%~dp0composer.phar" %*
'@
        Set-Content -Encoding ASCII -Path "$dir\composer.bat" -Value $bat
        $uPath = [Environment]::GetEnvironmentVariable("Path","User")
        if ($uPath -notlike "*$dir*") { [Environment]::SetEnvironmentVariable("Path", "$uPath;$dir", "User") }
        Write-Ok "Composer terpasang di $dir (buka terminal baru biar 'composer' kebaca)."
    } catch {
        Write-Err "Composer gagal: $_"
    }
    Pause-Menu
}

function Install-All {
    Write-Host ""
    $c = Read-Host "  Install SEMUA (Git, Node, Python, gh, Go, Rust, Java, Docker)? (y/n)"
    if ($c -notmatch '^[yY]') { Write-Info "Dibatalkan."; Pause-Menu; return }
    if (-not (Ensure-Winget)) { Pause-Menu; return }
    Winget-Install "Git.Git" "Git"
    Winget-Install "OpenJS.NodeJS.LTS" "Node.js LTS"
    Winget-Install "Python.Python.3.12" "Python 3.12"
    Winget-Install "GitHub.cli" "GitHub CLI"
    Winget-Install "GoLang.Go" "Go"
    Winget-Install "Rustlang.Rustup" "Rust"
    Winget-Install "EclipseAdoptium.Temurin.21.JDK" "Java JDK 21"
    Winget-Install "Docker.DockerDesktop" "Docker Desktop"
    Write-Warn "PHP+Composer & database dijalanin terpisah (menu 3/10/11)."
    Write-Ok "Selesai. Buka terminal baru buat cek versi (menu 13)."
    Pause-Menu
}

function Show-Versions {
    Write-Host "`n  CEK VERSI TOOL`n" -ForegroundColor Blue
    $tools = @{
        "git"="git --version"; "node"="node -v"; "npm"="npm -v";
        "php"="php -v"; "composer"="composer --version"; "python"="python --version";
        "gh"="gh --version"; "docker"="docker --version"; "go"="go version";
        "rustc"="rustc --version"; "java"="java -version"; "mysql"="mysql --version"; "psql"="psql --version"
    }
    foreach ($t in @("git","node","npm","php","composer","python","gh","docker","go","rustc","java","mysql","psql")) {
        if (Has-Cmd $t) {
            $v = (& cmd /c "$($tools[$t]) 2>&1" | Select-Object -First 1)
            Write-Host ("   [*] {0,-10} {1}" -f $t, $v) -ForegroundColor Green
        } else {
            Write-Host ("   [ ] {0,-10} belum ada" -f $t) -ForegroundColor DarkGray
        }
    }
    Pause-Menu
}

function Config-Git {
    if (-not (Has-Cmd git)) { Write-Err "Git belum keinstall (menu 1 dulu)."; Pause-Menu; return }
    $name  = Read-Host "  Nama (user.name)"
    $email = Read-Host "  Email (user.email)"
    if ($name)  { git config --global user.name "$name" }
    if ($email) { git config --global user.email "$email" }
    git config --global init.defaultBranch main
    Write-Ok "Git dikonfigurasi."
    Pause-Menu
}

function Show-Header {
    Clear-Host
    Write-Host ""
    Write-Host "    ____  _______     ___  _____ _____ " -ForegroundColor Cyan
    Write-Host "   |  _ \| ____\ \   / / |/ /_ _|_   _|" -ForegroundColor Cyan
    Write-Host "   | | | |  _|  \ \ / /| ' / | |  | |  " -ForegroundColor Blue
    Write-Host "   | |_| | |___  \ V / | . \ | |  | |  " -ForegroundColor Blue
    Write-Host "   |____/|_____|  \_/  |_|\_\___| |_|  " -ForegroundColor Magenta
    Write-Host ""
    Write-Host "   DEVKIT AUTO INSTALLER " -ForegroundColor Green -NoNewline
    Write-Host "| POWERED BY " -ForegroundColor DarkGray -NoNewline
    Write-Host "RESTUGBK" -ForegroundColor Magenta
    Write-Host "   Github : https://github.com/restugbk" -ForegroundColor Blue
    Write-Host "   =============================================" -ForegroundColor Cyan
    $adm = if (Test-Admin) { "Administrator" } else { "user biasa (sebagian tool butuh Admin)" }
    Write-Host "   Mode  : $adm" -ForegroundColor Yellow
    Write-Host ""
}

function Show-Menu {
    Write-Host "   -- INSTALL --" -ForegroundColor Cyan
    Write-Host "   [1] Git"
    Write-Host "   [2] Node.js (LTS) + npm"
    Write-Host "   [3] PHP + Composer"
    Write-Host "   [4] Python 3"
    Write-Host "   [5] GitHub CLI (gh)"
    Write-Host "   [6] Docker Desktop"
    Write-Host "   -- BAHASA & DATABASE --" -ForegroundColor Cyan
    Write-Host "   [7] Go            [9]  Java (JDK)"
    Write-Host "   [8] Rust          [10] MySQL        [11] PostgreSQL"
    Write-Host "   -- BULK & LAIN --" -ForegroundColor Cyan
    Write-Host "   [12] Install SEMUA" -ForegroundColor Yellow
    Write-Host "   [13] Cek versi tool"
    Write-Host "   [14] Konfigurasi Git"
    Write-Host "   [0] Keluar" -ForegroundColor Yellow
    Write-Host ""
}

while ($true) {
    Show-Header
    Show-Menu
    $choice = Read-Host "  Pilih menu [0-14]"
    switch ($choice) {
        "1"  { Install-Git }
        "2"  { Install-Node }
        "3"  { Install-PhpComposer }
        "4"  { Install-Python }
        "5"  { Install-Gh }
        "6"  { Install-Docker }
        "7"  { Install-Go }
        "8"  { Install-Rust }
        "9"  { Install-Java }
        "10" { Install-MySQL }
        "11" { Install-Pg }
        "12" { Install-All }
        "13" { Show-Versions }
        "14" { Config-Git }
        "0"  { Write-Host "`n  Sampai jumpa, bro!`n" -ForegroundColor Green; exit }
        default { Write-Err "Pilihan gak valid: '$choice'"; Start-Sleep -Seconds 1 }
    }
}
