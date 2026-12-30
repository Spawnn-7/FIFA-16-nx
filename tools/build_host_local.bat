@echo off
call "%~dp0pc_env.bat" || exit /b 1
set "SDK_SRC=%~dp0..\sdk"
set "SDK_OUT=%~dp0..\sdk\out\win-amd64"
if not exist "%SDK_OUT%\build.ninja" (
  cmake -S "%SDK_SRC%" -B "%SDK_OUT%" -G Ninja -DCMAKE_BUILD_TYPE=Release %REX_CMAKE_COMPILERS% || exit /b 1
)
cmake --build "%SDK_OUT%" --target rexglue -j 2 || exit /b 1
