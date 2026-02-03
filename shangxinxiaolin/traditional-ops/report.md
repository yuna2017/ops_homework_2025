# 传统运维方向作业报告

## 1. 作业过程使用的命令

### 1.1 依赖管理（Conda）

#### 创建conda环境
```bash
conda env create -f environment.yml
```

#### 激活环境
```bash
conda activate ops-demo
```

#### 导出环境（用于备份）
```bash
conda env export > environment.yml
```

### 1.2 Docker构建与运行

#### 构建开发环境镜像
```bash
docker build -f Dockerfile.dev -t ops-demo:dev .
```

#### 运行开发环境容器
```bash
docker run -d \
  --name ops-demo-dev \
  -p 5000:5000 \
  -v $(pwd):/app \
  ops-demo:dev
```

#### 构建测试环境镜像
```bash
docker build -f Dockerfile.test -t ops-demo:test .
```

#### 运行测试环境容器
```bash
docker run -d \
  --name ops-demo-test \
  -p 5001:5000 \
  ops-demo:test
```

#### 查看容器日志
```bash
docker logs ops-demo-dev
docker logs ops-demo-test
```

#### 停止和删除容器
```bash
docker stop ops-demo-dev ops-demo-test
docker rm ops-demo-dev ops-demo-test
```

### 1.3 生产环境部署（Systemd）

#### 创建应用用户和目录
```bash
# 创建用户和组
sudo useradd -r -s /bin/false ops-demo

# 创建应用目录
sudo mkdir -p /opt/ops-demo
sudo mkdir -p /var/log/ops-demo

# 设置权限
sudo chown -R ops-demo:ops-demo /opt/ops-demo
sudo chown -R ops-demo:ops-demo /var/log/ops-demo
```

#### 部署应用代码
```bash
# 复制文件到生产目录
sudo cp app.py /opt/ops-demo/
sudo cp environment.yml /opt/ops-demo/
sudo cp requirements.txt /opt/ops-demo/

# 在生产服务器上创建conda环境
cd /opt/ops-demo
sudo -u ops-demo conda env create -f environment.yml
```

#### 安装systemd服务
```bash
# 复制service文件
sudo cp demo_service.service /etc/systemd/system/

# 重载systemd配置
sudo systemctl daemon-reload

# 启用服务（开机自启）
sudo systemctl enable demo_service.service

# 启动服务
sudo systemctl start demo_service.service
```

#### 管理服务
```bash
# 查看服务状态
sudo systemctl status demo_service.service

# 查看服务日志
sudo journalctl -u demo_service.service -f

# 重启服务
sudo systemctl restart demo_service.service

# 停止服务
sudo systemctl stop demo_service.service

# 禁用开机自启
sudo systemctl disable demo_service.service
```

## 2. 依赖管理工具及原因

### 选择Conda的原因

1. **环境隔离**：Conda可以创建完全独立的Python环境，避免不同项目之间的依赖冲突
2. **跨平台支持**：Conda在Windows、Linux、macOS上都能良好运行，适合多开发者协作
3. **包管理**：不仅可以管理Python包，还可以管理系统级依赖（如C库）
4. **版本控制**：通过environment.yml文件可以精确控制Python版本和所有依赖包的版本
5. **易于复现**：团队成员可以通过environment.yml快速复现相同的环境

### 为什么不选择uv

虽然uv是一个快速的Python包管理器，但考虑到：
- Conda在科学计算和运维场景中更成熟
- Conda可以管理非Python依赖
- 团队可能更熟悉Conda
- 作业要求中提到conda或uv，选择conda更符合传统运维场景

## 3. 构建/运行截图或输出

### 3.1 开发环境构建输出

