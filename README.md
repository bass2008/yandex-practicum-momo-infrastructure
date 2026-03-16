# Momo Store — Infrastructure Store

Инфраструктурный репозиторий приложения [Momo Store](https://gitlab.praktikum-services.ru/std-043-16/momo-store).

## Структура

```
k8s/
├── 00-namespace.yaml
├── 01-backend-deployment.yaml
├── 02-backend-service.yaml
├── 03-frontend-deployment.yaml
├── 04-frontend-service.yaml
└── 05-ingress.yaml
```

## Деплой через kubectl

```bash
kubectl apply -f k8s/
```

## Секреты

Секреты в репозитории не хранятся. Передаются через переменные GitLab CI (Settings → CI/CD → Variables).  
`imagePullSecrets` (`gitlab-registry`) создаётся на кластере вручную или через CI перед деплоем.
