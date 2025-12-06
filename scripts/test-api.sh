#!/bin/bash

echo "🔄 Получаем URL сервиса..."

# Получаем URL сервиса без открытия браузера
SERVICE_URL=$(minikube service todo-service --url -n todo-namespace 2>/dev/null)

# Если не сработало, получаем URL вручную
if [ -z "$SERVICE_URL" ]; then
    echo "⚠️  Не удалось получить URL автоматически, получаем вручную..."
    
    # Получаем IP Minikube
    MINIKUBE_IP=$(minikube ip)
    
    # Получаем NodePort сервиса
    NODE_PORT=$(kubectl get svc todo-service -n todo-namespace -o jsonpath='{.spec.ports[0].nodePort}')
    
    SERVICE_URL="http://${MINIKUBE_IP}:${NODE_PORT}"
fi

echo "🌐 URL сервиса: $SERVICE_URL"
echo ""

# Функция для форматированного вывода JSON
pretty_json() {
    python3 -c "
import json, sys
try:
    data = sys.stdin.read()
    if data.strip():
        parsed = json.loads(data)
        print(json.dumps(parsed, indent=2, ensure_ascii=False))
    else:
        print('(пустой ответ)')
except Exception as e:
    print(f'Ошибка парсинга JSON: {e}')
    print('Сырой ответ:', data[:200])
"
}

echo "📋 1. Тестируем корневой эндпоинт:"
echo "   GET $SERVICE_URL/"
curl -s "$SERVICE_URL/"
echo ""
echo ""

echo "🏥 2. Тестируем health check:"
echo "   GET $SERVICE_URL/health"
curl -s "$SERVICE_URL/health"
echo ""
echo ""

echo "➕ 3. Создаём первую задачу:"
echo "   POST $SERVICE_URL/todos"
curl -s -X POST "$SERVICE_URL/todos" \
  -H "Content-Type: application/json" \
  -d '{"title": "Купить продукты", "description": "Молоко, хлеб, яйца"}'
echo ""
echo ""

echo "➕ 4. Создаём вторую задачу:"
echo "   POST $SERVICE_URL/todos"
curl -s -X POST "$SERVICE_URL/todos" \
  -H "Content-Type: application/json" \
  -d '{"title": "СОздать", "completed": true}'
echo ""
echo ""

echo "📝 5. Получаем все задачи:"
echo "   GET $SERVICE_URL/todos"
curl -s "$SERVICE_URL/todos"
echo ""
echo ""

echo "🔄 6. Получаем задачи с красивым форматированием:"
echo "   GET $SERVICE_URL/todos (форматированный)"
curl -s "$SERVICE_URL/todos" | pretty_json
echo ""
echo ""

echo "✅ Тестирование завершено!"
echo ""
echo "📊 Для дополнительных тестов выполните:"
echo "curl $SERVICE_URL/"
echo "curl $SERVICE_URL/health"
echo "curl $SERVICE_URL/todos | python3 -m json.tool"
