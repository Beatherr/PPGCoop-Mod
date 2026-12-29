@echo off
chcp 65001 >nul
title PPG Co-op Multiplayer - Otomatik Kurulum
set "PS_SCRIPT=%~dp0dosyalar\kurulum.ps1"
if not exist "%PS_SCRIPT%" set "PS_SCRIPT=%~dp0kurulum.ps1"
if not exist "%PS_SCRIPT%" (
    echo [HATA] kurulum.ps1 bulunamadi! Lutfen once ZIP dosyasini bir klasore ayiklayin.
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%"
if errorlevel 1 (
    echo.
    echo Kurulum sirasinda bir hata olustu. Pencereyi kapatmak icin bir tusa basin...
    pause >nul
)
