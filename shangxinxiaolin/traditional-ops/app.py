"""
教学辅助系统后端服务
提供课程与实验的接口服务
"""
from flask import Flask, jsonify, request
import os
import logging
from datetime import datetime

# 配置日志
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

app = Flask(__name__)

# 从环境变量获取配置
ENV = os.getenv('ENV', 'development')
PORT = int(os.getenv('PORT', 5000))
HOST = os.getenv('HOST', '0.0.0.0')

@app.route('/')
def index():
    """首页"""
    return jsonify({
        'message': '教学辅助系统API服务',
        'environment': ENV,
        'status': 'running',
        'timestamp': datetime.now().isoformat()
    })

@app.route('/health')
def health():
    """健康检查接口"""
    return jsonify({
        'status': 'healthy',
        'environment': ENV
    })

@app.route('/api/courses', methods=['GET'])
def get_courses():
    """获取课程列表"""
    logger.info('获取课程列表请求')
    # 模拟数据
    courses = [
        {'id': 1, 'name': '操作系统', 'code': 'CS101'},
        {'id': 2, 'name': '计算机网络', 'code': 'CS102'},
    ]
    return jsonify({'courses': courses})

@app.route('/api/experiments', methods=['GET'])
def get_experiments():
    """获取实验列表"""
    logger.info('获取实验列表请求')
    course_id = request.args.get('course_id', type=int)
    # 模拟数据
    experiments = [
        {'id': 1, 'name': '实验1', 'course_id': course_id or 1},
        {'id': 2, 'name': '实验2', 'course_id': course_id or 1},
    ]
    return jsonify({'experiments': experiments})

if __name__ == '__main__':
    logger.info(f'启动服务 - 环境: {ENV}, 端口: {PORT}, 主机: {HOST}')
    app.run(host=HOST, port=PORT, debug=(ENV == 'development'))

