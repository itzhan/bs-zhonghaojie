@echo off
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion

:: ============================================================
::  家庭智能财务管理系统 —— 一键启动脚本 (Windows)
:: ============================================================

set "PROJECT_DIR=%~dp0"
set "BACKEND_DIR=%PROJECT_DIR%family-finance-backend"
set "ADMIN_DIR=%PROJECT_DIR%family-finance-admin"
set "PORTAL_DIR=%PROJECT_DIR%family-finance-portal"
set "SQL_DIR=%PROJECT_DIR%sql"
set "PID_DIR=%PROJECT_DIR%.pids"
set "LOG_DIR=%PROJECT_DIR%.logs"

set "DB_HOST=localhost"
set "DB_PORT=3306"
set "DB_USER=root"
set "DB_PASS=ab123168"
set "DB_NAME=family_finance"

set "PORT_BACKEND=8080"
set "PORT_ADMIN=8848"
set "PORT_PORTAL=5173"

if not exist "%PID_DIR%" mkdir "%PID_DIR%"
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

:: ---------- Banner ----------
echo.
echo ╔══════════════════════════════════════════════════╗
echo ║                                                  ║
echo ║        家庭智能财务管理系统  启动脚本             ║
echo ║                                                  ║
echo ╚══════════════════════════════════════════════════╝
echo.

:: ---------- 1. 环境检查 & 自动安装 ----------
echo [INFO] 正在检查运行环境...
echo.

:: 1.0 检查 Chocolatey 是否安装
where choco >nul 2>&1
if errorlevel 1 (
    echo [WARN] 未检测到 Chocolatey，正在自动安装...
    @powershell -NoProfile -ExecutionPolicy Bypass -Command "Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))"
    :: 刷新环境变量
    set "PATH=%ALLUSERSPROFILE%\chocolatey\bin;%PATH%"
    where choco >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] Chocolatey 安装失败，请手动安装后重试
        goto :fail
    )
    echo   √ Chocolatey 已自动安装
) else (
    echo   √ Chocolatey 已安装
)

:: 1.1 检查 Java
where java >nul 2>&1
if errorlevel 1 (
    echo [WARN] java 未安装，正在通过 choco 安装 Temurin 17 ...
    choco install temurin17 -y
    call refreshenv
    where java >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] java 安装失败，请手动安装 JDK 17
        goto :fail
    )
    echo   √ java 已自动安装
) else (
    echo   √ java 已安装
)

:: 1.2 检查 Maven
where mvn >nul 2>&1
if errorlevel 1 (
    echo [WARN] mvn 未安装，正在通过 choco 安装 Maven ...
    choco install maven -y
    call refreshenv
    where mvn >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] mvn 安装失败，请手动安装 Maven
        goto :fail
    )
    echo   √ mvn 已自动安装
) else (
    echo   √ mvn 已安装
)

:: 1.3 检查 Node.js
where node >nul 2>&1
if errorlevel 1 (
    echo [WARN] node 未安装，正在通过 choco 安装 Node.js LTS ...
    choco install nodejs-lts -y
    call refreshenv
    where node >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] node 安装失败，请手动安装 Node.js
        goto :fail
    )
    echo   √ node 已自动安装
) else (
    echo   √ node 已安装
)

:: 1.4 检查 pnpm
where pnpm >nul 2>&1
if errorlevel 1 (
    echo [WARN] pnpm 未安装，正在通过 choco 安装 pnpm ...
    choco install pnpm -y
    call refreshenv
    where pnpm >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] pnpm 安装失败，请手动安装 pnpm
        goto :fail
    )
    echo   √ pnpm 已自动安装
) else (
    echo   √ pnpm 已安装
)

:: 1.5 检查 MySQL
where mysql >nul 2>&1
if errorlevel 1 (
    echo [WARN] mysql 未安装，正在通过 choco 安装 MySQL ...
    choco install mysql -y
    call refreshenv
    where mysql >nul 2>&1
    if errorlevel 1 (
        echo [ERROR] mysql 安装失败，请手动安装 MySQL
        goto :fail
    )
    echo   √ mysql 已自动安装
) else (
    echo   √ mysql 已安装
)

