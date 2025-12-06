from flask import Flask, jsonify
import os

app = Flask(__name__)

@app.route('/')
def index():
    return jsonify({
        'app': 'Todo API',
        'status': 'running',
        'mongo_host': os.getenv('MONGO_HOST', 'mongo-service'),
        'message': 'В реальном приложении здесь был бы CRUD для задач'
    })

@app.route('/health')
def health():
    return jsonify({'status': 'healthy'})

@app.route('/todos')
def get_todos():
    return jsonify([
        {'id': 1, 'title': 'Пример задачи 1', 'completed': False},
        {'id': 2, 'title': 'Пример задачи 2', 'completed': True}
    ])

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
