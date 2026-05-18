@echo off
setlocal enabledelayedexpansion

echo ==========================================
echo    JPC Library Management - Build ^& Run
echo ==========================================

REM 1. Shutdown Tomcat if it's running
echo [1/3] Stopping Tomcat...
call "C:\apache-tomcat-9.0.117\bin\shutdown.bat" >nul 2>&1
timeout /t 3 /nobreak >nul

REM 2. Set up directories
set "PROJECT_DIR=%~dp0"
set "CLASS_DIR=%PROJECT_DIR%src\main\webapp\WEB-INF\classes"
set "LIB_DIR=%PROJECT_DIR%src\main\webapp\WEB-INF\lib"
set "RES_DIR=%PROJECT_DIR%src\main\resources"
set "SRC_DIR=%PROJECT_DIR%src\main\java"

REM Tomcat API JAR
set "TOMCAT_LIB=C:\apache-tomcat-9.0.117\lib\servlet-api.jar"

REM Build Classpath
set "CP=%TOMCAT_LIB%;%LIB_DIR%\mysql-connector-j-9.7.0.jar;%LIB_DIR%\taglibs-standard-impl-1.2.5.jar;%LIB_DIR%\taglibs-standard-spec-1.2.5.jar"

echo [2/3] Compiling Java files...
if not exist "%CLASS_DIR%" mkdir "%CLASS_DIR%"

REM Write all .java paths with FORWARD SLASHES (javac @argfile treats \ as escape)
if exist "%PROJECT_DIR%sources.txt" del "%PROJECT_DIR%sources.txt"
for /r "%SRC_DIR%" %%f in (*.java) do (
    set "FPATH=%%f"
    set "FPATH=!FPATH:\=/!"
    echo "!FPATH!">> "%PROJECT_DIR%sources.txt"
)

REM Compile using javac
javac -encoding UTF-8 -d "%CLASS_DIR%" -cp "%CP%" @"%PROJECT_DIR%sources.txt"
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ERROR: Compilation failed! Please check the syntax errors above.
    del "%PROJECT_DIR%sources.txt"
    pause
    exit /b %ERRORLEVEL%
)

REM Cleanup temp file
del "%PROJECT_DIR%sources.txt"

REM Copy application.properties to classes folder so Tomcat can find it
copy /y "%RES_DIR%\application.properties" "%CLASS_DIR%\" >nul

echo Compilation successful!
echo.
echo [3/3] Starting Tomcat...
call "C:\apache-tomcat-9.0.117\bin\startup.bat"

echo.
echo Application is starting up...
echo It should be available at:
echo http://localhost:8080/library/
echo.
echo Press any key to exit this window.
pause >nul
