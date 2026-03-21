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

## Устройство репозитория

```
infrastructure-store/
├── helm/
│   ├── momo-store/        ← Helm-чарт приложения (публикуется в Nexus)
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   └── charts/
│   │       ├── backend/
│   │       └── frontend/
│   ├── prometheus/        ← Helm-чарт Prometheus
│   ├── grafana/           ← Helm-чарт Grafana
│   └── loki-stack/        ← конфигурация Loki + Promtail
└── terraform/
    ├── bootstrap/         ← одноразовый: создаёт S3 бакет для state
    └── ...                ← k8s кластер, сеть (Yandex Cloud)
```

## Git Flow

Репозиторий использует следующую модель ветвления:

| Ветка                      | Назначение           | lint | publish         | deploy |
|----------------------------|----------------------|------|-----------------|--------|
| `feature/*`, `fix/*` и др. | разработка           | ✅   | ❌              | ❌     |
| `dev`                      | интеграция изменений | ✅   | ✅ (dev-версия) | ❌     |
| `main`                     | стабильный код       | ✅   | ✅              | ❌     |
| `release`                  | production-релиз     | ✅   | ✅              | ✅     |

**Процесс:**
1. Разработка ведётся в `feature/*` ветках
2. После проверки мёржится в `dev` — публикуется dev-версия чарта
3. После тестирования мёржится в `main`
4. Для деплоя в production — мёрж в `release`

## Правила внесения изменений

- Изменения в Helm-чарты вносятся через `feature/*` ветки и ревью в MR
- Перед мержем в `main`/`release` вручную обновить `version` в `helm/momo-store/Chart.yaml`
- Terraform-изменения применяются только из `release` ветки через CI (не вручную)
- Секреты (токены, пароли) хранить только в переменных GitLab CI, не в репозитории
- Мониторинг (Prometheus, Grafana, Loki) деплоится вручную один раз и не управляется основным Helm-чартом

## Деплой

```bash
helm upgrade --install momo-store helm/momo-store/ \
  --namespace momo-store \
  --create-namespace
```

## Публикация Helm Chart'a

### Пример локальной публикация Helm Chart'a

Helm-чарт `momo-store` публикуется в Nexus Hosted Helm Repository.

```bash
# Проверка чарта
helm lint helm/momo-store/

# Упаковка чарта в .tgz
helm package helm/momo-store/

# Публикация в Nexus через curl
curl -u <NEXUS_HELM_USER>:<NEXUS_HELM_PASSWORD> \
  --upload-file momo-store-0.1.0.tgz \
  <NEXUS_HELM_REPO>momo-store-0.1.0.tgz

# Проверка доступности чарта
helm repo add momo-store-helm <NEXUS_HELM_REPO> \
  --username <NEXUS_HELM_USER> --password <NEXUS_HELM_PASSWORD>
helm repo update
helm search repo momo-store-helm

# Проверка всех опубликованных версий, включая dev
helm repo update
helm search repo momo-store-helm/momo-store --versions --devel
```

### Версионирование чартов

Базовая версия чарта задаётся в `helm/momo-store/Chart.yaml` → поле `version` (формат [SemVer](https://semver.org/lang/ru/): `MAJOR.MINOR.PATCH`).

Итоговая версия при публикации зависит от ветки:

| Ветка     | Формат версии                  | Пример              |
|-----------|--------------------------------|---------------------|
| `main`    | `{version}`                    | `0.1.0`             |
| `release` | `{version}`                    | `0.1.0`             |
| `dev`     | `{version}-dev.{pipeline_id}`  | `0.1.0-dev.12345`   |

**Правила:**
- `main` и `release` публикуют стабильные версии — перед мержем необходимо вручную обновить `version` в `Chart.yaml`
- `dev` публикует пре-релизные версии с суффиксом `-dev.{pipeline_id}`, не перетирая стабильные
- Если версия уже существует в Nexus, публикация завершится ошибкой — Nexus не допускает перезапись immutable-артефактов

**Как выпустить новую версию чарта:**

```bash
# 1. Обновите version в Chart.yaml, например 0.1.0 → 0.2.0
# 2. Запушьте изменения в main или release
# CI автоматически опубликует momo-store-0.2.0.tgz в Nexus
```


## Terraform infrastructure

Terraform конфигурация для развёртывания кластера k8s в Yandex Cloud.
State хранится в Yandex Object Storage (S3-совместимый backend).

```
terraform/
├── bootstrap/   ← одноразовый: создаёт S3 бакет для state
└── ...          ← основной: k8s кластер, сеть
```

### Первый запуск

Смотри [`terraform/bootstrap/README.md`](terraform/bootstrap/README.md).

### Регулярное использование

Смотри [`terraform/README.md`](terraform/README.md).

## Мониторинг

Prometheus и Grafana разворачиваются один раз вручную в namespace `monitoring`.

### Деплой

```bash
kubectl create namespace monitoring

helm upgrade --install prometheus helm/prometheus \
  --namespace monitoring

helm upgrade --install grafana helm/grafana \
  --namespace monitoring
```

### Доступ

| Сервис     | URL                                      |
|------------|------------------------------------------|
| Grafana    | http://\<INGRESS_IP\>/grafana    |
| Prometheus | http://\<INGRESS_IP\>/prometheus |

Grafana: логин и пароль задаются при первом входе.
Datasource Prometheus настраивается автоматически через `values.yaml`.

### Что собирается

| Job                      | Источник                              |
|--------------------------|---------------------------------------|
| `kubernetes-pods`        | Поды `momo-store` с аннотацией `prometheus.io/scrape: "true"` |
| `kubernetes-nodes-cadvisor` | kubelet `/metrics/cadvisor` — container CPU/memory |

### Логи (Loki + Promtail)

Loki разворачивается через официальный Helm chart. Promtail автоматически собирает логи со всех подов кластера.

```bash
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

helm upgrade --install loki-stack grafana/loki-stack \
  --namespace monitoring \
  --set promtail.enabled=true \
  --set loki.enabled=true \
  --set grafana.enabled=false
```

После деплоя добавить datasource Loki в Grafana (Explore → Loki → URL):

```
http://loki-stack.monitoring.svc.cluster.local:3100
```

Либо через API:

```bash
kubectl exec -n monitoring deployment/grafana -- \
  wget -qO- --post-data='{"name":"Loki","type":"loki","url":"http://loki-stack.monitoring.svc.cluster.local:3100","access":"proxy","isDefault":false}' \
  --header='Content-Type: application/json' \
  --header='Authorization: Basic <BASE64(admin:password)>' \
  http://localhost:3000/api/datasources
```

Логи смотреть в Grafana → Explore → datasource Loki → выбрать label `namespace` = `momo-store`.

### Добавить дашборд

Dashboards → Import → вставить ID из grafana.com или загрузить JSON.