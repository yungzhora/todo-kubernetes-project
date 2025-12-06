from flask import Flask, jsonify, request
from flask_pymongo import PyMongo
from bson import ObjectId
from datetime import datetime
import os

app = Flask(__name__)

# Конфигурация MongoDB
app.config["MONGO_URI"] = os.getenv('MONGO_URI', 'mongodb://admin:password123@mongo-service:27017/todo_db')
mongo = PyMongo(app)

# Вспомогательная функция для преобразования ObjectId
def serialize_doc(doc):
    if doc:
        doc['_id'] = str(doc['_id'])
    return doc

# 1. GET /todos - Получить все задачи
@app.route('/todos', methods=['GET'])
def get_all_todos():
    todos = list(mongo.db.todos.find())
    return jsonify([serialize_doc(todo) for todo in todos]), 200

# 2. POST /todos - Создать новую задачу
@app.route('/todos', methods=['POST'])
def create_todo():
    data = request.get_json()
    if not data or 'title' not in data:
        return jsonify({'error': 'Title is required'}), 400
    
    todo = {
        'title': data['title'],
        'description': data.get('description', ''),
        'completed': data.get('completed', False),
        'created_at': datetime.utcnow()
    }
    
    result = mongo.db.todos.insert_one(todo)
    todo['_id'] = str(result.inserted_id)
    return jsonify(serialize_doc(todo)), 201

# 3. GET /todos/<id> - Получить задачу по ID
@app.route('/todos/<id>', methods=['GET'])
def get_todo(id):
    if not ObjectId.is_valid(id):
        return jsonify({'error': 'Invalid ID format'}), 400
    
    todo = mongo.db.todos.find_one({'_id': ObjectId(id)})
    if not todo:
        return jsonify({'error': 'Todo not found'}), 404
    
    return jsonify(serialize_doc(todo)), 200

# 4. PUT /todos/<id> - Обновить задачу
@app.route('/todos/<id>', methods=['PUT'])
def update_todo(id):
    if not ObjectId.is_valid(id):
        return jsonify({'error': 'Invalid ID format'}), 400
    
    data = request.get_json()
    result = mongo.db.todos.update_one(
        {'_id': ObjectId(id)},
        {'$set': data}
    )
    
    if result.matched_count == 0:
        return jsonify({'error': 'Todo not found'}), 404
    
    updated_todo = mongo.db.todos.find_one({'_id': ObjectId(id)})
    return jsonify(serialize_doc(updated_todo)), 200

# 5. DELETE /todos/<id> - Удалить задачу
@app.route('/todos/<id>', methods=['DELETE'])
def delete_todo(id):
    if not ObjectId.is_valid(id):
        return jsonify({'error': 'Invalid ID format'}), 400
    
    result = mongo.db.todos.delete_one({'_id': ObjectId(id)})
    
    if result.deleted_count == 0:
        return jsonify({'error': 'Todo not found'}), 404
    
    return jsonify({'message': 'Todo deleted successfully'}), 200

# Health check endpoint
@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({'status': 'healthy'}), 200

# Root endpoint
@app.route('/', methods=['GET'])
def index():
    return jsonify({
        'message': 'Todo API',
        'endpoints': {
            'GET /todos': 'Get all todos',
            'POST /todos': 'Create new todo',
            'GET /todos/<id>': 'Get todo by ID',
            'PUT /todos/<id>': 'Update todo',
            'DELETE /todos/<id>': 'Delete todo'
        }
    }), 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
