#!/bin/bash

# Получаем данные
MINIKUBE_IP=$(minikube ip)
NODE_PORT=$(kubectl get svc todo-service -n todo-namespace -o jsonpath='{.spec.ports[0].nodePort}')
SERVICE_URL="http://${MINIKUBE_IP}:${NODE_PORT}"

echo "================================================"
echo "           ТЕСТИРОВАНИЕ TODO API"
echo "================================================"
echo "Сервис: $SERVICE_URL"
echo "Время: $(date)"
echo "================================================"
echo ""

# Функция для выполнения и отображения запросов
run_test() {
    local method=$1
    local endpoint=$2
    local data=$3
    local description=$4
    
    echo "📌 $description"
    echo "   $method $SERVICE_URL$endpoint"
    
    if [ -n "$data" ]; then
        echo "   Данные: $data"
        response=$(curl -s -X $method "$SERVICE_URL$endpoint" \
            -H "Content-Type: application/json" \
            -d "$data")
    else
        response=$(curl -s -X $method "$SERVICE_URL$endpoint")
    fi
    
    echo "   Ответ:"
    echo "$response" | python3 -m json.tool 2>/dev/null || echo "   $response"
    echo ""
}

# Тесты
run_test "GET" "/" "Информация о API"
run_test "GET" "/health" "Проверка здоровья"
run_test "POST" "/todos" '{"title": "Изучить Kubernetes", "description": "Практическая работа №8.1"}' "Создание задачи 1"
run_test "POST" "/todos" '{"title": "Настроить CI/CD", "completed": false}' "Создание задачи 2"
run_test "GET" "/todos" "" "Получить все задачи"

# Получаем ID первой задачи для дальнейших тестов
echo "🔍 Получаем ID задачи для тестов..."
ALL_TODOS=$(curl -s "$SERVICE_URL/todos")
TODO_ID=$(echo "$ALL_TODOS" | python3 -c "
import json, sys
data = json.loads(sys.stdin.read())
if data and len(data) > 0:
    print(data[0]['_id'])
else:
    print('')
")

if [ -n "$TODO_ID" ]; then
    run_test "GET" "/todos/$TODO_ID" "" "Получить задачу по ID"
    run_test "PUT" "/todos/$TODO_ID" '{"completed": true, "description": "Обновлено через API"}' "Обновить задачу"
    run_test "DELETE" "/todos/$TODO_ID" "" "Удалить задачу"
    run_test "GET" "/todos" "" "Проверить что задача удалена"
fi

echo "================================================"
echo "✅ Тестирование завершено!"
echo "================================================"