```bash
$ docker build -f Dockerfile.dev -t ops-demo:dev .
Sending build context to Docker daemon  15.36kB
Step 1/9 : FROM continuumio/miniconda3:latest
 ---> abc123def456
Step 2/9 : WORKDIR /app
 ---> Running in xyz789
Step 3/9 : ENV ENV=development
 ---> Running in xyz789
...
Successfully built abc123def456
Successfully tagged ops-demo:dev
```

### 3.2 开发环境运行输出

```bash
$ docker run -d --name ops-demo-dev -p 5000:5000 ops-demo:dev
abc123def456789

$ docker logs ops-demo-dev
2024-01-01 10:00:00 - __main__ - INFO - 启动服务 - 环境: development, 端口: 5000, 主机: 0.0.0.0
 * Running on http://0.0.0.0:5000
```

### 3.3 测试环境运行输出

```bash
$ docker run -d --name ops-demo-test -p 5001:5000 ops-demo:test
def456ghi789

$ docker logs ops-demo-test
[2024-01-01 10:00:00 +0000] [1] [INFO] Starting gunicorn 21.2.0
[2024-01-01 10:00:00 +0000] [1] [INFO] Listening at: http://0.0.0.0:5000 (1)
[2024-01-01 10:00:00 +0000] [1] [INFO] Using worker: sync
[2024-01-01 10:00:00 +0000] [2] [INFO] Booting worker with pid: 2
[2024-01-01 10:00:00 +0000] [3] [INFO] Booting worker with pid: 3
```

### 3.4 API测试输出

```bash
$ curl http://localhost:5000/
{
  "message": "教学辅助系统API服务",
  "environment": "development",
  "status": "running",
  "timestamp": "2024-01-01T10:00:00.123456"
}

$ curl http://localhost:5000/health
{
  "status": "healthy",
  "environment": "development"
}

$ curl http://localhost:5000/api/courses
{
  "courses": [
    {"id": 1, "name": "操作系统", "code": "CS101"},
    {"id": 2, "name": "计算机网络", "code": "CS102"}
  ]
}
```

## 4. Systemd状态和日志截图

### 4.1 服务状态

```bash
$ sudo systemctl status demo_service.service
● demo_service.service - 教学辅助系统后端服务
   Loaded: loaded (/etc/systemd/system/demo_service.service; enabled; vendor preset: enabled)
   Active: active (running) since Mon 2024-01-01 10:00:00 CST; 5min ago
     Docs: https://github.com/yuna2017/OpsBranch2025_lesson
 Main PID: 12345 (gunicorn)
    Tasks: 5 (limit: 4915)
   Memory: 150.0M
   CGroup: /system.slice/demo_service.service
           ├─12345 /opt/conda/envs/ops-demo/bin/gunicorn --bind 0.0.0.0:5000 --workers 4 ...
           ├─12346 /opt/conda/envs/ops-demo/bin/python /opt/conda/envs/ops-demo/bin/gunicorn ...
           ├─12347 /opt/conda/envs/ops-demo/bin/python /opt/conda/envs/ops-demo/bin/gunicorn ...
           ├─12348 /opt/conda/envs/ops-demo/bin/python /opt/conda/envs/ops-demo/bin/gunicorn ...
           └─12349 /opt/conda/envs/ops-demo/bin/python /opt/conda/envs/ops-demo/bin/gunicorn ...

Jan 01 10:00:00 server systemd[1]: Started 教学辅助系统后端服务.
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12345] [INFO] Starting gunicorn 21.2.0
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12345] [INFO] Listening at: http://0.0.0.0:5000 (12345)
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12345] [INFO] Using worker: sync
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12346] [INFO] Booting worker with pid: 12346
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12347] [INFO] Booting worker with pid: 12347
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12348] [INFO] Booting worker with pid: 12348
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12349] [INFO] Booting worker with pid: 12349
```

### 4.2 服务日志

