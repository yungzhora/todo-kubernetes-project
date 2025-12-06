#!/bin/bash

echo "🔵 1. Строим Docker образ приложения..."
docker build -t todo-app:latest ./app/

echo "🔵 2. Загружаем образ в Minikube..."
minikube image load todo-app:latest

echo "🔵 3. Создаём namespace..."
kubectl apply -f k8s/namespace.yaml

echo "🔵 4. Разворачиваем MongoDB..."
kubectl apply -f k8s/mongo-secret.yaml
kubectl apply -f k8s/mongo-configmap.yaml
kubectl apply -f k8s/mongo-pvc.yaml
kubectl apply -f k8s/mongo-deployment.yaml
kubectl apply -f k8s/mongo-service.yaml

echo "🔵 5. Ждём запуска MongoDB..."
sleep 20
kubectl get pods -n todo-namespace

echo "🔵 6. Разворачиваем Todo App..."
kubectl apply -f k8s/todo-deployment.yaml
kubectl apply -f k8s/todo-service.yaml

echo "🔵 7. Проверяем статус..."
kubectl get all -n todo-namespace

echo "🔵 8. Открываем доступ к приложению..."
minikube service todo-service -n todo-namespace

echo "✅ Развёртывание завершено!"
