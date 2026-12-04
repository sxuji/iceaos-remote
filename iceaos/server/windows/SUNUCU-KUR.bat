@echo off
rem ICEAOS Remote sunucusu (ana terminal). Windows "Evet" diye sorar, onayla.
powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File \"%~dp0sunucu-kur.ps1\"'"
