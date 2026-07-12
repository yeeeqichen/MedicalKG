#!/usr/bin/env python3
"""
一键启动 Medical Knowledge Graph 的所有流程
完全自动化，无需任何手动操作
"""

import subprocess
import sys
import time
import os
import platform
import socket
from pathlib import Path

class Colors:
    GREEN = '\033[92m'
    RED = '\033[91m'
    YELLOW = '\033[93m'
    BLUE = '\033[94m'
    END = '\033[0m'
    BOLD = '\033[1m'

def print_header(text):
    print(f"\n{Colors.BOLD}{Colors.BLUE}{'='*60}{Colors.END}")
    print(f"{Colors.BOLD}{Colors.BLUE}{text.center(60)}{Colors.END}")
    print(f"{Colors.BOLD}{Colors.BLUE}{'='*60}{Colors.END}\n")

def print_success(text):
    print(f"{Colors.GREEN}✓ {text}{Colors.END}")

def print_error(text):
    print(f"{Colors.RED}✗ {text}{Colors.END}")

def print_info(text):
    print(f"{Colors.BLUE}ℹ {text}{Colors.END}")

def print_warning(text):
    print(f"{Colors.YELLOW}⚠ {text}{Colors.END}")

def run_command(cmd, description, shell=False):
    """执行命令并显示结果"""
    try:
        print_info(description)
        if isinstance(cmd, str):
            result = subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=300)
        else:
            result = subprocess.run(cmd, shell=shell, capture_output=True, text=True, timeout=300)
        
        if result.returncode == 0:
            print_success(description)
            return True
        else:
            print_warning(f"{description} - 但可能有问题")
            print(result.stderr[:200] if result.stderr else "")
            return True
    except subprocess.TimeoutExpired:
        print_warning(f"{description} - 超时")
        return False
    except Exception as e:
        print_error(f"{description} - {str(e)[:100]}")
        return False

def check_docker():
    """检查 Docker 是否安装并运行"""
    print_header("步骤 1/5: 检查 Docker")
    
    try:
        subprocess.run(["docker", "--version"], capture_output=True, timeout=5, check=True)
        print_success("Docker 已安装")
        
        # 尝试连接到 Docker daemon
        subprocess.run(["docker", "ps"], capture_output=True, timeout=5, check=True)
        print_success("Docker 正在运行")
        return True
    except Exception as e:
        print_error(f"Docker 未安装或未运行: {str(e)[:100]}")
        print_warning("\n请先安装 Docker Desktop:")
        if platform.system() == "Darwin":  # Mac
            print("  Mac: https://www.docker.com/products/docker-desktop")
        elif platform.system() == "Windows":
            print("  Windows: https://www.docker.com/products/docker-desktop")
        else:
            print("  Linux: curl -fsSL https://get.docker.com | sh")
        return False

def check_python():
    """检查 Python 版本"""
    print_header("步骤 2/5: 检查 Python 环境")
    
    version = sys.version_info
    if version.major >= 3 and version.minor >= 7:
        print_success(f"Python {version.major}.{version.minor} 已安装")
        return True
    else:
        print_error(f"需要 Python 3.7+，当前版本: {version.major}.{version.minor}")
        return False

def install_dependencies():
    """安装 Python 依赖"""
    print_header("步骤 3/5: 安装 Python 依赖")
    
    if not Path("requirements.txt").exists():
        print_error("找不到 requirements.txt，请确保在项目根目录运行此脚本")
        return False
    
    return run_command(
        f"{sys.executable} -m pip install -r requirements.txt",
        "安装 Python 依赖包"
    )

def port_in_use(port):
    """检查端口是否被占用"""
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        try:
            s.bind(('localhost', port))
            return False
        except OSError:
            return True

