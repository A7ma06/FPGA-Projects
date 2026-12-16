@echo off
setlocal
pushd "%~dp0"
where vivado >nul 2>&1 || (echo Start this from the Vivado command prompt. & popd & exit /b 1)
call vivado -mode batch -source scripts/build.tcl
if errorlevel 1 goto failed
call vivado -mode batch -source scripts/program.tcl
if errorlevel 1 goto failed
echo Press BTNL. When all eight LEDs light up, press BTNC.
popd
exit /b 0
:failed
echo Check the Vivado output above.
popd
exit /b 1