:: ---------- 2. MySQL 服务检查 ----------
echo.
echo [INFO] 正在检查 MySQL 服务...

mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% -e "SELECT 1" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] 无法连接 MySQL，请确保 MySQL 服务已启动
    echo         尝试: net start mysql
    goto :fail
)
echo   √ MySQL 服务正在运行

:: ---------- 3. 数据库初始化 ----------
echo.
echo [INFO] 正在检查数据库...

set "DB_CHECK="
for /f "tokens=*" %%i in ('mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% --skip-column-names -e "SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME='%DB_NAME%'" 2^>nul') do (
    set "DB_CHECK=%%i"
)

if "!DB_CHECK!"=="" (
    echo [WARN] 数据库 %DB_NAME% 不存在，正在初始化...

    if not exist "%SQL_DIR%\init.sql" (
        echo [ERROR] 找不到 %SQL_DIR%\init.sql
        goto :fail
    )

    echo   → 导入 init.sql ...
    mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% --default-character-set=utf8mb4 < "%SQL_DIR%\init.sql"
    if errorlevel 1 (
        echo [ERROR] init.sql 导入失败
        goto :fail
    )

    if exist "%SQL_DIR%\data.sql" (
        echo   → 导入 data.sql ...
        mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% --default-character-set=utf8mb4 %DB_NAME% < "%SQL_DIR%\data.sql"
        if errorlevel 1 (
            echo [ERROR] data.sql 导入失败
            goto :fail
        )
    )
    echo   √ 数据库初始化完成
) else (
    echo   √ 数据库 %DB_NAME% 已存在
)

:: ---------- 4. 端口检查 (占用则自动强制释放) ----------
echo.
echo [INFO] 正在检查端口...

call :kill_port %PORT_BACKEND% "后端"
call :kill_port %PORT_ADMIN%   "管理端"
call :kill_port %PORT_PORTAL%  "用户端"

echo   √ 端口 %PORT_BACKEND%, %PORT_ADMIN%, %PORT_PORTAL% 可用
goto :after_kill_port

:kill_port
set "KP_PORT=%~1"
set "KP_NAME=%~2"
set "KP_PID="
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":%KP_PORT% " ^| findstr "LISTENING" 2^>nul') do (
    set "KP_PID=%%a"
)
if defined KP_PID (
    if not "!KP_PID!"=="0" (
        echo [WARN] 端口 %KP_PORT% ^(%KP_NAME%^) 被占用，正在自动释放 PID !KP_PID! ...
        taskkill /PID !KP_PID! /T /F >nul 2>&1
        timeout /t 1 /nobreak >nul
        echo   √ 端口 %KP_PORT% 已释放
    )
)
goto :eof

:after_kill_port

:: ---------- 5. 依赖安装 ----------
echo.
echo [INFO] 正在检查项目依赖...

if not exist "%BACKEND_DIR%\target\classes" (
    echo [后端] 首次运行，正在编译后端项目 (mvn compile) ...
    cd /d "%BACKEND_DIR%"
    call mvn compile -q -DskipTests
    if errorlevel 1 (
        echo [ERROR] 后端编译失败
        goto :fail
    )
    echo [后端]   √ 编译完成
) else (
    echo [后端]   √ 已编译
)

if not exist "%ADMIN_DIR%\node_modules" (
    echo [管理端] 首次运行，正在安装依赖 (pnpm install) ...
    cd /d "%ADMIN_DIR%"
    call pnpm install
    if errorlevel 1 (
        echo [ERROR] 管理端依赖安装失败
        goto :fail
    )
    echo [管理端]   √ 依赖安装完成
) else (
    echo [管理端]   √ 依赖已安装
)

if not exist "%PORTAL_DIR%\node_modules" (
    echo [用户端] 首次运行，正在安装依赖 (pnpm install) ...
    cd /d "%PORTAL_DIR%"
    call pnpm install
    if errorlevel 1 (
        echo [ERROR] 用户端依赖安装失败
        goto :fail
    )
    echo [用户端]   √ 依赖安装完成
) else (
    echo [用户端]   √ 依赖已安装
)

:: ---------- 6. 启动服务 ----------
echo.
echo [INFO] 正在启动所有服务...
echo.

