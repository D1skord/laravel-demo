# Laravel Docker Project

## 🚀 Quick Start (Recommended)

Мы используем `Makefile` для автоматизации рутинных задач. Чтобы развернуть проект с нуля:

### 1. Клонируйте репозиторий
```bash
git clone <repository-url>
cd <project-folder>
```

### 2. Запустите инициализацию
Эта команда сама создаст `.env`, настроит права (UID/GID), запустит контейнеры и выполнит миграции.

```bash
make init
```

Все! Проект доступен по адресу: http://localhost:8000

---

## 🛠 Ручная установка (если нет make)

Если вы не можете использовать `make`, выполните следующие шаги вручную:

1.  **Скопируйте конфиги:**
    ```bash
    cp .env.example .env
    cp docker-compose.override.yml.example docker-compose.override.yml
    ```

2.  **Настройте пользователя (Linux/macOS):**
    Узнайте свой ID (`id -u`) и группу (`id -g`) и пропишите их в `.env`:
    ```env
    UID=1000
    GID=1000
    ```
    *Это нужно, чтобы Docker создавал файлы от вашего имени, и у вас не было проблем с правами доступа.*

3.  **Запустите Docker:**
    ```bash
    docker-compose up -d
    ```

4.  **Установите зависимости и ключ:**
    ```bash
    docker-compose exec app composer install
    docker-compose exec app php artisan key:generate
    docker-compose exec app php artisan migrate
    ```

---

## 💡 Полезные команды

| Команда | Описание |
| :--- | :--- |
| `make up` | Запустить контейнеры |
| `make down` | Остановить контейнеры |
| `make shell` | Зайти в консоль контейнера (bash) |
| `make db-migrate` | Запустить миграции |
| `make db-fresh` | Пересоздать базу данных (fresh + seed) |
| `make logs` | Смотреть логи в реальном времени |

Полный список команд можно увидеть, набрав просто:
```bash
make
```