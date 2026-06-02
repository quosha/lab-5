# Шпаргалка для защиты лабораторной работы №5 (Docker)

> **Цель**: Быстро вспомнить ключевые моменты для ответа на 5

---

## 1. Архитектура проекта

```
┌──────────────┐      ┌──────────────┐
│   app:5000   │◄────►│   db:5432    │
│  Flask (Python) │      │  PostgreSQL   │
│  контейнер   │      │  контейнер   │
└──────────────┘      └──────────────┘
     │                       │
     │    bridge network     │
     └───────────────────────┘
```

- **2 сервиса**: `app` (Flask) и `db` (PostgreSQL)
- **Связь**: через внутреннюю сеть Docker Compose (по именам сервисов)
- **Порты**: app — 5000, db — 5432 (проброшены на хост)

---

## 2. Dockerfile — построчно

```dockerfile
FROM python:3.12-alpine        # ① Базовый образ
WORKDIR /app                   # ② Рабочая папка
COPY requirements.txt .        # ③ Копируем зависимости
RUN pip install --no-cache-dir -r requirements.txt  # ④ Устанавливаем
COPY app/ .                    # ⑤ Копируем код
EXPOSE 5000                    # ⑥ Открываем порт
CMD ["python", "app.py"]       # ⑦ Команда запуска
```

**Почему Alpine?** — Лёгкий (~50 МБ vs 300+ МБ)

**Почему `--no-cache-dir`?** — Уменьшает размер образа

**Почему `requirements.txt` отдельно от кода?** — Кэширование Docker: если зависимости не менялись, слой с pip install переиспользуется при изменении кода

---

## 3. docker-compose.yml — построчно

```yaml
services:
  db:
    image: postgres:16-alpine          # Готовый образ из Docker Hub
    environment:
      POSTGRES_DB: service_center      # Имя БД
      POSTGRES_USER: admin             # Пользователь
      POSTGRES_PASSWORD: secret        # Пароль
    volumes:
      - pgdata:/var/lib/postgresql/data # Том для данных
    ports:
      - "5432:5432"                     # Проброс порта
    healthcheck:                        # Проверка готовности
      test: ["CMD-SHELL", "pg_isready -U admin -d service_center"]
      interval: 5s
      timeout: 5s
      retries: 5

  app:
    build: .                           # Собрать из Dockerfile
    ports:
      - "5000:5000"
    environment:
      DB_HOST: db                      # Имя сервиса = hostname
      DB_PORT: "5432"
      DB_NAME: service_center
      DB_USER: admin
      DB_PASS: secret
    depends_on:
      db:
        condition: service_healthy     # Ждать готовности БД

volumes:
  pgdata:
```

---

## 4. Flask-приложение (app.py) — ключевые моменты

```python
# Переменные окружения — настройки БД
DB_HOST = os.environ.get("DB_HOST", "localhost")

# init_db() — создаёт таблицу при старте
# 4 маршрута:
@app.route("/")            # GET — список заявок
@app.route("/add")         # POST — добавить
@app.route("/status/<id>/<status>")  # GET — сменить статус
```

**Статусы**: `CREATED → IN_WORK → READY → COMPLETED` или `CANCELLED`

---

## 5. Основные команды Docker

| Команда | Что делает | Флаг `-d` |
|---|---|---|
| `docker compose up` | Создаёт и запускает контейнеры | detached (фон) |
| `docker compose build` | Только собирает образы | — |
| `docker compose down` | Останавливает и удаляет контейнеры | — |
| `docker compose down -v` | То же + удаляет тома (БД) | — |
| `docker compose logs -f` | Логи в реальном времени | — |
| `docker compose ps` | Список контейнеров | — |
| `docker exec -it <id> sh` | Зайти внутрь контейнера | — |

---

## 6. Вопросы и ответы (кратко)

### Docker vs ВМ
| | Контейнер | ВМ |
|---|---|---|
| Ядро | Общее с хостом | Своё |
| Размер | МБ | ГБ |
| Запуск | Секунды | Минуты |
| Изоляция | Процесс | Полная |

### Что такое образ?
Шаблон для создания контейнера. Неизменяемый, состоит из слоёв.

### Что такое том (volume)?
Директория на хосте, смонтированная в контейнер. Данные сохраняются после удаления контейнера.

### Почему app видит db как hostname?
Docker Compose создаёт сеть и DNS: сервисы доступны по именам.

### Зачем healthcheck?
Чтобы app не пытался подключиться к БД, пока она не готова.

### Что такое depends_on?
Порядок запуска сервисов. `condition: service_healthy` — ждать, пока БД ответит на `pg_isready`.

---

## 7. Типовые ошибки и их решение

| Ошибка | Причина | Решение |
|---|---|---|
| `port is already allocated` | Порт занят | Сменить порт в docker-compose.yml |
| `connection refused` | БД не готова | Проверить healthcheck, логи |
| `docker: command not found` | Docker не установлен | Установить Docker Desktop |
| ModuleNotFoundError | Не установлены зависимости | Проверить requirements.txt |
| `no such host: db` | Неправильная сеть | Проверить docker-compose.yml |

---

## 8. Как ответить на "5"

1. **Рассказать архитектуру**: 2 контейнера, сеть, переменные окружения
2. **Объяснить Dockerfile**: зачем Alpine, --no-cache-dir, порядок инструкций
3. **Объяснить docker-compose.yml**: сервисы, depends_on, healthcheck, volumes
4. **Показать знание команд**: up, down, logs, exec
5. **Ответить на вопросы**: контейнер vs ВМ, образ, слой, volume
