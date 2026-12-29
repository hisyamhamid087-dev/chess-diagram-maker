@echo off
setlocal enabledelayedexpansion

set "APP_DIR=%USERPROFILE%\Apps\ChessDiagram"
set "ICON=%USERPROFILE%\Desktop\SOLO.ico"
set "SHORTCUT=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Chess Diagram.lnk"
set "SEARCH_DIR=%USERPROFILE%\Desktop"

echo Looking for the newest HTML2EXE build in %SEARCH_DIR%...
for /f "delims=" %%F in ('dir /b /a-d /o-d "%SEARCH_DIR%\*.exe" 2^>nul') do (
    if /i not "%%F"=="ResourceHacker.exe" if /i not "%%F"=="HTML2EXE-offline.exe" (
        set "BUILD_EXE=%SEARCH_DIR%\%%F"
        goto :found
    )
)

echo No .exe found on Desktop. Put your new HTML2EXE .exe on Desktop and try again.
pause
exit /b 1

:found
echo Found: "%BUILD_EXE%"
echo Launching briefly to unpack IExpress temp files...
start "" "%BUILD_EXE%"

:: Wait up to 15 seconds for IXP*.TMP to appear with Webview.exe
set "TMP_SRC="
for /l %%i in (1,1,15) do (
    for /d %%D in ("%TEMP%\IXP*.TMP") do (
        if exist "%%D\Webview.exe" (
            set "TMP_SRC=%%D"
            goto :unpacked
        )
    )
    timeout /t 1 /nobreak >nul
)

echo Could not find unpacked Webview.exe in %TEMP%\IXP*.TMP.
pause
exit /b 1

:unpacked
echo Unpacked folder found: "%TMP_SRC%"
echo Copying everything to "%APP_DIR%"...
if not exist "%APP_DIR%" mkdir "%APP_DIR%"
xcopy "%TMP_SRC%\*" "%APP_DIR%\" /E /I /Y /Q >nul

echo Closing temporary instance...
taskkill /im Webview.exe /f >nul 2>&1

echo Updating Start Menu shortcut with SOLO.ico...
powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut('%SHORTCUT%'); $s.TargetPath='%APP_DIR%\Webview.exe'; $s.WorkingDirectory='%APP_DIR%'; if(Test-Path '%ICON%'){ $s.IconLocation='%ICON%' }; $s.Save()"

echo Done! Launch "Chess Diagram" from Start Menu for instant popup-free startup.
pause
