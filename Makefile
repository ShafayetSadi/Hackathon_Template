UV_CACHE_DIR ?= /tmp/uv-cache
COMPOSE ?= docker compose -f docker-compose.dev.yml

.PHONY: up down logs build ps migrate-auth migrate-items migrate sync lock format lint typecheck test check add-service

up:
	$(COMPOSE) up

up-build:
	$(COMPOSE) up --build

down:
	$(COMPOSE) down -v

logs:
	$(COMPOSE) logs -f

build:
	$(COMPOSE) build

ps:
	$(COMPOSE) ps

migrate-auth:
	$(COMPOSE) exec auth-service alembic upgrade head

migrate-items:
	$(COMPOSE) exec item-service alembic upgrade head

migrate: migrate-auth migrate-items

add-service:
	@test -n "$(name)" || (echo "Usage: make add-service name=my-service" && exit 1)
	@sh scripts/add-service.sh "$(name)"

sync:
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv sync

lock:
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv lock

format:
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run ruff format .

lint:
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run ruff check .

typecheck:
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run ty check shared
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run --directory gateway ty check gateway
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run --directory services/auth_service ty check auth_service
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run --directory services/ai_agent_service ty check ai_agent_service
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run --directory services/item-service ty check app

test:
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run pytest tests

check:
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run ruff format --check .
	UV_CACHE_DIR=$(UV_CACHE_DIR) uv run ruff check .
	$(MAKE) typecheck
	$(MAKE) test
