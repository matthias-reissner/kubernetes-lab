@echo off
setlocal
cd /d "%~dp0"

where.exe packer >nul 2>nul
if errorlevel 1 (
    echo ERROR: Packer is not installed or is not on PATH.
    exit /b 1
)

where.exe vagrant >nul 2>nul
if errorlevel 1 (
    echo ERROR: Vagrant is not installed or is not on PATH.
    exit /b 1
)

if exist "%SystemRoot%\System32\OpenSSH\ssh-keygen.exe" set "PATH=%PATH%;%SystemRoot%\System32\OpenSSH"
where.exe ssh-keygen >nul 2>nul
if errorlevel 1 (
    echo ERROR: Windows OpenSSH Client ssh-keygen is not installed or is not on PATH.
    exit /b 1
)

set "VBOX_DIR=%ProgramFiles%\Oracle\VirtualBox"
if not exist "%VBOX_DIR%\VBoxManage.exe" (
    echo ERROR: VirtualBox was not found at "%VBOX_DIR%".
    exit /b 1
)
set "PATH=%PATH%;%VBOX_DIR%"

rem The PowerShell helper resolves the latest Alpine ISO, creates a temporary SSH key, validates and builds the box, then removes the key.
if not exist "output" mkdir "output"

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "build-box.ps1"
if errorlevel 1 (
    echo ERROR: Packer failed to build the box.
    exit /b 1
)

vagrant box add --force --name alpine-virtualbox "output\alpine-virtualbox.box"
if errorlevel 1 (
    echo ERROR: The box was built but could not be registered with Vagrant.
    exit /b 1
)

echo.
echo Box built and registered as alpine-virtualbox.
echo Start it with: vagrant up --provider virtualbox
exit /b 0
