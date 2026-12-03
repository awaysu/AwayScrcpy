@echo off
cd /d "%~dp0dist"
start "" wscript.exe scrcpy-noconsole.vbs %*
