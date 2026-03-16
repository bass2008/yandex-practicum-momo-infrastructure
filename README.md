# Momo Store — Infrastructure Store

Инфраструктурный репозиторий приложения [Momo Store](https://gitlab.praktikum-services.ru/std-043-16/momo-store).

## Структура

```
infrastructure-store/
└── helm/
    └── momo-store/
        ├── Chart.yaml
        ├── values.yaml
        └── charts/
            ├── backend/
            └── frontend/
```

## Деплой

```bash
helm upgrade --install momo-store helm/momo-store/ \
  --namespace momo-store \
  --create-namespace
```

## Секреты

Секреты в репозитории не хранятся. Передаются через переменные GitLab CI (Settings → CI/CD → Variables).  
`imagePullSecrets` (`gitlab-registry`) создаётся на кластере вручную или через CI перед деплоем.
