@echo off
REM Launches the Mjolnir Flasher GUI. The PowerShell host runs hidden;
REM only the GUI window appears.
powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0Mjolnir-Flasher.ps1"
