# Скрипт для инициализации Git и загрузки на GitHub
# Перед запуском:
#   1. Установите Git: https://git-scm.com/
#   2. Создайте пустой репозиторий на GitHub (без README, .gitignore)
#   3. Укажите ниже URL вашего репозитория

$repoUrl = "https://github.com/ВАШ-ЛОГИН/lab5-docker.git"  # ← ИЗМЕНИТЕ

# ---------- Дальше ничего менять не нужно ----------

Write-Host "Инициализация Git-репозитория..." -ForegroundColor Cyan

# Проверка Git
try {
    git --version | Out-Null
} catch {
    Write-Host "[ОШИБКА] Git не установлен! Установите с https://git-scm.com/" -ForegroundColor Red
    exit 1
}

# Инициализация
git init
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка git init" -ForegroundColor Red; exit 1 }

git add .
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка git add" -ForegroundColor Red; exit 1 }

git commit -m "Initial commit: Lab 5 Docker (Flask + PostgreSQL)"
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка git commit" -ForegroundColor Red; exit 1 }

git remote add origin $repoUrl
if ($LASTEXITCODE -ne 0) { Write-Host "Ошибка git remote" -ForegroundColor Red; exit 1 }

git branch -M main
git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] Проект успешно загружен на GitHub!" -ForegroundColor Green
    Write-Host "Репозиторий: $repoUrl" -ForegroundColor Green
} else {
    Write-Host "[ОШИБКА] Не удалось запушить. Проверьте URL и права доступа." -ForegroundColor Red
}
