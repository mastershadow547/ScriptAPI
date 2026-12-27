@echo off
setlocal

pushd "%~dp0"
if errorlevel 1 (
    echo Failed to switch to the ScriptAPI project directory.
    exit /b 1
)

set "DARKLUA_EXE=%CD%\tools\darklua.exe"
if not exist "%DARKLUA_EXE%" (
    echo Darklua executable not found: "%DARKLUA_EXE%"
    set "BUILD_EXIT_CODE=1"
    goto :build_failed
)

set "STYLUA_EXE=%CD%\tools\stylua.exe"
if not exist "%STYLUA_EXE%" (
    echo StyLua executable not found: "%STYLUA_EXE%"
    set "BUILD_EXIT_CODE=1"
    goto :build_failed
)

if not exist "dist" mkdir "dist"
if errorlevel 1 (
    echo Failed to create the dist directory.
    set "BUILD_EXIT_CODE=1"
    goto :build_failed
)

"%DARKLUA_EXE%" process "src\init.luau" "dist\ScriptAPI.lua"
set "BUILD_EXIT_CODE=%ERRORLEVEL%"
if not "%BUILD_EXIT_CODE%"=="0" goto :build_failed

"%STYLUA_EXE%" --syntax Luau --verify "dist\ScriptAPI.lua"
set "BUILD_EXIT_CODE=%ERRORLEVEL%"
if not "%BUILD_EXIT_CODE%"=="0" goto :build_failed

echo ScriptAPI successfully bundled and formatted to dist/ScriptAPI.lua
popd
endlocal
exit /b 0

:build_failed
if not defined BUILD_EXIT_CODE set "BUILD_EXIT_CODE=1"
echo ScriptAPI build failed with exit code %BUILD_EXIT_CODE%.
popd
endlocal & exit /b %BUILD_EXIT_CODE%
