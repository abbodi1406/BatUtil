@setlocal DisableDelayedExpansion
@echo off
set "_u=https://kutt.to/W10UI2"
set "_o=W10UI.zip"
set "_z=dism\7z.exe"
set "_w=%~dp0"
setlocal EnableDelayedExpansion
pushd "!_w!"
if exist "%_o%" del /f /q "%_o%" 1>nul 2>nul

:doAria
set _e=0
for %%i in (aria2c.exe) do @if not "%%~$PATH:i"=="" set _e=1
if %_e%==0 goto :doCurl
echo.
echo Downloading via Aria2 . . .
aria2c.exe --async-dns=false --enable-http-keep-alive=false --conditional-get=true --file-allocation=none -x16 -s16 -c -R -d . -o "%_o%" "%_u%"
if not exist "%_o%" (echo Failed.&goto :doCurl)
goto :doExtract

:doCurl
set _e=0
for %%i in (curl.exe) do @if not "%%~$PATH:i"=="" set _e=1
if %_e%==0 goto :doBits
echo.
echo Downloading via Curl . . .
echo.
curl.exe -q -k -L -R -o "%_o%" "%_u%"
if not exist "%_o%" (echo Failed.&goto :doBits)
goto :doExtract

:doBits
set _e=0
for %%i in (bitsadmin.exe) do @if not "%%~$PATH:i"=="" set _e=1
if %_e%==0 goto :doPS
echo.
echo Downloading via BitsAdmin . . .
call :runBits 1>nul 2>nul
if not exist "%_o%" (echo Failed.&goto :doPS)
goto :doExtract

:doPS
set _e=0
for %%i in (powershell.exe) do @if not "%%~$PATH:i"=="" set _e=1
if %_e%==0 goto :doNone
echo.
echo Downloading via Powershell . . .
set "_psc=powershell -nop -c"
set "0=%~f0" &set "1=!_w!\%_o%" &%_psc% $f=[IO.File]::ReadAllText($env:0) -split ':runps\:.*'; iex ($f[1])
if not exist "%_o%" (echo Failed.&goto :doExit)
goto :doExtract

:doNone
echo.
echo === Error ===
echo One of these tools is required for download:
echo aria2c.exe curl.exe bitsadmin.exe powershell.exe
goto :doExit

:doExtract
echo.
echo Extracting %_o% . . .
if not exist "%_z%" (
echo.
echo Error: dism\7z.exe is not detected.
echo Manually extract W10UI.zip to Updates folder.
goto :doExit
)
if not exist Updates\ mkdir Updates
if exist "Updates\W10UI.ini" move /y "Updates\W10UI.ini" "Updates\W10UI_org.ini" >nul
if exist "Updates\W10UI.cmd" move /y "Updates\W10UI.cmd" "Updates\W10UI_old.cmd" >nul
%_z% x ".\%_o%" -o"Updates" * -r -aoa >nul
if exist "Updates\W10UI.cmd" (
echo.
echo Finished.
if exist "Updates\W10UI_old.cmd" del /f /q "Updates\W10UI_old.cmd" 1>nul 2>nul
if exist "Updates\Remove_Failure_MountDir_TempDir.cmd" del /f /q "Updates\Remove_Failure_MountDir_TempDir.cmd" 1>nul 2>nul
if exist "Updates\W10UI-ReadMe.txt" del /f /q "Updates\W10UI-ReadMe.txt" 1>nul 2>nul
if exist "%_o%" del /f /q "%_o%" 1>nul 2>nul
) else (
echo Failed.
if exist "Updates\W10UI_old.cmd" move /y "Updates\W10UI_old.cmd" "Updates\W10UI.cmd" >nul
if exist "Updates\W10UI_org.ini" move /y "Updates\W10UI_org.ini" "Updates\W10UI.ini" >nul
)

:doExit
echo.
echo Press 9 or q to exit.
choice /c 9Q /n
if errorlevel 1 (exit /b) else (rem.)
exit /b

:runBits
set _j=W10UI%random%
bitsadmin.exe /create %_j%
bitsadmin.exe /transfer %_j% /priority foreground "%_u%" "!_w!\%_o%"
bitsadmin.exe /complete %_j%
exit /b

:runps:
if ($ExecutionContext.SessionState.LanguageMode.value__ -ne 0) {
    $ExecutionContext.SessionState.LanguageMode
    Write-Host "PowerShell is not running in Full Language Mode."
    return
}
try { [System.Net.ServicePointManager]::SecurityProtocol = [Enum]::ToObject([System.Net.SecurityProtocolType], 3072) } catch {}
$ProgressPreference = 'SilentlyContinue'
$psv = (Get-Host).Version.Major
$__o = $env:1
$URLs = @('https://kutt.to/W10UI2', 'https://kutt.to/W10UI')
$errors = @()
foreach ($URL in $URLs) {
    try {
        if ($psv -ge 3) {
            $null = Invoke-WebRequest -Uri $URL -UseBasicParsing -OutFile "$__o"
            $response = $true
        }
        else {
            $null = (New-Object Net.WebClient).DownloadFile($URL, "$__o")
            $response = $true
        }
        break
    }
    catch {
        $errors += $_
    }
}
if (-not $response) {
    foreach ($err in $errors) {
        Write-Host "Error: $($err.Exception.Message)" -ForegroundColor Red
    }
    return
}
:runps:
:: ============
