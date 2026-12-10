# Cloud Final Project (Лабораторная работа № 15)

**Текущая версия приложения:** `1.0` (`GET /version` -> `{"version": "1.0"}`)

Итоговый облачный проект по дисциплине **«Основы облачных технологий»**, объединяющий Flask-приложение, автоматические модульные тесты, валидацию IaC (Terraform), контейнеризацию (Docker), развёртывание в Kubernetes (`kind`) и сквозной CI/CD-пайплайн в GitHub Actions.

## Архитектура и схема компонентов

```
GitHub Push / PR
       │
       ▼
┌───────────────────────────────────────────┐
│        GitHub Actions (final-ci.yml)      │
│                                           │
│  ┌──────────────┐     ┌────────────────┐  │
│  │  unit-tests  │     │   iac-check    │  │
│  │   (pytest)   │     │ (terraform fmt │  │
│  └──────┬───────┘     │  & validate)   │  │
│         │             └───────┬────────┘  │
│         └──────────┬──────────┘           │
│                    ▼                      │
│         ┌─────────────────────┐           │
│         │      k8s-smoke      │           │
│         │  Docker -> kind ->  │           │
│         │  k8s -> /health     │           │
│         └─────────────────────┘           │
└───────────────────────────────────────────┘
```

## Локальный запуск

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
python app.py
```

Проверка эндпоинта `/health`:

```bash
curl -s http://127.0.0.1:8000/health
```

Пример ответа:

```json
{"status": "ok"}
```

Запуск модульных тестов:

```bash
python -m pytest -q
```

## Описание CI/CD-пайплайна (`.github/workflows/final-ci.yml`)

Пайплайн **Final cloud project CI/CD** запускается при `push`, `pull_request` и вручную (`workflow_dispatch`) и состоит из трёх job:

1. **`unit-tests`** — устанавливает Python 3.12 и зависимости из `requirements-dev.txt`, запускает модульные тесты `pytest`.
2. **`iac-check`** — проверяет форматирование (`terraform fmt -check -recursive`), выполняет инициализацию без backend (`terraform init -backend=false -input=false`) и валидацию конфигурации (`terraform validate`) в каталоге `infra/`.
3. **`k8s-smoke`** (`needs: [unit-tests, iac-check]`) — запускается только после успешного выполнения `unit-tests` и `iac-check`: создаёт временный кластер `kind`, собирает Docker-образ `cloud-demo:final`, загружает его в кластер, применяет манифесты из `k8s/`, ожидает готовность Deployment и выполняет HTTP smoke-тест эндпоинта `/health` через `kubectl port-forward`.

## Каталоги `k8s/` и `infra/` и ограничения учебной конфигурации

- **`k8s/`** — манифесты Kubernetes:
  - `deployment.yaml`: Deployment `cloud-demo` (2 реплики, образ `cloud-demo:final`, `imagePullPolicy: IfNotPresent`, порт 8000, `readinessProbe` и `livenessProbe` на `/health`).
  - `service.yaml`: Service `cloud-demo` типа `ClusterIP`, перенаправляющий порт `80` на `8000`.
- **`infra/`** — учебная Terraform-конфигурация (`main.tf`, `variables.tf`, `outputs.tf`, `.gitignore`) на базе провайдера `hashicorp/local`, демонстрирующая подход Infrastructure as Code и автоматическую валидацию в CI.
- **Ограничения учебной конфигурации**:
  - Кластер `kind` является эфемерным и уничтожается сразу после завершения job в GitHub Actions — это проверка работоспособности, а не постоянное публичное развёртывание.
  - Образ `cloud-demo:final` не публикуется в удалённый container registry, а загружается локально в узел `kind`.
  - В Terraform не используется удалённый state backend и не создаются реальные облачные ресурсы.

## Результаты и ссылка на успешный запуск

- Workflow: **Final cloud project CI/CD** (`.github/workflows/final-ci.yml`)
- Ссылка на запуск: `<добавить ссылку на Actions после push в GitHub>`
- Выводы: сквозной пайплайн гарантирует, что неисправный код или некорректная IaC-конфигурация блокируют этап развёртывания в Kubernetes (`k8s-smoke` пропускается при ошибке в `unit-tests` или `iac-check`).