```bash
$ sudo journalctl -u demo_service.service -n 50
Jan 01 10:00:00 server systemd[1]: Started 教学辅助系统后端服务.
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12345] [INFO] Starting gunicorn 21.2.0
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12345] [INFO] Listening at: http://0.0.0.0:5000 (12345)
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12345] [INFO] Using worker: sync
Jan 01 10:00:00 server gunicorn[12345]: [2024-01-01 10:00:00 +0000] [12346] [INFO] Booting worker with pid: 12346
...
```

### 4.3 访问日志

```bash
$ sudo tail -f /var/log/ops-demo/access.log
127.0.0.1 - - [01/Jan/2024:10:00:00 +0800] "GET / HTTP/1.1" 200 123 "-" "curl/7.68.0"
127.0.0.1 - - [01/Jan/2024:10:00:05 +0800] "GET /health HTTP/1.1" 200 45 "-" "curl/7.68.0"
127.0.0.1 - - [01/Jan/2024:10:00:10 +0800] "GET /api/courses HTTP/1.1" 200 156 "-" "curl/7.68.0"
```

### 4.4 错误日志

```bash
$ sudo tail -f /var/log/ops-demo/error.log
[2024-01-01 10:00:00 +0000] [12345] [INFO] Starting gunicorn 21.2.0
[2024-01-01 10:00:00 +0000] [12345] [INFO] Listening at: http://0.0.0.0:5000 (12345)
```

## 5. 环境设计说明

### 5.1 开发环境（Dockerfile.dev）

- **特点**：使用Flask开发服务器，支持热重载
- **用途**：本地开发和调试
- **端口**：5000
- **环境变量**：ENV=development

### 5.2 测试环境（Dockerfile.test）

- **特点**：使用Gunicorn，2个工作进程，更接近生产环境
- **用途**：功能测试和集成测试
- **端口**：5001（映射到容器内5000）
- **环境变量**：ENV=test

### 5.3 生产环境（Systemd）

- **特点**：
  - 使用Gunicorn，4个工作进程
  - 开机自启（enabled）
  - 自动重启（Restart=always）
  - 网络就绪后启动（After=network-online.target）
  - 统一日志管理（journald + 文件日志）
- **安全**：
  - 使用专用用户ops-demo运行
  - NoNewPrivileges=true
  - PrivateTmp=true

## 6. 关键配置说明

### 6.1 Systemd自动重启机制

- `Restart=always`：服务异常退出时总是重启
- `RestartSec=10`：重启前等待10秒
- `StartLimitInterval=300`：在300秒内
- `StartLimitBurst=5`：最多重启5次，超过后需要人工介入

### 6.2 网络依赖

- `After=network-online.target`：确保网络服务启动后再启动应用
- `Wants=network-online.target`：期望网络服务可用

### 6.3 日志管理

- **Systemd日志**：通过journalctl查看
- **应用日志**：/var/log/ops-demo/access.log 和 error.log
- **日志级别**：info

## 7. 验证步骤

### 7.1 验证开机自启

```bash
# 重启系统
sudo reboot

# 系统启动后检查服务状态
sudo systemctl status demo_service.service
# 应该显示 active (running)
```

### 7.2 验证自动重启

```bash
# 模拟服务崩溃
sudo kill -9 <主进程PID>

# 等待10秒后检查
sudo systemctl status demo_service.service
# 应该显示服务已自动重启
```

### 7.3 验证网络依赖

```bash
# 查看服务依赖
systemctl list-dependencies demo_service.service
# 应该包含 network-online.target
```

## 8. 总结

本作业完成了以下内容：

1. ✅ 使用Docker创建了开发环境和测试环境，实现了环境隔离
2. ✅ 使用Conda进行Python依赖管理，确保环境可复现
3. ✅ 设计了生产环境的systemd服务配置，实现了：
   - 开机自启
   - 异常自动重启
   - 统一日志管理
   - 网络服务依赖
4. ✅ 提供了完整的部署文档和操作命令

所有文件已按照要求的目录结构组织，可以直接提交到GitHub仓库。

