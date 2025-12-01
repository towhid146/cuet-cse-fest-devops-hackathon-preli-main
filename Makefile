# Variables
DOCKER_COMPOSE_DEV = docker-compose -f docker/compose.development.yaml
DOCKER_COMPOSE_PROD = docker-compose -f docker/compose.production.yaml

# Colors for help message
YELLOW := \033[1;33m
NC := \033[0m # No Color

.PHONY: help setup build-dev up-dev down-dev build-prod up-prod down-prod logs test-api clean

help: ## Show this help message
	@echo "${YELLOW}Available commands:${NC}"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  ${YELLOW}%-15s${NC} %s\n", $$1, $$2}'

setup: ## Generate a default .env file if none exists
	@if [ ! -f .env ]; then \
		echo "Creating .env file with defaults..."; \
		echo "MONGO_INITDB_ROOT_USERNAME=root" > .env; \
		echo "MONGO_INITDB_ROOT_PASSWORD=example" >> .env; \
		echo "MONGO_URI=mongodb://root:example@mongo:27017/shop?authSource=admin" >> .env; \
		echo "MONGO_DATABASE=shop" >> .env; \
		echo "BACKEND_PORT=3847" >> .env; \
		echo "GATEWAY_PORT=5921" >> .env; \
		echo "NODE_ENV=production" >> .env; \
	fi

build-dev: setup ## Build development images
	$(DOCKER_COMPOSE_DEV) build

up-dev: setup ## Start development environment (with hot reload)
	$(DOCKER_COMPOSE_DEV) up

down-dev: ## Stop development environment
	$(DOCKER_COMPOSE_DEV) down

build-prod: setup ## Build production images (optimized)
	$(DOCKER_COMPOSE_PROD) build

up-prod: setup ## Start production environment (detached)
	$(DOCKER_COMPOSE_PROD) up -d

down-prod: ## Stop production environment
	$(DOCKER_COMPOSE_PROD) down

logs: ## Follow logs for development
	$(DOCKER_COMPOSE_DEV) logs -f

test-api: ## Run health check on the Gateway
	curl http://localhost:5921/health

clean: ## Remove all containers and volumes (Caution!)
	$(DOCKER_COMPOSE_DEV) down -v
	$(DOCKER_COMPOSE_PROD) down -v