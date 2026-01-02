# ╔═══════════════════════════════════════════════════════════════╗
# ║           Laravel Docker Development Makefile                 ║
# ║              Simple commands for quick workflow                ║
# ╚═══════════════════════════════════════════════════════════════╝

# ANSI Colors
RED     := \033[0;31m
GREEN   := \033[0;32m
YELLOW  := \033[0;33m
BLUE    := \033[0;34m
MAGENTA := \033[0;35m
CYAN    := \033[0;36m
WHITE   := \033[0;37m
RESET   := \033[0m

# Icons
ICON_UP      := ⬆️
ICON_DOWN    := ⬇️
ICON_REFRESH := 🔄
ICON_BUILD   := 🔨
ICON_TRASH   := 🗑️
ICON_BOOK    := 📖
ICON_CHECK   := ✅
ICON_WARN    := ⚠️
ICON_ROCKET  := 🚀
ICON_SHELL   := 💻
ICON_DB      := 🗄️

.PHONY: help up down restart build shell migrate seed fresh stop logs

# ═══════════════════════════════════════════════════════════════

help: ## Display help menu
	@echo "\n$(BLUE)╔════════════════════════════════════════════════════════╗$(RESET)"
	@echo "$(BLUE)║$(RESET)    $(MAGENTA)Laravel Docker Development Commands$(RESET)         $(BLUE)║$(RESET)"
	@echo "$(BLUE)╚════════════════════════════════════════════════════════╝$(RESET)\n"
	@echo "$(CYAN)📋 Core Commands:$(RESET)"
	@awk 'BEGIN {FS = "##"} /^[a-z\-]+: ##/ {printf "   $(YELLOW)%-20s$(RESET) %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo "\n$(CYAN)🔧 Database Commands:$(RESET)"
	@awk 'BEGIN {FS = "##"} /^db\-[a-z\-]+: ##/ {printf "   $(YELLOW)%-20s$(RESET) %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo "\n$(CYAN)🧹 Utility Commands:$(RESET)"
	@awk 'BEGIN {FS = "##"} /^clean[a-z\-]*: ##/ {printf "   $(YELLOW)%-20s$(RESET) %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo "\n$(BLUE)═══════════════════════════════════════════════════════$(RESET)\n"

# ═══════════════════════════════════════════════════════════════
# 🚀 CORE COMMANDS
# ═══════════════════════════════════════════════════════════════

init: ## $(ICON_ROCKET) Initialize project (First run)
	@echo "$(BLUE)$(ICON_ROCKET) Initializing project...$(RESET)"
	@if [ ! -f .env ]; then \
		echo "$(YELLOW)Creating .env file...$(RESET)"; \
		cp .env.example .env; \
	fi
	@if [ ! -f docker-compose.override.yml ]; then \
		echo "$(YELLOW)Creating docker-compose.override.yml...$(RESET)"; \
		cp docker-compose.override.yml.example docker-compose.override.yml; \
	fi
	@echo "$(YELLOW)Configuring user permissions...$(RESET)"
	@if ! grep -q "UID=" .env; then \
		echo "UID=$(shell id -u)" >> .env; \
		echo "GID=$(shell id -g)" >> .env; \
	fi
	@echo "$(GREEN)$(ICON_CHECK) Environment configured$(RESET)"
	@$(MAKE) up
	@echo "$(YELLOW)Generating application key...$(RESET)"
	@docker compose exec app php artisan key:generate
	@echo "$(YELLOW)Running migrations...$(RESET)"
	@docker compose exec app php artisan migrate
	@echo "$(GREEN)$(ICON_CHECK) Project initialized successfully!$(RESET)"
	@echo "$(CYAN)Open http://localhost:8000 to see your app.$(RESET)\n"

up: ## $(ICON_UP) Start all containers
	@echo "$(GREEN)$(ICON_UP) Starting containers...$(RESET)"
	@docker compose up -d
	@echo "$(GREEN)$(ICON_CHECK) Containers running at $(CYAN)http://localhost:8000$(RESET)\n"

down: ## $(ICON_DOWN) Stop all containers
	@echo "$(YELLOW)$(ICON_DOWN) Stopping containers...$(RESET)"
	@docker compose down
	@echo "$(GREEN)$(ICON_CHECK) Containers stopped\n"

restart: ## $(ICON_REFRESH) Restart all containers
	@echo "$(YELLOW)$(ICON_REFRESH) Restarting containers...$(RESET)"
	@docker compose restart
	@echo "$(GREEN)$(ICON_CHECK) Containers restarted\n"

build: ## $(ICON_BUILD) Build Docker images
	@echo "$(BLUE)$(ICON_BUILD) Building Docker images...$(RESET)"
	@docker compose build
	@echo "$(GREEN)$(ICON_CHECK) Build complete\n"

stop: ## Stop containers without removing them
	@echo "$(YELLOW)Stopping containers...$(RESET)"
	@docker compose stop
	@echo "$(GREEN)$(ICON_CHECK) Containers paused\n"

logs: ## View container logs (live)
	@echo "$(CYAN)$(ICON_BOOK) Showing live logs (Ctrl+C to exit)...$(RESET)\n"
	@docker compose logs -f

shell: ## $(ICON_SHELL) Open bash in app container
	@echo "$(CYAN)$(ICON_SHELL) Entering container shell...$(RESET)"
	@docker compose exec app bash

# ═══════════════════════════════════════════════════════════════
# 🗄️ DATABASE COMMANDS
# ═══════════════════════════════════════════════════════════════

db-migrate: ## $(ICON_DB) Run database migrations
	@echo "$(BLUE)$(ICON_DB) Running migrations...$(RESET)"
	@docker compose exec app php artisan migrate
	@echo "$(GREEN)$(ICON_CHECK) Migrations complete\n"

db-seed: ## Seed database with test data
	@echo "$(BLUE)$(ICON_DB) Seeding database...$(RESET)"
	@docker compose exec app php artisan db:seed
	@echo "$(GREEN)$(ICON_CHECK) Database seeded\n"

db-fresh: ## $(ICON_REFRESH) Reset database (migrate + seed)
	@echo "$(RED)$(ICON_WARN) Resetting database...$(RESET)"
	@docker compose exec app php artisan migrate:fresh --seed
	@echo "$(GREEN)$(ICON_CHECK) Database reset complete\n"

db-rollback: ## Rollback last migration
	@echo "$(YELLOW)Rollback migration...$(RESET)"
	@docker compose exec app php artisan migrate:rollback
	@echo "$(GREEN)$(ICON_CHECK) Rollback complete\n"

# ═══════════════════════════════════════════════════════════════
# 🧹 UTILITY & CLEANUP
# ═══════════════════════════════════════════════════════════════

clean: ## $(ICON_TRASH) Remove containers and volumes
	@echo "$(RED)$(ICON_TRASH) Cleaning up containers and volumes...$(RESET)"
	@docker compose down -v
	@echo "$(GREEN)$(ICON_CHECK) Cleanup complete\n"

clean-logs: ## Clear Laravel logs
	@echo "$(YELLOW)Clearing logs...$(RESET)"
	@docker compose exec app bash -c "rm -f storage/logs/*.log"
	@echo "$(GREEN)$(ICON_CHECK) Logs cleared\n"

clean-cache: ## Clear application cache
	@echo "$(YELLOW)Clearing cache...$(RESET)"
	@docker compose exec app php artisan cache:clear
	@docker compose exec app php artisan config:clear
	@echo "$(GREEN)$(ICON_CHECK) Cache cleared\n"

# ═══════════════════════════════════════════════════════════════
# 🔨 DEVELOPMENT HELPERS
# ═══════════════════════════════════════════════════════════════

tinker: ## Open Laravel Tinker (interactive shell)
	@docker compose exec app php artisan tinker

route-list: ## Show all registered routes
	@docker compose exec app php artisan route:list

make-model: ## Create new model (usage: make make-model NAME=Post)
	@docker compose exec app php artisan make:model $(NAME) -m

make-controller: ## Create new controller (usage: make make-controller NAME=PostController)
	@docker compose exec app php artisan make:controller $(NAME) --api

test: ## Run PHPUnit tests
	@echo "$(BLUE)Running tests...$(RESET)"
	@docker compose exec app php artisan test

key-generate: ## Generate APP_KEY
	@echo "$(BLUE)Generating APP_KEY...$(RESET)"
	@docker compose exec app php artisan key:generate
	@echo "$(GREEN)$(ICON_CHECK) APP_KEY generated\n"

# ═══════════════════════════════════════════════════════════════
# 📋 INFO COMMANDS
# ═══════════════════════════════════════════════════════════════

info: ## Show Docker containers status
	@echo "$(CYAN)╔════════════════════════════════════════╗$(RESET)"
	@echo "$(CYAN)║$(RESET)    $(MAGENTA)Container Status$(RESET)              $(CYAN)║$(RESET)"
	@echo "$(CYAN)╚════════════════════════════════════════╝$(RESET)\n"
	@docker compose ps
	@echo "\n"

version: ## Show versions
	@echo "$(CYAN)📦 Versions:$(RESET)"
	@echo "  $(YELLOW)Docker:$(RESET)    $$(docker --version)"
	@echo "  $(YELLOW)Compose:$(RESET)   $$(docker compose version | head -1)"
	@echo ""

# ═══════════════════════════════════════════════════════════════

.DEFAULT_GOAL := help
