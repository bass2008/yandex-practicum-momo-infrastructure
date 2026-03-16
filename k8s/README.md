# Kubernetes манифесты для Momo Store

Базовые Kubernetes-манифесты для развёртывания приложения [momo-store](https://gitlab.praktikum-services.ru/std-043-16/momo-store).

## Содержимое

- `00-namespace.yaml` — namespace `momo-store`
- `01-backend-deployment.yaml` — Deployment для Go-бэкенда с health checks
- `02-backend-service.yaml` — ClusterIP Service для бэкенда (порт 8081)
- `03-frontend-deployment.yaml` — Deployment для Vue.js фронтенда (Nginx)
- `04-frontend-service.yaml` — NodePort Service для фронтенда (порт 80)

## Применение

```bash
kubectl apply -f k8s/
kubectl get pods -n momo-store
```

Полная инструкция в [README momo-store](https://gitlab.praktikum-services.ru/std-043-16/momo-store#локальный-запуск-через-minikube--kvm).

## Удаление

```bash
kubectl delete -f k8s/
```
