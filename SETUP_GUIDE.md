# Medical Knowledge Graph - 快速启动指南

## 自动化安装

### 方案 1：使用脚本（推荐 Linux/Mac）

```bash
# 1. 给脚本添加执行权限
chmod +x setup.sh start-services.sh stop-services.sh

# 2. 运行安装脚本
./setup.sh

# 3. 启动所有服务
./start-services.sh

# 4. 运行爬虫
python3 run.py

# 5. 构建知识图谱
python3 create_KG.py --neo4j_name neo4j --neo4j_password neo4jpass123

# 6. 查看结果
# 访问 http://localhost:7474
# 用户名：neo4j
# 密码：neo4jpass123
```

### 方案 2：使用 Docker Compose（跨平台）

```bash
# 1. 安装 Python 依赖
pip install -r requirements.txt

# 2. 启动所有服务
docker-compose up -d

# 3. 等待服务完全启动（约 30 秒）
sleep 30

# 4. 运行爬虫
python3 run.py

# 5. 构建知识图谱
python3 create_KG.py --neo4j_name neo4j --neo4j_password neo4jpass123

# 6. 停止服务
docker-compose down
```

## 服务访问地址

| 服务 | 地址 | 用途 |
|------|------|------|
| MongoDB | mongodb://localhost:27017 | 数据存储 |
| Neo4j | http://localhost:7474 | 知识图谱可视化 |
| Splash | http://localhost:8050 | 动态渲染引擎 |

## 默认凭证

| 服务 | 用户名 | 密码 |
|------|--------|------|
| Neo4j | neo4j | neo4jpass123 |
| MongoDB | admin | admin |

## 常见问题

### Q: Docker 容器启动失败？
A: 确保 Docker 已安装并运行。在 Mac/Windows 上启动 Docker Desktop。

### Q: 端口被占用？
A: 修改 `docker-compose.yml` 中的端口映射，或停止占用该端口的其他服务。

### Q: 如何修改 Neo4j 密码？
A: 在 `docker-compose.yml` 中修改 `NEO4J_AUTH` 环境变量。

### Q: 如何清除所有数据？
A: 运行 `rm -rf ./data` 或 `docker-compose down -v`

## 项目流程

```
启动服务 → 运行爬虫 → 存入 MongoDB → 构建知识图谱 → 在 Neo4j 查看
```

## 下一步

1. 修改 `MedicalKG/spiders/BaikeMedical.py` 中的 `start_urls` 自定义爬取内容
2. 调整爬虫参数优化爬取效率
3. 使用 Neo4j 的 Cypher 查询语言分析知识图谱
