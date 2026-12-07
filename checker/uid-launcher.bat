@echo off
rem Trimaxion: проверка ключей BingX. Этот батник — только запускатель:
rem вся логика в uid.ps1 рядом (открытый текст — можно прочитать в Блокноте до запуска).
chcp 65001 >nul
echo Trimaxion: proverka klyuchey (logika - v uid.ps1, otkroy v Bloknote esli hochesh proverit)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0uid.ps1"
