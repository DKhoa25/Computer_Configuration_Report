@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

rem ===== AUTO-ELEVATE TO ADMIN =====
net session >nul 2>&1
if errorlevel 1 (
    echo Requesting Administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
rem ==================================

title  Computer Configuration

set "SCRIPT_DIR=%~dp0"
set "LOGFILE=%SCRIPT_DIR%ComputerReport.log"

set "DESKTOP="
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v Desktop 2^>nul ^| findstr /i "Desktop"') do set "DESKTOP=%%b"
if not defined DESKTOP set "DESKTOP=%USERPROFILE%\Desktop"
call set "DESKTOP=%DESKTOP%"

echo ================================================================
echo  Target Desktop: %DESKTOP%
echo ================================================================
echo.

if not exist "%SCRIPT_DIR%report.ps1" (
    echo [ERROR] report.ps1 not found.
    pause
    exit /b 1
)

net session >nul 2>&1
if errorlevel 1 (
    echo [WARNING] No Admin rights - WiFi password will NOT be retrieved.
    timeout /t 3 >nul
)

echo Collecting data and generating report...
echo.

powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command ^
  "$m='#PS_'+'START'; $t=Get-Content -LiteralPath '%~f0' -Raw -Encoding UTF8; Invoke-Expression $t.Substring($t.LastIndexOf($m)+$m.Length)" >>"%LOGFILE%" 2>&1

echo.
echo Finished. Check log: %LOGFILE%
echo.
echo Cleaning up source files...

rem ===== SELF-DELETE: xoa infor.bat + report.ps1 + log =====
set "KILLER=%TEMP%\__cleanup_%RANDOM%_%RANDOM%.ps1"

> "%KILLER%" echo Start-Sleep -Milliseconds 800
>>"%KILLER%" echo $paths = @(
>>"%KILLER%" echo   '%~f0',
>>"%KILLER%" echo   '%~dp0report.ps1',
>>"%KILLER%" echo   '%LOGFILE%'
>>"%KILLER%" echo ^)
>>"%KILLER%" echo foreach ($p in $paths) {
>>"%KILLER%" echo   if (Test-Path -LiteralPath $p) {
>>"%KILLER%" echo     try { Remove-Item -LiteralPath $p -Force -ErrorAction Stop } catch {}
>>"%KILLER%" echo   }
>>"%KILLER%" echo }
>>"%KILLER%" echo Remove-Item -LiteralPath $PSCommandPath -Force -ErrorAction SilentlyContinue

start "" /min powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%KILLER%"
exit /b

#PS_START
$ErrorActionPreference = 'Stop'
$scriptDir = $env:SCRIPT_DIR
if (-not $scriptDir) { $scriptDir = (Get-Location).Path }


function Write-Log($msg) {
    $ts = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    Write-Output "[$ts] $msg"
}

Write-Log "=== START ==="
Write-Log "Computer: $env:COMPUTERNAME | User: $env:USERNAME"

# ================= HTML REPORT =================
$desktop = [Environment]::GetFolderPath('Desktop')
if (-not $desktop) { $desktop = Join-Path $env:USERPROFILE 'Desktop' }

$htmlFile = $null
$htmlPath = $null

$beforeRun = Get-Date

try {
    $ps1 = Join-Path $scriptDir 'report.ps1'
    if (Test-Path -LiteralPath $ps1) {
        Write-Log "Running report.ps1 ..."
        $output = & $ps1 -OutputDir $desktop
        Write-Log "report.ps1 output: $output"

        $match = $output | Select-String -Pattern 'HTML report created:\s*(.+\.html)' | Select-Object -First 1
        if ($match -and $match.Matches.Count -gt 0) {
            $htmlPath = $match.Matches[0].Groups[1].Value.Trim()
            Write-Log "Parsed HTML path from output: $htmlPath"
        }

        if (-not $htmlPath -or -not (Test-Path -LiteralPath $htmlPath)) {
            Write-Log "Fallback: searching for HTML newer than $beforeRun"
            $htmlFile = Get-ChildItem -LiteralPath $desktop -Filter '*.html' -ErrorAction SilentlyContinue |
                        Where-Object { $_.LastWriteTime -gt $beforeRun } |
                        Sort-Object LastWriteTime -Descending |
                        Select-Object -First 1
            if ($htmlFile) {
                $htmlPath = $htmlFile.FullName
                Write-Log "Fallback found: $htmlPath"
            }
        }

        if (-not $htmlPath -or -not (Test-Path -LiteralPath $htmlPath)) {
            $htmlFile = Get-ChildItem -LiteralPath $desktop -Filter '*.html' -ErrorAction SilentlyContinue |
                        Sort-Object LastWriteTime -Descending |
                        Select-Object -First 1
            if ($htmlFile) {
                $htmlPath = $htmlFile.FullName
                Write-Log "Last resort found: $htmlPath"
            }
        }

        if ($htmlPath -and (Test-Path -LiteralPath $htmlPath)) {
            $htmlFile = Get-Item -LiteralPath $htmlPath
            Write-Log "Final HTML file: $($htmlFile.FullName) ($([math]::Round($htmlFile.Length/1KB,1)) KB)"
        } else {
            Write-Log "ERROR: No HTML file could be located after report.ps1 run"
        }
    } else {
        Write-Log "report.ps1 not found"
    }
} catch {
    Write-Log "Error running report.ps1: $($_.Exception.Message)"
}

Write-Log "=== END ==="