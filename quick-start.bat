@echo off
REM Windows 一键启动脚本

echo.
echo ================================================================
echo   医疗知识图谱 - 一键启动脚本 (Windows)
echo ================================================================
echo.
echo 此脚本将自动完成所有设置和启动流程
echo.
echo 必要条件：
echo   1. 已安装 Docker Desktop
echo   2. 已安装 Python 3.7+
echo   3. 已启动 Docker Desktop 应用
echo.
pause

REM 检查 Docker
echo.
echo [*] 检查 Docker...
docker --version >nul 2>&1
if errorlevel 1 (
    echo [X] Docker 未安装或未启动
    echo 请先安装 Docker Desktop: https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)
echo [OK] Docker 已就绪

REM 检查 Python
echo.
echo [*] 检查 Python...
python --version >nul 2>&1
if errorlevel 1 (
    python3 --version >nul 2>&1
    if errorlevel 1 (
        echo [X] Python 未安装
        pause
        exit /b 1
    )
)
echo [OK] Python 已就绪

REM 安装依赖
echo.
echo [*] 安装 Python 依赖...
pip install -r requirements.txt
if errorlevel 1 (
    echo [X] 安装依赖失败
    pause
    exit /b 1
)
echo [OK] Python 依赖已安装

REM 创建数据目录
echo.
echo [*] 创建数据目录...
if not exist "data\mongodb" mkdir data\mongodb
if not exist "data\neo4j" mkdir data\neo4j
echo [OK] 数据目录已创建

REM 启动 MongoDB
echo.
echo [*] 启动 MongoDB...
docker run -d --name medicalkg-mongodb -p 27017:27017 -v "%cd%\data\mongodb":/data/db mongo:latest >nul 2>&1
echo [OK] MongoDB 启动中...

REM 启动 Neo4j
echo.
echo [*] 启动 Neo4j...
docker run -d --name medicalkg-neo4j -p 7474:7474 -p 7687:7687 -v "%cd%\data\neo4j":/data -e NEO4J_AUTH=neo4j/neo4jpass123 neo4j:3.5 >nul 2>&1
echo [OK] Neo4j 启动中...

REM 启动 Splash
echo.
echo [*] 启动 Splash...
docker run -d --name medicalkg-splash -p 8050:8050 scrapinghub/splash >nul 2>&1
echo [OK] Splash 启动中...

REM 等待服务启动
echo.
echo [*] 等待服务完全启动 (60 秒)...
echo 请稍候...
timeout /t 60 /nobreak

echo.
echo ================================================================
echo [OK] 所有服务已启动！
echo ================================================================
echo.
echo [*] 现在启动爬虫...
echo 提示: 这可能需要 10-30 分钟，请耐心等待
echo.
python run.py

if errorlevel 1 (
    echo [X] 爬虫运行失败
    pause
    exit /b 1
)

echo.
echo [*] 爬虫完成，构建知识图谱...
python create_KG.py --mongo_url localhost --neo4j_url bolt://localhost:7687 --neo4j_name neo4j --neo4j_password neo4jpass123

if errorlevel 1 (
    echo [X] 知识图谱构建失败
    pause
    exit /b 1
)

echo.
echo ================================================================
echo ✓ 完成！医疗知识图谱已成功构建！
echo ================================================================
echo.
echo 现在可以访问:
echo   Neo4j 知识图谱: http://localhost:7474
echo   用户名: neo4j
echo   密码: neo4jpass123
echo.
echo 按任意键打开 Neo4j...
pause
start http://localhost:7474
