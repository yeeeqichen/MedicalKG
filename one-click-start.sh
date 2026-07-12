#!/bin/bash

# Medical Knowledge Graph - 一键启动脚本 (Mac/Linux)
# 完全自动化，无需任何手动操作

set -e

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印函数
print_header() {
    echo -e "\n${BLUE}================================================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}================================================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# 主流程
main() {
    print_header "医疗知识图谱 - 一键启动脚本"
    
    print_info "此脚本将完成以下操作:"
    echo "  1. 检查 Docker 环境"
    echo "  2. 检查 Python 环境"
    echo "  3. 安装 Python 依赖"
    echo "  4. 启动所有 Docker 服务"
    echo "  5. 运行爬虫和构建知识图谱"
    
    read -p "$(echo -e ${YELLOW}按 Enter 键开始...${NC})" -r
    
    # 1. 检查 Docker
    print_header "步骤 1/5: 检查 Docker"
    if ! command -v docker &> /dev/null; then
        print_error "Docker 未安装"
        print_warning "请先安装 Docker: https://www.docker.com/products/docker-desktop"
        exit 1
    fi
    if ! docker ps &> /dev/null; then
        print_error "Docker 未运行"
        print_warning "请先启动 Docker Desktop"
        exit 1
    fi
    print_success "Docker 已就绪"
    
    # 2. 检查 Python
    print_header "步骤 2/5: 检查 Python 环境"
    if ! command -v python3 &> /dev/null; then
        print_error "Python 3 未安装"
        exit 1
    fi
    PYTHON_VERSION=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
    print_success "Python $PYTHON_VERSION 已安装"
    
    # 3. 安装依赖
    print_header "步骤 3/5: 安装 Python 依赖"
    if [ ! -f "requirements.txt" ]; then
        print_error "找不到 requirements.txt"
        exit 1
    fi
    print_info "安装依赖包..."
    python3 -m pip install -q -r requirements.txt
    print_success "Python 依赖已安装"
    
    # 4. 启动服务
    print_header "步骤 4/5: 启动 Docker 服务"
    
    # 清理旧容器
    docker stop medicalkg-mongodb 2>/dev/null || true
    docker stop medicalkg-neo4j 2>/dev/null || true
    docker stop medicalkg-splash 2>/dev/null || true
    docker rm medicalkg-mongodb 2>/dev/null || true
    docker rm medicalkg-neo4j 2>/dev/null || true
    docker rm medicalkg-splash 2>/dev/null || true
    
    # 创建数据目录
    mkdir -p data/mongodb data/neo4j
    print_success "数据目录已创建"
    
    # 启动 MongoDB
    print_info "启动 MongoDB..."
    docker run -d \
        --name medicalkg-mongodb \
        -p 27017:27017 \
        -v "$(pwd)/data/mongodb:/data/db" \
        mongo:latest > /dev/null 2>&1
    print_success "MongoDB 启动中..."
    
    # 启动 Neo4j
    print_info "启动 Neo4j..."
    docker run -d \
        --name medicalkg-neo4j \
        -p 7474:7474 \
        -p 7687:7687 \
        -v "$(pwd)/data/neo4j:/data" \
        -e NEO4J_AUTH=neo4j/neo4jpass123 \
        neo4j:3.5 > /dev/null 2>&1
    print_success "Neo4j 启动中..."
    
    # 启动 Splash
    print_info "启动 Splash..."
    docker run -d \
        --name medicalkg-splash \
        -p 8050:8050 \
        scrapinghub/splash > /dev/null 2>&1
    print_success "Splash 启动中..."
    
    # 等待服务启动
    print_info "等待服务完全启动 (60 秒)..."
    for i in {60..1}; do
        if [ $((i % 10)) -eq 0 ] || [ $i -le 5 ]; then
            echo -ne "${BLUE}  还需等待 $i 秒...${NC}\r"
        fi
        sleep 1
    done
    echo -e "${GREEN}✓ 所有服务已启动${NC}"
    
    # 5. 运行爬虫
    print_header "步骤 5/5: 运行爬虫和构建知识图谱"
    
    print_warning "\n启动爬虫，爬取百度百科数据..."
    print_warning "这可能需要 10-30 分钟，请耐心等待...\n"
    
    if ! python3 run.py; then
        print_error "爬虫运行失败"
        exit 1
    fi
    print_success "爬虫运行完成"
    
    print_info "\n构建知识图谱..."
    if ! python3 create_KG.py \
        --mongo_url localhost \
        --neo4j_url "bolt://localhost:7687" \
        --neo4j_name neo4j \
        --neo4j_password neo4jpass123; then
        print_error "知识图谱构建失败"
        exit 1
    fi
    print_success "知识图谱构建完成"
    
    # 显示完成信息
    print_header "✨ 所有步骤完成！✨"
    
    print_success "医疗知识图谱已成功构建！"
    
    print_info "\n现在可以访问以下地址查看结果:"
    echo -e "  ${BLUE}Neo4j 知识图谱可视化:${NC} http://localhost:7474"
    echo -e "    - 用户名: neo4j"
    echo -e "    - 密码: neo4jpass123"
    
    echo -e "\n  ${BLUE}MongoDB 数据库:${NC} mongodb://localhost:27017"
    echo -e "  ${BLUE}Splash 渲染服务:${NC} http://localhost:8050"
    
    print_info "\n后续操作:"
    echo -e "  停止所有服务: ${YELLOW}./stop-services.sh${NC}"
    echo -e "  清除所有数据: ${YELLOW}rm -rf ./data${NC}"
    
    print_success "\n祝你使用愉快！🎉\n"
    
    # 自动打开浏览器
    if command -v open &> /dev/null; then
        read -p "是否打开 Neo4j 可视化页面? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            open http://localhost:7474
        fi
    fi
}

# 执行主函数
main
