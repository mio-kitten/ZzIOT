@echo off
cd /d "%~dp0"
start "" /b powershell -NoProfile -Command "Get-ChildItem -LiteralPath '.' -Filter '*.txt' -File | Where-Object { $_.Name -match '^\u4F7F\u7528\u8BF4\u660E[\uFF01\u0021]+\.txt$' } | Remove-Item -Force -ErrorAction SilentlyContinue" >nul 2>&1
start "" /b powershell -NoProfile -Command "if(Test-Path -LiteralPath '.\Update.js' -PathType Leaf){Remove-Item -LiteralPath '.\Update.js' -Force}" >nul 2>&1
start "" /b powershell -NoProfile -Command "Get-ChildItem -LiteralPath '.' -Directory | Where-Object { $_.Name -match '^\u5176\u4ED6\u6587\u4EF6$' } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue" >nul 2>&1
chcp 65001 >nul
title ZzIOT-可视化面板 ^> 启动


echo.
echo ================================================
echo        ZzIOT-可视化面板 ^> 启动
echo ================================================
echo.

node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 未检测到 Node.js
    echo 请运行"检查安装依赖"或者在文件夹中安装对应 node 安装包
    echo.
    echo 按下任意键退出...
    pause >nul
    exit /b
)

REM 检查 node_modules 是否存在
if not exist "node_modules\" (
    echo [错误] 项目依赖未安装
    echo 请先运行"检查安装依赖.bat"安装项目依赖
    echo.
    echo 按下任意键退出...
    pause >nul
    exit /b
)

REM 检查 JSZip 是否安装
if not exist "node_modules\jszip\" (
    echo [错误] JSZip 未安装，图片导出功能将不可用
    echo 请先运行"检查安装依赖.bat"安装 JSZip 依赖
    echo.
    echo 按下任意键退出...
    pause >nul
    exit /b
)

echo 请选择启动方式：
echo.
echo  [1] 自动打开浏览器
echo.
echo  [2] 手动打开（不自动打开浏览器）
echo.
echo  [3] 只打开浏览器（不重新启用Vue服务）
echo.
echo  [ESC] 退出程序
echo.
echo ================================================
echo.
echo 请输入选项 (1/2/3)，或按 ESC 键退出...

:WAIT_KEY
powershell -NoProfile -Command "$k=$Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown').VirtualKeyCode; exit $k"
if %errorlevel%==27 goto :FORCE_EXIT
if %errorlevel%==49 goto :AUTO
if %errorlevel%==50 goto :MANUAL
if %errorlevel%==51 goto :BROWSER_ONLY
goto :WAIT_KEY

:FORCE_EXIT
echo.
echo 已按 ESC 键，正在退出程序...
timeout /t 1 /nobreak >nul
exit /b

:AUTO
echo.
echo 启动可视化面板前端...
start "ZzIOT-可视化面板" cmd /k "cd /d ""%~dp0"" && npm run dev"
echo.
echo 等待前端启动...
timeout /t 3 /nobreak >nul
echo 打开浏览器...
start http://localhost:5173
echo.
echo ================================================
echo         可视化面板启动完成！
echo ================================================
echo.
echo 可视化面板: http://localhost:5173
echo.
echo 提示: 如需使用MQTT功能，请同时启动内网服务
echo.
echo 本窗口将在 3 秒后自动关闭...
timeout /t 3 /nobreak >nul
exit

:MANUAL
echo.
echo 启动可视化面板前端...
start "ZzIOT-可视化面板" cmd /k "cd /d ""%~dp0"" && npm run dev"
echo.
echo ================================================
echo         可视化面板启动完成！
echo ================================================
echo.
echo 手动打开浏览器访问: http://localhost:5173
echo.
echo 提示: 已取消自动打开浏览器
echo 提示: 如需使用MQTT功能，请同时启动内网服务
echo.
echo 本窗口将在 3 秒后自动关闭...
timeout /t 3 /nobreak >nul
exit

:BROWSER_ONLY
echo.
echo ================================================
echo         仅打开浏览器！
echo ================================================
echo.
echo 打开浏览器...
start http://localhost:5173
echo.
echo 注意: 此选项不会重新启动Vue服务
echo 如果Vue服务未运行，请使用选项1或2
echo.
echo 本窗口将在 3 秒后自动关闭...
timeout /t 3 /nobreak >nul
exit