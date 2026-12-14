# Kittygram

Kittygram — приложение для публикации фотографий котиков и их достижений.
Фронтенд написан на React, API — на Django REST Framework. В контейнерах
проекты запускаются через Docker Compose, запросы принимает Nginx.

## Локальный запуск

Понадобятся Docker Engine и Docker Compose v2 с поддержкой Linux-контейнеров.
Скопируйте `.env.example` в `.env` (`Copy-Item .env.example .env` в PowerShell)
и задайте свои значения `DJANGO_SECRET_KEY` и `POSTGRES_PASSWORD`.

```bash
docker compose up -d --build
docker compose exec backend python manage.py createsuperuser
```

Главная страница открывается по адресу [http://127.0.0.1:9000/](http://127.0.0.1:9000/).
Админка доступна на `/admin/`, API — на `/api/`. `frontend` копирует сборку React
в общий том `static` и завершает работу со статусом `0`. `backend` применяет
миграции, собирает статику Django в тот же том и запускает Gunicorn. Файлы
пользователей хранятся в `media`, база PostgreSQL — в `pg_data`.

## GitHub Actions и Docker Hub

Пуш в `main` запускает Ruff, тесты Django и React, сборку контейнеров и HTTP-
проверки через Nginx. Копия workflow для сдачи находится в `kittygram_workflow.yml`.

В настройках **Settings → Secrets and variables → Actions** задайте переменную
`DOCKERHUB_USERNAME` и секрет `DOCKERHUB_TOKEN` с правом записи. Три публичных
образа `kittygram_backend`, `kittygram_frontend` и `kittygram_gateway` получают
теги `latest` и SHA коммита. После добавления настроек повторно запустите
workflow на `main`. Для уведомления после публикации добавьте секреты
`TELEGRAM_TOKEN` и `TELEGRAM_TO` с идентификатором чата, доступного боту.

## Развёртывание рядом с Taski

На сервере с Docker Compose подготовьте `~/kittygram/.env` из `.env.example`.
Укажите свои секреты и задайте `DJANGO_ALLOWED_HOSTS` с доменом Kittygram.
Для HTTPS установите `DJANGO_HTTPS=True`. Порт `GATEWAY_PORT` должен быть
свободен на сервере. По умолчанию используется `9000`.

Для автоматического развёртывания добавьте переменные репозитория
`DEPLOY_ENABLED=true`, `SSH_HOST`, `SSH_USER` и при необходимости `SSH_PORT`.
Сохраните ключ доступа в `SSH_PRIVATE_KEY`, а проверенную запись хоста из
`known_hosts` — в `SSH_KNOWN_HOSTS`. У пользователя сервера должен быть доступ
к Docker. Workflow передаёт `docker-compose.production.yml` на сервер и
запускает образы с тегом SHA проверенного коммита.

Для существующего внешнего Nginx добавьте отдельный виртуальный хост Kittygram
с TLS-сертификатом на домен Kittygram. В HTTPS-блоке этого хоста направьте
запросы на локальный порт Kittygram. Виртуальный хост Taski должен направлять
запросы на порт своего приложения.

```nginx
location / {
    proxy_pass http://127.0.0.1:9000;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    client_max_body_size 20m;
}
```

## Проверки Практикума

Для локальной проверки файлов без доступа к сервисам установите зависимости
из `backend/requirements.txt` в виртуальное окружение и выполните
`python -m pytest tests/test_files.py -k 'not deploy_info'`.

После публикации образов и запуска обоих сайтов на одном сервере создайте
`tests.yml` на основе `tests.yml.example`. Подставьте действительные HTTPS-адреса
двух проектов и логин Docker Hub, затем запустите `python -m pytest` из корня
репозитория.
