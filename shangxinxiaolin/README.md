# 教学辅助系统 - 运维部署方案

## 项目结构

```
ops-demo/
├── app.py                    # Flask应用主文件
├── environment.yml           # Conda环境配置文件
├── requirements.txt          # Python依赖列表
├── Dockerfile.dev            # 开发环境Dockerfile
├── Dockerfile.test           # 测试环境Dockerfile
├── demo_service.service      # 生产环境systemd服务文件
├── report.md                 # 作业报告
└── README.md                 # 本文件
```

## 快速开始

### 开发环境（Docker）

1. 构建镜像
```bash
docker build -f Dockerfile.dev -t ops-demo:dev .
```

2. 运行容器
```bash
docker run -d --name ops-demo-dev -p 5000:5000 ops-demo:dev
```

3. 访问服务
```bash
curl http://localhost:5000/
```

### 测试环境（Docker）

1. 构建镜像
```bash
docker build -f Dockerfile.test -t ops-demo:test .
```

2. 运行容器
```bash
docker run -d --name ops-demo-test -p 5001:5000 ops-demo:test
```

3. 访问服务
```bash
curl http://localhost:5001/
```

### 生产环境（Systemd）

详细部署步骤请参考 `report.md` 文件。

## API接口

- `GET /` - 首页，返回服务状态
- `GET /health` - 健康检查
- `GET /api/courses` - 获取课程列表
- `GET /api/experiments?course_id=1` - 获取实验列表

## 环境说明

- **开发环境**：使用Flask开发服务器，支持热重载
- **测试环境**：使用Gunicorn，2个工作进程
- **生产环境**：使用Gunicorn，4个工作进程，systemd管理

## 依赖管理

本项目使用Conda进行依赖管理，通过 `environment.yml` 文件定义环境。

## 详细文档

更多详细信息请查看 `report.md` 文件。

