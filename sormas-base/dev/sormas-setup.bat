@echo off
setlocal enabledelayedexpansion
echo ============================
echo  SORMAS Windows Setup Script
echo ============================

rem === 0. Default settings ===
rem set "MVN_BIN=..\mvnw.cmd"
set "BUILD_SKIP_TESTS=true"
set "COLLECT_ROOT_PATH=..\..\deploy"
set "COLLECT_APPS_PATH=%COLLECT_ROOT_PATH%\apps"

rem === 1. Read user settings from dev.env ===
if exist "..\dev.env" (
    echo Loading settings from dev.env...
    for /f "usebackq tokens=1,* delims==" %%A in ("..\dev.env") do (
        set "%%A=%%~B"
    )
)

rem === 2. Clean up extra quotes if user quoted values in dev.env ===
for %%V in (JAVA_HOME GLASSFISH_DOMAIN_ROOT MVN_BIN) do (
    call set "val=%%%V%%"
    if defined val (
        set "val=!val:"=!"
        set "%%V=!val!"
    )
)

rem === 3. Derived settings ===
set "DEPLOY_SERVERLIBS_PATH=%GLASSFISH_DOMAIN_ROOT%\lib"
set "COLLECT_SERVERLIBS_PATH=..\deploy\serverlibs"

rem === 4. Print toolchain info ===
echo.
echo Java: %JAVA_HOME%
echo Maven: %MVN_BIN%
echo GlassFish: %GLASSFISH_DOMAIN_ROOT%
echo.

rem === 5. Build project ===
echo =========================================
echo Building SORMAS (skipping tests = %BUILD_SKIP_TESTS%)...
echo =========================================
call "%MVN_BIN%" -f "..\pom.xml" -Dmaven.test.skip=%BUILD_SKIP_TESTS% %MVN_OPTIONS% %PROFILES% clean install
if errorlevel 1 (
    echo [ERROR] Build failed!
    exit /b 1
)
echo [OK] Build successful.
echo.

rem === 6. Collect serverlibs ===
echo =========================================
echo Collecting server libraries...
echo =========================================
if exist "..\%COLLECT_SERVERLIBS_PATH%\*.jar" del /q "..\%COLLECT_SERVERLIBS_PATH%\*.jar"

call "%MVN_BIN%" -f "..\..\sormas-serverlibs\pom.xml" -DincludeScope=compile -DoutputDirectory="%COLLECT_SERVERLIBS_PATH%" %MVN_OPTIONS% dependency:copy-dependencies
if errorlevel 1 (
    echo [ERROR] Failed to collect server libraries!
    exit /b 1
)
echo [OK] Server libraries collected.
echo.

rem === 7. Deploy serverlibs ===
echo =========================================
echo Deploying server libraries to GlassFish...
echo Target path: %DEPLOY_SERVERLIBS_PATH%
echo =========================================

if not exist "%DEPLOY_SERVERLIBS_PATH%" (
    echo [ERROR] Path %DEPLOY_SERVERLIBS_PATH% does not exist!
    exit /b 1
)

del /q "%DEPLOY_SERVERLIBS_PATH%\*.jar" >nul 2>&1
xcopy /y "..\%COLLECT_SERVERLIBS_PATH%\*.jar" "%DEPLOY_SERVERLIBS_PATH%\" >nul
if errorlevel 1 (
    echo [ERROR] Copy failed!
    exit /b 1
)
echo [OK] Server libraries deployed.
echo.

echo =========================================
echo ✅  SORMAS setup completed successfully!
echo =========================================

endlocal
exit /b 0
