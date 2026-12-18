@echo off
chcp 65001 >nul
title BRAVO SQL Studio
cd /d "%~dp0"

echo ===================
echo   BRAVO SQL STUDIO
echo ===================

rem --- 1. Node.js 22.13 tro len (may chu dung node:sqlite va tuy chon --env-file-if-exists) ---
where node >nul 2>&1
if errorlevel 1 (
    echo [LOI] Chua cai dat Node.js. Vui long cai Node.js 22.13 tro len ^(ban LTS^) roi chay lai.
    pause
    exit /b 1
)
node -e "const [a,b]=process.versions.node.split('.').map(Number);process.exit(a>22||(a===22&&b>=13)?0:1)"
if errorlevel 1 (
    echo [LOI] Node.js hien tai qua cu. Can Node.js 22.13 tro len, hay cai ban LTS moi nhat roi chay lai.
    pause
    exit /b 1
)

rem --- 2. Tep cau hinh .env (mac dinh chay bang CSDL SQLite co san, khong can SQL Server) ---
if not exist ".env" (
    if exist ".env.example" (
        copy ".env.example" ".env" >nul
        echo [*] Da tao tep .env tu .env.example.
    )
)

rem --- 3. Thu vien Node.js ---
if not exist "node_modules" (
    echo [*] Phat hien lan chay dau tien - dang cai dat thu vien ^(npm install^)...
    call npm install
    if errorlevel 1 (
        echo [LOI] Cai dat thu vien that bai. Kiem tra ket noi mang roi thu lai.
        pause
        exit /b 1
    )
)

rem --- 4. Thu vien Python cho dich vu RAG (tim Python cung thu tu voi may chu: PYTHON_EXECUTABLE, py -3, python) ---
if not defined PYTHON_EXECUTABLE if exist ".env" for /f "usebackq tokens=1,* delims==" %%a in (".env") do if /i "%%a"=="PYTHON_EXECUTABLE" set "PYTHON_EXECUTABLE=%%~b"
set "PYRUN="
if defined PYTHON_EXECUTABLE set PYRUN="%PYTHON_EXECUTABLE%"
if not defined PYRUN (
    where py >nul 2>&1
    if not errorlevel 1 set "PYRUN=py -3"
)
if not defined PYRUN (
    where python >nul 2>&1
    if not errorlevel 1 set "PYRUN=python"
)
if not defined PYRUN (
    echo [CANH BAO] Chua tim thay Python 3: dich vu RAG ^(ChromaDB/FAISS^) se khong chay. Hay cai Python 3.10 tro len roi chay lai.
) else (
    %PYRUN% -c "import importlib.util as u,sys;sys.exit(0 if all(u.find_spec(m) for m in ('chromadb','faiss','fastapi','uvicorn','pydantic','numpy','pyodbc')) else 1)" >nul 2>&1
    if errorlevel 1 (
        echo [*] Dang cai dat thu vien Python cho dich vu RAG ^(pip install^)...
        %PYRUN% -m pip install -r rag_service\requirements.txt
        if errorlevel 1 echo [CANH BAO] Cai thu vien Python that bai: dich vu RAG co the khong chay. Xem muc "Cai dat va chay" trong README.md.
    )
)

echo.
echo [*] Dang khoi chay he thong:
echo     - Backend Server : http://localhost:5000
echo     - Frontend Studio: http://localhost:5173
echo.

call npm run dev
if errorlevel 1 (
    echo.
    echo [LOI] Ung dung dung dot ngot. Neu dang mo san o cua so khac, hay tat cua so cu truoc.
    pause
)
