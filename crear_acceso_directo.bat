@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$d=[Environment]::GetFolderPath('Desktop'); $s=(New-Object -ComObject WScript.Shell).CreateShortcut($d+'\Linguo Vox Lab.lnk'); $s.TargetPath='%~dp0abrir_app_sin_python.bat'; $s.WorkingDirectory='%~dp0'; $s.IconLocation='%~dp0linguo_vox.ico'; $s.WindowStyle=7; $s.Save()"
echo.
echo Listo. Busca "Linguo Vox Lab" en tu Escritorio.
echo No muevas ni borres esta carpeta.
pause
