@echo off
chcp 65001 >nul 2>&1
title DEVKIT - RESTUGBK
setlocal

where winget >nul 2>&1
if errorlevel 1 (
  echo.
  echo   [X] winget gak ketemu. Update "App Installer" dari Microsoft Store dulu.
  echo       Butuh Windows 10 1709+ / Windows 11.
  echo.
  pause
  exit /b
)

set "WG=winget install --exact --silent --accept-package-agreements --accept-source-agreements --id"

:menu
cls
echo.
echo   ===============================================
echo          D E V K I T   (Windows / winget)
echo           DEVKIT INSTALLER  -  RESTUGBK
echo            https://github.com/restugbk
echo   ===============================================
echo.
echo    -- INSTALL --
echo    [1] Git                 [7]  Go
echo    [2] Node.js LTS         [8]  Rust
echo    [3] PHP + Composer      [9]  Java (JDK)
echo    [4] Python 3            [10] MySQL
echo    [5] GitHub CLI          [11] PostgreSQL
echo    [6] Docker Desktop
echo    -- BULK dan LAIN --
echo    [12] Install SEMUA
echo    [13] Cek versi tool
echo    [0] Keluar
echo.
set "c="
set /p "c=  Pilih menu [0-13]: "

if "%c%"=="1"  ( %WG% Git.Git & pause & goto menu )
if "%c%"=="2"  ( %WG% OpenJS.NodeJS.LTS & pause & goto menu )
if "%c%"=="3"  goto php
if "%c%"=="4"  ( %WG% Python.Python.3.12 & pause & goto menu )
if "%c%"=="5"  ( %WG% GitHub.cli & pause & goto menu )
if "%c%"=="6"  ( %WG% Docker.DockerDesktop & echo   [!] Buka Docker Desktop and aktifin WSL2 backend. & pause & goto menu )
if "%c%"=="7"  ( %WG% GoLang.Go & pause & goto menu )
if "%c%"=="8"  ( %WG% Rustlang.Rustup & pause & goto menu )
if "%c%"=="9"  ( %WG% EclipseAdoptium.Temurin.21.JDK & pause & goto menu )
if "%c%"=="10" ( %WG% Oracle.MySQL & pause & goto menu )
if "%c%"=="11" ( %WG% PostgreSQL.PostgreSQL & pause & goto menu )
if "%c%"=="12" goto all
if "%c%"=="13" goto versions
if "%c%"=="0"  goto end

echo   [X] Pilihan gak valid: %c%
timeout /t 1 >nul
goto menu

:php
echo.
echo   Install PHP via winget...
%WG% PHP.PHP
echo.
echo   Download Composer installer resmi (getcomposer.org)...
curl -L -o "%TEMP%\Composer-Setup.exe" https://getcomposer.org/Composer-Setup.exe
if exist "%TEMP%\Composer-Setup.exe" (
  start "" "%TEMP%\Composer-Setup.exe"
) else (
  echo   [!] Gagal download Composer. Kalau PHP via winget juga gagal,
  echo       paling gampang pakai Laragon: https://laragon.org
)
pause
goto menu

:all
echo.
set "a="
set /p "a=  Install SEMUA (Git, Node, Python, gh, Go, Rust, Java, Docker)? (y/n): "
if /i not "%a%"=="y" goto menu
%WG% Git.Git
%WG% OpenJS.NodeJS.LTS
%WG% Python.Python.3.12
%WG% GitHub.cli
%WG% GoLang.Go
%WG% Rustlang.Rustup
%WG% EclipseAdoptium.Temurin.21.JDK
%WG% Docker.DockerDesktop
echo.
echo   [OK] Selesai. PHP+Composer dan database jalanin terpisah (menu 3/10/11).
echo        Buka terminal baru buat cek versi (menu 13).
pause
goto menu

:versions
echo.
echo   CEK VERSI TOOL (yang gak ada bakal kosong)
echo   ------------------------------------------
for %%T in (git node npm php composer python gh docker go rustc java mysql psql) do (
  where %%T >nul 2>&1 && ( echo   [*] %%T & %%T --version 2>nul ) || echo   [ ] %%T belum ada
)
pause
goto menu

:end
echo.
echo   Sampai jumpa, bro!
echo.
endlocal
exit /b