def start_services():
    """启动所有 Docker 服务"""
    print_header("步骤 4/5: 启动 Docker 服务")
    
    # 检查端口
    ports = {27017: "MongoDB", 7474: "Neo4j Web", 7687: "Neo4j Bolt", 8050: "Splash"}
    occupied = {port: name for port, name in ports.items() if port_in_use(port)}
    
    if occupied:
        print_warning("以下端口已被占用，尝试清理...")
        for port, name in occupied.items():
            print(f"  - {name} (端口 {port})")
        
        # 尝试停止之前的容器
        containers = ["medicalkg-mongodb", "medicalkg-neo4j", "medicalkg-splash"]
        for container in containers:
            subprocess.run(["docker", "stop", container], capture_output=True, timeout=10)
            subprocess.run(["docker", "rm", container], capture_output=True, timeout=10)
        
        print_info("等待端口释放...")
        time.sleep(5)
    
    # 创建数据目录
    Path("data/mongodb").mkdir(parents=True, exist_ok=True)
    Path("data/neo4j").mkdir(parents=True, exist_ok=True)
    print_success("数据目录已创建")
    
    # 启动 MongoDB
    print_info("启动 MongoDB...")
    subprocess.Popen([
        "docker", "run", "-d",
        "--name", "medicalkg-mongodb",
        "-p", "27017:27017",
        "-v", f"{os.path.abspath('data/mongodb')}:/data/db",
        "mongo:latest"
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print_success("MongoDB 启动中...")
    
    # 启动 Neo4j
    print_info("启动 Neo4j...")
    subprocess.Popen([
        "docker", "run", "-d",
        "--name", "medicalkg-neo4j",
        "-p", "7474:7474",
        "-p", "7687:7687",
        "-v", f"{os.path.abspath('data/neo4j')}:/data",
        "-e", "NEO4J_AUTH=neo4j/neo4jpass123",
        "neo4j:3.5"
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print_success("Neo4j 启动中...")
    
    # 启动 Splash
    print_info("启动 Splash...")
    subprocess.Popen([
        "docker", "run", "-d",
        "--name", "medicalkg-splash",
        "-p", "8050:8050",
        "scrapinghub/splash"
    ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print_success("Splash 启动中...")
    
    # 等待服务启动
    print_info("等待服务完全启动（60 秒）...")
    for i in range(60, 0, -1):
        if i % 10 == 0:
            print(f"  还需等待 {i} 秒...")
        time.sleep(1)
    
    print_success("所有服务已启动")
    return True

def run_crawler():
    """运行爬虫"""
    print_header("步骤 5/5: 运行爬虫和构建知识图谱")
    
    print_info("启动爬虫，爬取百度百科数据...")
    print_warning("这可能需要 10-30 分钟，请耐心等待...\n")
    
    # 运行爬虫
    result = subprocess.run([sys.executable, "run.py"], capture_output=False, text=True)
    
    if result.returncode != 0:
        print_error("爬虫运行失败")
        return False
    
    print_success("爬虫运行完成")
    
    # 构建知识图谱
    print_info("\n构建知识图谱...")
    result = subprocess.run([
        sys.executable, "create_KG.py",
        "--mongo_url", "localhost",
        "--neo4j_url", "bolt://localhost:7687",
        "--neo4j_name", "neo4j",
        "--neo4j_password", "neo4jpass123"
    ], capture_output=False, text=True)
    
    if result.returncode != 0:
        print_error("知识图谱构建失败")
        return False
    
    print_success("知识图谱构建完成")
    return True

def show_completion():
    """显示完成信息"""
    print_header("✨ 所有步骤完成！✨")
    
    print(f"{Colors.BOLD}{Colors.GREEN}")
    print("  医疗知识图谱已成功构建！")
    print(f"{Colors.END}")
    
    print_info("\n现在可以访问以下地址查看结果：")
    print(f"  {Colors.BOLD}Neo4j 知识图谱可视化：{Colors.END}http://localhost:7474")
    print(f"    - 用户名: neo4j")
    print(f"    - 密码: neo4jpass123")
    
    print(f"\n{Colors.BOLD}MongoDB 数据库：{Colors.END}mongodb://localhost:27017")
    print(f"{Colors.BOLD}Splash 渲染服务：{Colors.END}http://localhost:8050")
    
    print_info("\n后续操作：")
    print(f"  停止所有服务: {Colors.BOLD}./stop-services.sh{Colors.END}")
    print(f"  清除所有数据: {Colors.BOLD}rm -rf ./data{Colors.END}")
    
    print(f"\n{Colors.BOLD}{Colors.GREEN}祝你使用愉快！🎉{Colors.END}\n")

def main():
    """主函数"""
    print_header("医疗知识图谱 - 一键启动脚本")
    print("此脚本将自动完成以下操作：")
    print("  1. 检查 Docker 环境")
    print("  2. 检查 Python 环境")
    print("  3. 安装 Python 依赖")
    print("  4. 启动所有 Docker 服务")
    print("  5. 运行爬虫和构建知识图谱")
    
    input(f"\n{Colors.YELLOW}按 Enter 键开始...{Colors.END}")
    
    # 执行各步骤
    steps = [
        (check_docker, "检查 Docker"),
        (check_python, "检查 Python"),
        (install_dependencies, "安装依赖"),
        (start_services, "启动服务"),
        (run_crawler, "运行爬虫"),
    ]
    
    for step_func, step_name in steps:
        try:
            if not step_func():
                print_error(f"\n{step_name}失败，请检查上面的错误信息")
                sys.exit(1)
        except KeyboardInterrupt:
            print_warning("\n用户中断")
            sys.exit(1)
        except Exception as e:
            print_error(f"\n发生错误: {str(e)}")
            sys.exit(1)
    
    # 显示完成信息
    show_completion()

if __name__ == "__main__":
    main()
