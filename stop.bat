@echo off
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion

:: ============================================================
::  家庭智能财务管理系统 —— 停止脚本 (Windows)
:: ============================================================

set "PORT_BACKEND=8080"
set "PORT_ADMIN=8848"
set "PORT_PORTAL=5173"

echo.
echo ╔══════════════════════════════════════════════════╗
echo ║                                                  ║
echo ║        家庭智能财务管理系统  停止脚本             ║
echo ║                                                  ║
echo ╚══════════════════════════════════════════════════╝
echo.

set "STOPPED=0"

:: ---------- 1. 停止后端 (端口 8080) ----------
echo [INFO] 正在检查后端 (端口 %PORT_BACKEND%) ...
set "BACKEND_PID="
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":%PORT_BACKEND% " ^| findstr "LISTENING" 2^>nul') do (
    set "BACKEND_PID=%%a"
)
if defined BACKEND_PID (
    if not "!BACKEND_PID!"=="0" (
        echo [后端] 正在停止 PID !BACKEND_PID! ...
        taskkill /PID !BACKEND_PID! /T /F >nul 2>&1
        if not errorlevel 1 (
            echo [后端]   √ 已停止
            set /a "STOPPED+=1"
        ) else (
            echo [后端]   × 停止失败，请手动关闭
        )
    )
) else (
    echo [后端] 未发现运行中的服务
)

:: ---------- 2. 停止管理端 (端口 8848) ----------
echo.
echo [INFO] 正在检查管理端 (端口 %PORT_ADMIN%) ...
set "ADMIN_PID="
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":%PORT_ADMIN% " ^| findstr "LISTENING" 2^>nul') do (
    set "ADMIN_PID=%%a"
)
if defined ADMIN_PID (
    if not "!ADMIN_PID!"=="0" (
        echo [管理端] 正在停止 PID !ADMIN_PID! ...
        taskkill /PID !ADMIN_PID! /T /F >nul 2>&1
        if not errorlevel 1 (
            echo [管理端]   √ 已停止
            set /a "STOPPED+=1"
        ) else (
            echo [管理端]   × 停止失败，请手动关闭
        )
    )
) else (
    echo [管理端] 未发现运行中的服务
)

:: ---------- 3. 停止用户端 (端口 5173) ----------
echo.
echo [INFO] 正在检查用户端 (端口 %PORT_PORTAL%) ...
set "PORTAL_PID="
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":%PORT_PORTAL% " ^| findstr "LISTENING" 2^>nul') do (
    set "PORTAL_PID=%%a"
)
if defined PORTAL_PID (
    if not "!PORTAL_PID!"=="0" (
        echo [用户端] 正在停止 PID !PORTAL_PID! ...
        taskkill /PID !PORTAL_PID! /T /F >nul 2>&1
        if not errorlevel 1 (
            echo [用户端]   √ 已停止
            set /a "STOPPED+=1"
        ) else (
            echo [用户端]   × 停止失败，请手动关闭
        )
    )
) else (
    echo [用户端] 未发现运行中的服务
)

:: ---------- 4. 清理残留 Java 进程 ----------
echo.
echo [INFO] 正在检查残留 Java 进程...
for /f "tokens=2" %%a in ('tasklist /FI "IMAGENAME eq java.exe" /FO LIST 2^>nul ^| findstr "PID:"') do (
    wmic process where "ProcessId=%%a" get CommandLine 2>nul | findstr /i "family-finance" >nul 2>&1
    if not errorlevel 1 (
        echo [INFO] 发现残留 Java 进程 PID %%a，正在清理...
        taskkill /PID %%a /T /F >nul 2>&1
        set /a "STOPPED+=1"
    )
)

:: ---------- 5. 清理 node 残留进程 ----------
for /f "tokens=2" %%a in ('tasklist /FI "IMAGENAME eq node.exe" /FO LIST 2^>nul ^| findstr "PID:"') do (
    wmic process where "ProcessId=%%a" get CommandLine 2>nul | findstr /i "family-finance" >nul 2>&1
    if not errorlevel 1 (
        echo [INFO] 发现残留 Node 进程 PID %%a，正在清理...
        taskkill /PID %%a /T /F >nul 2>&1
        set /a "STOPPED+=1"
    )
)

:: ---------- 完成 ----------
echo.
if !STOPPED! GTR 0 (
    echo [INFO] 所有服务已停止
) else (
    echo [INFO] 没有发现正在运行的服务
)

:: 清理 PID 文件
set "PID_DIR=%~dp0.pids"
if exist "%PID_DIR%" (
    del /q "%PID_DIR%\*.pid" 2>nul
)

echo.
pause
