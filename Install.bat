@echo off
setlocal
REM ============================================================
REM  Handheld Cam - installer
REM ============================================================
REM  Double-click this file (or drag your "assettocorsa" folder
REM  onto it) to install both halves of the mod:
REM    1. the CSP Lua app  -> assettocorsa\apps\lua\HandheldCam
REM    2. the phone link (bridge + phone web app) inside that same
REM       folder; the game starts it by itself
REM  Safe to run again at any time to update.
REM ============================================================

set "ROOT=%~dp0"
set "ACPATH="

REM a dropped folder becomes %1
if not "%~1"=="" (
  if exist "%~1\apps\lua" set "ACPATH=%~1"
)

REM Ask Steam where its libraries are (covers games on any drive/folder).
if not defined ACPATH (
  echo Looking for your Assetto Corsa install...
  for /f "usebackq delims=" %%P in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=(Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath; $libs=@(); if($s){ $libs+=$s; $v=Join-Path $s 'steamapps\libraryfolders.vdf'; if(Test-Path $v){ foreach($m in (Select-String -Path $v -Pattern '^\s*.path.\s+.(.+).\s*$')){ $libs+=($m.Matches[0].Groups[1].Value -replace '\\\\','\') } } }; foreach($l in $libs){ $p=Join-Path $l 'steamapps\common\assettocorsa'; if(Test-Path (Join-Path $p 'apps\lua')){ $p; break } }" 2^>nul`) do (
    if not defined ACPATH set "ACPATH=%%P"
  )
)

REM Fallback: the usual spots on each drive.
if not defined ACPATH (
  for %%D in (C D E F G H) do (
    for %%P in (
      "%%D:\Program Files (x86)\Steam\steamapps\common\assettocorsa"
      "%%D:\SteamLibrary\steamapps\common\assettocorsa"
      "%%D:\Steam\steamapps\common\assettocorsa"
      "%%D:\Games\assettocorsa"
    ) do (
      if not defined ACPATH if exist "%%~P\apps\lua" set "ACPATH=%%~P"
    )
  )
)

if not defined ACPATH (
  echo.
  echo Could not find Assetto Corsa automatically.
  echo Drag your "assettocorsa" folder onto this .bat file, or paste
  echo its full path below ^(the one containing an "apps" folder^):
  set /p "ACPATH=Path: "
)
REM pasted paths often come wrapped in quotes
if defined ACPATH set ACPATH=%ACPATH:"=%

if not exist "%ACPATH%\apps\lua" (
  echo.
  echo [!] "%ACPATH%" does not look like an Assetto Corsa folder
  echo     ^(expected an "apps\lua" subfolder in there^). Aborting.
  echo.
  pause
  exit /b 1
)

echo Found Assetto Corsa: %ACPATH%

where node >nul 2>nul
if errorlevel 1 (
  echo.
  echo [!] Node.js is required for the phone link ^(the small program that
  echo     relays your phone's motion to the game^) and wasn't found.
  echo     Grab the LTS installer from https://nodejs.org, run it, then
  echo     run this installer again.
  echo     ^(The release zip from GitHub includes everything and needs no Node.js.^)
  echo.
  start "" https://nodejs.org
  pause
  exit /b 1
)

pushd "%ROOT%bridge"
REM Install the locked dependencies if the checkout has no usable local tree.
call npm ls --depth=0 >nul 2>nul
if errorlevel 1 (
  echo Installing the phone link's dependencies ^(needs internet^)...
  call npm ci --omit=dev --no-fund --no-audit
  if errorlevel 1 (
    popd
    echo [!] npm ci failed. Check your internet connection and run this again.
    pause
    exit /b 1
  )
)
popd

set "APPDIR=%ACPATH%\apps\lua\HandheldCam"

REM Every folder in apps\lua is its own app to CSP, so a backup copy of this
REM one (HandheldCam.bak, "HandheldCam - Copy") also loads, shows up as a
REM second icon and steals the phone's packets. Park them outside apps\lua.
for /d %%D in ("%ACPATH%\apps\lua\*") do (
  if /i not "%%~nxD"=="HandheldCam" if exist "%%~fD\HandheldCam.lua" (
    echo Moving an old copy out of the way: %%~nxD
    if not exist "%ACPATH%\apps\HandheldCam-old-copies" mkdir "%ACPATH%\apps\HandheldCam-old-copies"
    move "%%~fD" "%ACPATH%\apps\HandheldCam-old-copies\%%~nxD-%RANDOM%" >nul
  )
)

echo Installing the in-game app...
robocopy "%ROOT%lua-app\HandheldCam" "%APPDIR%" /MIR /XD bridge phone-app runtime /NFL /NDL /NJH /NJS >nul
if errorlevel 8 goto copyfail
robocopy "%ROOT%bridge" "%APPDIR%\bridge" /MIR /XD certs /XF *.bat *.sh /NFL /NDL /NJH /NJS >nul
if errorlevel 8 goto copyfail
copy /y "%ROOT%bridge\usb-android.bat" "%APPDIR%\bridge\usb-android.bat" >nul
if errorlevel 1 goto copyfail
robocopy "%ROOT%phone-app" "%APPDIR%\phone-app" /MIR /NFL /NDL /NJH /NJS >nul
if errorlevel 8 goto copyfail
echo   done.

echo.
echo ============================================================
echo   Installed. In Content Manager, enable "Handheld Cam" under
echo   Apps, open its window in-game and scan the QR code. The game
echo   starts the phone link by itself; nothing else to run.
echo ============================================================
echo.
pause
exit /b 0

:copyfail
echo [!] Copying the app failed. Is Assetto Corsa running? Close it and try again.
pause
exit /b 1
