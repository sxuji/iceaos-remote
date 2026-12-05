@echo off
rem ICEAOS Remote sunucusunu internete acar. Windows "Evet" diye sorar, onayla.
powershell -NoProfile -Command "Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File \"%~dp0internete-ac.ps1\"'"
