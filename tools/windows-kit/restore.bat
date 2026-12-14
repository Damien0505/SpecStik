@echo off
rem SpecStik restore for the tinySA (Windows)
rem Puts back a copy saved by install.bat, exactly as it was, settings and
rem calibration included. Needs dfu-util.exe (version 0.11) in this folder.

setlocal EnableExtensions EnableDelayedExpansion
title SpecStik restore
cd /d "%~dp0"

set "DFU=%~dp0dfu-util.exe"
set "USBID=0483:df11"
set "ADDR=0x08000000"
set "LOG=%TEMP%\specstik-restore-%RANDOM%.txt"

echo.
echo  SpecStik restore for the tinySA
echo  -------------------------------
echo.
echo  This puts back a copy of your tinySA saved by install.bat.
echo.

if not exist "%DFU%" goto no_dfu
"%DFU%" -V 2>&1 | findstr /i /c:"dfu-util" >nul
if errorlevel 1 goto dfu_broken

rem ---------------------------------------------------------------------------
rem List the saved copies
rem ---------------------------------------------------------------------------
set "COUNT=0"
if exist "backups\" (
  for %%F in ("backups\SpecStik-backup-*.bin") do (
    set /a COUNT+=1
    set "FILE_!COUNT!=backups\%%~nxF"
  )
)
for %%F in ("SpecStik-backup-*.bin") do (
  set /a COUNT+=1
  set "FILE_!COUNT!=%%~nxF"
)
if "%COUNT%"=="0" goto no_backup

echo  Saved copies found:
echo.
for /l %%N in (1,1,%COUNT%) do echo    %%N   !FILE_%%N!
echo.
set "PICK="
set /p "PICK=  Type the number of the one to put back, then press Enter: "
set "BK="
for /l %%N in (1,1,%COUNT%) do if "!PICK!"=="%%N" set "BK=!FILE_%%N!"
if not defined BK goto bad_pick

rem The size tells which tinySA the copy came from
for %%A in ("%BK%") do set "BSIZE=%%~zA"
if "%BSIZE%"=="131072" (
  set "MODEL=tinySA, the original one with the 2.8 inch screen"
  set "OTHERCHIP=128*0002Kg"
  goto confirm
)
if "%BSIZE%"=="262144" (
  set "MODEL=tinySA Ultra or Ultra+, with the 4 inch screen"
  set "OTHERCHIP=064*0002Kg"
  goto confirm
)
goto bad_size

:confirm
echo.
echo  This copy came from a %MODEL%.
echo  Only put it back on that same tinySA.
echo.
choice /c YN /n /m "  Is that the tinySA you have plugged in? Type Y for yes or N for no: "
if errorlevel 2 goto cancelled

rem ---------------------------------------------------------------------------
rem Update mode
rem ---------------------------------------------------------------------------
echo.
echo  Put the tinySA in update mode:
echo.
echo    1. Switch the tinySA off.
echo    2. Push the jog switch in and hold it, then switch the tinySA on.
echo       Keep holding for a second, then let go.
echo    3. The screen goes black or white. That is update mode.
echo    4. Plug the tinySA into this computer with a USB cable that carries
echo       data.
echo.
echo  When the tinySA is in update mode and plugged in, press any key here.
pause >nul
echo.
echo  Looking for the tinySA...
"%DFU%" -l > "%LOG%" 2>&1
findstr /i /c:"%USBID%" "%LOG%" >nul
if errorlevel 1 goto not_found
rem The list shows the size of the chip: 064*0002Kg is 128 KB (original
rem tinySA), 128*0002Kg is 256 KB (Ultra). Stop only on a clear mismatch.
findstr /l /c:"%OTHERCHIP%" "%LOG%" >nul
if not errorlevel 1 goto wrong_model
echo  Found it.
echo.

rem ---------------------------------------------------------------------------
rem Put the copy back
rem ---------------------------------------------------------------------------
echo  Putting back %BK%
echo  This takes up to a minute. Do not unplug the tinySA.
echo  A warning about a missing DFU suffix is normal.
echo.
"%DFU%" -d %USBID% -a 0 -s %ADDR% -D "%BK%" > "%LOG%" 2>&1
set "RC=%errorlevel%"
type "%LOG%"
echo.
findstr /c:"File downloaded successfully" "%LOG%" >nul
if not errorlevel 1 goto restored
findstr /c:"Download done" "%LOG%" >nul
if errorlevel 1 goto flash_failed
if not "%RC%"=="0" goto flash_failed

:restored
echo  ------------------------------------------------------------
echo  Done. Your tinySA is back as it was when the copy was saved.
echo  ------------------------------------------------------------
echo.
echo  Unplug the USB cable, then switch the tinySA off and on again.
echo.
goto finish

rem ---------------------------------------------------------------------------
:no_dfu
echo  STOPPED: dfu-util.exe is not in this folder.
echo.
echo  It comes in the SpecStik Windows kit zip. Put restore.bat back in the
echo  extracted kit folder, next to dfu-util.exe, and run it from there.
echo  README.txt also explains how to get dfu-util 0.11 yourself.
goto fail

:dfu_broken
echo  STOPPED: dfu-util.exe is here but will not start.
echo.
echo  dfu-util.exe needs libusb-1.0.dll in the same folder. Extract
echo  the SpecStik Windows kit zip again with Extract All, so both files are
echo  there, then run restore.bat again.
goto fail

:no_backup
echo  STOPPED: no saved copies were found.
echo.
echo  install.bat saves them in the backups folder next to this file, with
echo  names that start with SpecStik-backup. If you moved yours, put it back
echo  in the backups folder, or in this folder, and run restore.bat again.
echo.
echo  You can also put the stock tinySA firmware back with any DFU tool.
echo  It is linked from https://tinysa.org
goto fail

:bad_pick
echo  STOPPED: that is not one of the numbers in the list.
echo  Run restore.bat again and type one of the numbers shown.
goto fail

:bad_size
echo  STOPPED: %BK% is %BSIZE% bytes.
echo.
echo  A copy saved by install.bat is 131072 bytes for the original tinySA,
echo  or 262144 bytes for the tinySA Ultra. This file is neither, so it is
echo  not used. Nothing was written to your tinySA.
goto fail

:cancelled
echo.
echo  Stopped, as you asked. Nothing was written to your tinySA.
goto fail

:not_found
echo  STOPPED: this computer cannot see the tinySA in update mode.
echo.
echo  Check that the screen is black or white, and try another USB port and
echo  cable. If it still is not found, see the driver fix in README.txt,
echo  using Zadig from https://zadig.akeo.ie/
echo.
echo  Nothing was written to your tinySA.
goto fail

:wrong_model
echo  STOPPED: the tinySA that is plugged in is not the model this copy
echo  came from. Its memory size is different.
echo.
echo  Plug in the tinySA the copy came from, or pick another copy.
echo  Nothing was written to your tinySA.
goto fail

:flash_failed
echo  STOPPED: putting the copy back did not finish.
echo.
echo  Your tinySA is not damaged. Update mode is built into its chip and
echo  cannot be erased. Switch it off, put it in update mode again, and run
echo  restore.bat again.
goto fail

:fail
echo.
if exist "%LOG%" del "%LOG%" >nul 2>&1
echo  Press any key to close this window.
pause >nul
endlocal
exit /b 1

:finish
if exist "%LOG%" del "%LOG%" >nul 2>&1
echo  Press any key to close this window.
pause >nul
endlocal
exit /b 0
