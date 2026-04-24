@echo off
setlocal
if exist "%PROGRAMFILES%\gradle\gradle.bat" (
  call "%PROGRAMFILES%\gradle\gradle.bat" %*
) else (
  echo Gradle is not installed. Please install Gradle or run this project with a local Gradle wrapper.
  exit /b 1
)
endlocal
@echo on
