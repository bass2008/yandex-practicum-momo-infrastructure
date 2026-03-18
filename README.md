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

| Ветка | Формат версии | Пример |
|---|---|---|
| `main` | `{version}` | `0.1.0` |
| `release` | `{version}` | `0.1.0` |
| `dev` | `{version}-dev.{pipeline_id}` | `0.1.0-dev.12345` |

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

### Запуск
1. Задайте переменные окружения или значения в `terraform.tfvars`:
   ```bash
   export TF_VAR_yc_token="..."
   export TF_VAR_yc_cloud_id="..."
   export TF_VAR_yc_folder_id="..."
   export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_rsa.pub)"
   ```
2. Выполните:
   ```bash
   terraform init
   terraform apply
   ```
3. Получить kubeconfig:
   ```bash
   yc managed-kubernetes cluster get-credentials momo-store-cluster --external 
   ```
4. Для удаления ресурсов используйте `terraform destroy`.