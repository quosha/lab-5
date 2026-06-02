Write-Host "=== Лабораторная работа №5: Docker ===" -ForegroundColor Cyan
Write-Host "Запуск приложения Service Center (Flask + PostgreSQL)" -ForegroundColor Cyan
Write-Host ""

# Проверка Docker
try {
    $dockerVersion = docker --version
    Write-Host "[OK] Docker найден: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "[ОШИБКА] Docker не установлен! Установите Docker Desktop с https://www.docker.com/products/docker-desktop/" -ForegroundColor Red
    exit 1
}

# Проверка Docker Compose
try {
    $composeVersion = docker compose version
    Write-Host "[OK] Docker Compose найден: $composeVersion" -ForegroundColor Green
} catch {
    Write-Host "[ОШИБКА] Docker Compose не найден!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Сборка и запуск контейнеров..." -ForegroundColor Yellow
Write-Host "  - db: PostgreSQL 16 (порт 5432)" -ForegroundColor Gray
Write-Host "  - app: Flask-приложение (порт 5000)" -ForegroundColor Gray
Write-Host ""

# Сборка и запуск
docker compose up --build

# Если нужно остановить, используйте Ctrl+C или запустите: docker compose down
