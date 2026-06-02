# Лабораторная работа №5: Docker

**Тема**: Контейнеризация приложения с помощью Docker и Docker Compose  
**Приложение**: Service Center — система управления заявками на ремонт  
**Стек**: Flask (Python) + PostgreSQL

---

## Содержание

- [Описание проекта](#описание-проекта)
- [Структура проекта](#структура-проекта)
- [Требования для запуска](#требования-для-запуска)
- [Запуск на другом ПК](#запуск-на-другом-пк)
- [Использование](#использование)
- [Команды Docker](#команды-docker)
- [Решение возможных проблем](#решение-возможных-проблем)

---

## Описание проекта

Веб-приложение для сервисного центра по ремонту. Позволяет:
- Создавать заявки на ремонт (имя клиента + описание проблемы)
- Просматривать список всех заявок
- Менять статус заявки: CREATED → IN_WORK → READY → COMPLETED / CANCELLED

Приложение состоит из двух контейнеров:
1. **db** — PostgreSQL 16 для хранения данных
2. **app** — Flask-приложение, обрабатывающее HTTP-запросы

---

## Структура проекта

```
lab5/
├── app/
│   ├── app.py              # Flask-приложение
│   └── templates/
│       └── index.html       # HTML-шаблон (Jinja2)
├── .dockerignore            # Исключения для сборки Docker
├── .gitignore               # Исключения для Git
├── docker-compose.yml       # Оркестрация контейнеров
├── Dockerfile               # Инструкция по сборке образа
├── requirements.txt         # Python-зависимости
├── run.ps1                  # Скрипт для запуска (Windows)
├── stop.ps1                 # Скрипт для остановки (Windows)
├── README.md                # Данный файл
├── REPORT.md                # Отчёт по лабораторной работе
└── CHEATSHEET.md            # Шпаргалка для защиты
```

---

## Требования для запуска

| Компонент | Версия | Ссылка |
|---|---|---|
| Docker Desktop | 24+ | https://www.docker.com/products/docker-desktop/ |
| WSL 2 (Windows) | — | Устанавливается вместе с Docker Desktop |
| Git (опционально) | — | https://git-scm.com/ |

---

## Запуск на другом ПК

### Способ 1: PowerShell скрипт (Windows)

```powershell
# Убедитесь, что Docker Desktop запущен
.\run.ps1
```

### Способ 2: Вручную через терминал

```bash
# 1. Собрать и запустить контейнеры
docker compose up --build

# 2. Открыть браузер: http://localhost:5000

# 3. Остановить контейнеры
docker compose down
```

### Способ 3: Docker Hub (если образ выгружен)

```bash
docker pull yourusername/service-center-app:latest
docker compose up
```

После запуска приложение доступно по адресу: **http://localhost:5000**

---

## Использование

1. **Добавление заявки**: Заполните поля "Client name" и "Description", нажмите "Add Request"
2. **Изменение статуса**: Нажимайте на ссылки в колонке "Actions":
   - CREATED → **In Work** (принять в работу)
   - IN_WORK → **Ready** (готово) или **Cancel** (отменить)
   - READY → **Complete** (завершить)

### Жизненный цикл заявки

```
CREATED → IN_WORK → READY → COMPLETED
                 ↘ CANCELLED
```

---

## Команды Docker

| Команда | Описание |
|---|---|
| `docker compose up --build` | Собрать образы и запустить контейнеры |
| `docker compose up -d` | Запустить в фоновом режиме (detached) |
| `docker compose down` | Остановить и удалить контейнеры |
| `docker compose logs -f` | Посмотреть логи в реальном времени |
| `docker compose ps` | Список запущенных контейнеров |
| `docker images` | Список образов |
| `docker ps` | Список запущенных контейнеров |
| `docker exec -it lab5-app-1 sh` | Зайти внутрь контейнера app |
| `docker compose down -v` | Остановить + удалить тома (очистить БД) |

---

## Решение возможных проблем

| Проблема | Решение |
|---|---|
| **Порт 5000 занят** | Измените порт в `docker-compose.yml`: `"5001:5000"` |
| **Порт 5432 занят** | Измените порт в `docker-compose.yml`: `"5433:5432"` |
| **Ошибка подключения к БД** | Проверьте, что db контейнер запущен: `docker compose ps` |
| **Ошибка "docker: command not found"** | Установите Docker Desktop и перезапустите терминал |
| **WSL 2 не установлен** | Запустите в PowerShell: `wsl --install` |

---

## Загрузка на GitHub

### Шаг 1: Установить Git

Скачайте и установите Git: https://git-scm.com/

### Шаг 2: Создать репозиторий на GitHub

1. Зайдите на https://github.com
2. Нажмите зелёную кнопку **New**
3. Введите название, например `lab5-docker`
4. Нажмите **Create repository**
5. **НЕ** создавайте README, .gitignore или лицензию

### Шаг 3: Загрузить проект

```bash
# Перейти в папку проекта
cd C:\Users\onoe0\Desktop\лабы\lab5

# Инициализировать Git
git init

# Добавить все файлы
git add .

# Создать первый коммит
git commit -m "Initial commit: Lab 5 Docker project"

# Связать с удалённым репозиторием
git remote add origin https://github.com/ВАШ-ЛОГИН/lab5-docker.git

# Отправить файлы
git branch -M main
git push -u origin main
```