:: 6.1 启动后端 (新窗口)
echo [后端] 正在启动 Spring Boot 后端 (端口 %PORT_BACKEND%) ...
start "[后端] 家庭智能财务管理系统 - Spring Boot" /D "%BACKEND_DIR%" cmd /c "title [后端] Spring Boot && color 0B && mvn spring-boot:run -DskipTests 2>&1 | tee "%LOG_DIR%\backend.log" & pause"

:: 6.2 启动管理端 (新窗口)
echo [管理端] 正在启动管理端 (端口 %PORT_ADMIN%) ...
start "[管理端] 家庭智能财务管理系统 - Admin" /D "%ADMIN_DIR%" cmd /c "title [管理端] Soybean Admin && color 0D && pnpm dev 2>&1 | tee "%LOG_DIR%\admin.log" & pause"

:: 6.3 启动用户端 (新窗口)
echo [用户端] 正在启动用户端 (端口 %PORT_PORTAL%) ...
start "[用户端] 家庭智能财务管理系统 - Portal" /D "%PORTAL_DIR%" cmd /c "title [用户端] Vue Portal && color 09 && pnpm dev 2>&1 | tee "%LOG_DIR%\portal.log" & pause"

:: ---------- 7. 等待服务就绪 ----------
echo.
echo [INFO] 等待服务启动中...
echo [INFO] 前端一般 10-20 秒，后端一般 30-90 秒
echo.

:: 等待用户端
set /a "WAIT_COUNT=0"
:wait_portal
netstat -ano | findstr ":%PORT_PORTAL% " | findstr "LISTENING" >nul 2>&1
if errorlevel 1 (
    set /a "WAIT_COUNT+=2"
    if !WAIT_COUNT! GEQ 60 (
        echo [WARN] 用户端启动超时，请检查窗口
        goto :wait_admin_start
    )
    timeout /t 2 /nobreak >nul
    goto :wait_portal
)
echo [用户端]   √ 已就绪

:wait_admin_start
set /a "WAIT_COUNT=0"
:wait_admin
netstat -ano | findstr ":%PORT_ADMIN% " | findstr "LISTENING" >nul 2>&1
if errorlevel 1 (
    set /a "WAIT_COUNT+=2"
    if !WAIT_COUNT! GEQ 60 (
        echo [WARN] 管理端启动超时，请检查窗口
        goto :wait_backend_start
    )
    timeout /t 2 /nobreak >nul
    goto :wait_admin
)
echo [管理端]   √ 已就绪

:wait_backend_start
set /a "WAIT_COUNT=0"
:wait_backend
netstat -ano | findstr ":%PORT_BACKEND% " | findstr "LISTENING" >nul 2>&1
if errorlevel 1 (
    set /a "WAIT_COUNT+=2"
    if !WAIT_COUNT! GEQ 120 (
        echo [WARN] 后端启动超时，请检查窗口日志
        goto :show_info
    )
    timeout /t 2 /nobreak >nul
    goto :wait_backend
)
echo [后端]   √ 已就绪

:: ---------- 8. 打印访问信息 ----------
:show_info
echo.
echo ╔══════════════════════════════════════════════════╗
echo ║         所有服务已成功启动!                      ║
echo ╠══════════════════════════════════════════════════╣
echo ║                                                  ║
echo ║  后端 API   http://localhost:%PORT_BACKEND%/api        ║
echo ║  管理后台   http://localhost:%PORT_ADMIN%            ║
echo ║  用户门户   http://localhost:%PORT_PORTAL%            ║
echo ║                                                  ║
echo ╠══════════════════════════════════════════════════╣
echo ║  测试账号:                                      ║
echo ║    管理员    admin / 123456                       ║
echo ║    普通用户  zhj / 123456 (钟浩杰)                ║
echo ║    普通用户  wangfang / 123456 (王芳)             ║
echo ║                                                  ║
echo ╠══════════════════════════════════════════════════╣
echo ║  关闭服务请运行 stop.bat 或关闭各服务窗口         ║
echo ╚══════════════════════════════════════════════════╝
echo.

goto :done

:fail
echo.
echo [ERROR] 启动失败，请根据以上提示修复问题后重试
exit /b 1

:done
pause
