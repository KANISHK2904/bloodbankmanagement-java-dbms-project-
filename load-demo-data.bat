@echo off
REM ================================================================
REM RAKTHORA – Load Demo Data
REM Compiles DemoDataLoader and inserts fictional demo records into
REM the bloodbank database. Safe to run multiple times (idempotent).
REM ================================================================

setlocal EnableDelayedExpansion

echo [RAKTHORA] Checking JDK...
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Java not found. Install JDK 17+ and add it to PATH.
    pause & exit /b 1
)

REM ---- Resolve lib jar ----
set "CONNECTOR="
for %%f in (lib\*.jar) do set "CONNECTOR=%%f"
if not defined CONNECTOR (
    echo ERROR: No jar found in lib\
    echo Please download mysql-connector-j-x.x.x.jar and place it in lib\
    pause & exit /b 1
)
echo [RAKTHORA] Using connector: %CONNECTOR%

REM ---- Compile only DemoDataLoader (reuse already-compiled main classes) ----
echo [RAKTHORA] Compiling DemoDataLoader...
if not exist out mkdir out

javac -cp "%CONNECTOR%;out" -d out src\tools\DemoDataLoader.java

if %errorlevel% neq 0 (
    echo ERROR: Compilation failed.
    echo Tip: make sure the main app was compiled first with run.bat
    echo      (DemoDataLoader reuses db.DatabaseConnection from out\)
    pause & exit /b 1
)
echo [RAKTHORA] Compilation successful.

REM ---- Run ----
echo [RAKTHORA] Loading demo data...
echo.
java -cp "out;%CONNECTOR%" tools.DemoDataLoader

endlocal
