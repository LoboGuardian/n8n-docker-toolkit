.PHONY: help setup start stop restart logs clean backup restore shell status ps

# Variables
CONTAINER_NAME := n8n
VOLUME_NAME := n8n_data
IMAGE := docker.n8n.io/n8nio/n8n
PORT := 5678
BACKUP_DIR := ./backups

# Colors for output
COLOR_RESET := \033[0m
COLOR_GREEN := \033[32m
COLOR_YELLOW := \033[33m
COLOR_BLUE := \033[34m

# Shell configuration
SHELL := /bin/bash

help: ## Show this help message
	@echo -e "$(COLOR_BLUE)n8n Docker Management$(COLOR_RESET)"
	@echo ""
	@echo -e "$(COLOR_GREEN)Available commands:$(COLOR_RESET)"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[33m%-15s\033[0m %s\n", $$1, $$2}'

setup: ## Create volume and initial setup
	@echo -e "$(COLOR_GREEN)Creating n8n volume...$(COLOR_RESET)"
	@docker volume create $(VOLUME_NAME) || true
	@echo -e "$(COLOR_GREEN)Setup complete!$(COLOR_RESET)"

start: setup ## Start n8n container
	@echo -e "$(COLOR_GREEN)Starting n8n...$(COLOR_RESET)"
	@docker run -d --rm \
		--name $(CONTAINER_NAME) \
		-p $(PORT):5678 \
		-v $(VOLUME_NAME):/home/node/.n8n \
		$(IMAGE)
	@echo -e "$(COLOR_GREEN)n8n started at http://localhost:$(PORT)$(COLOR_RESET)"

start-dev: setup ## Start n8n in development mode with tunnel
	@echo -e "$(COLOR_GREEN)Starting n8n in development mode...$(COLOR_RESET)"
	@docker run -d --rm \
		--name $(CONTAINER_NAME) \
		-p $(PORT):5678 \
		-v $(VOLUME_NAME):/home/node/.n8n \
		-e N8N_TUNNELING_ENABLED=true \
		$(IMAGE)
	@echo -e "$(COLOR_GREEN)n8n started with tunnel enabled$(COLOR_RESET)"

stop: ## Stop n8n container
	@echo -e "$(COLOR_YELLOW)Stopping n8n...$(COLOR_RESET)"
	@docker stop $(CONTAINER_NAME) 2>/dev/null || true
	@echo -e "$(COLOR_GREEN)n8n stopped$(COLOR_RESET)"

restart: stop start ## Restart n8n container

logs: ## Show n8n logs (follow mode)
	@docker logs -f $(CONTAINER_NAME)

logs-tail: ## Show last 100 lines of logs
	@docker logs --tail 100 $(CONTAINER_NAME)

shell: ## Open shell in n8n container
	@docker exec -it $(CONTAINER_NAME) /bin/sh

status: ## Show container status
	@docker ps -a --filter "name=$(CONTAINER_NAME)" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

ps: status ## Alias for status

clean: stop ## Stop container and remove volume (WARNING: deletes all data)
	@echo -e "$(COLOR_YELLOW)WARNING: This will delete all n8n data!$(COLOR_RESET)"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker volume rm $(VOLUME_NAME) 2>/dev/null || true; \
		echo -e "$(COLOR_GREEN)Cleaned up$(COLOR_RESET)"; \
	else \
		echo -e "$(COLOR_YELLOW)Cancelled$(COLOR_RESET)"; \
	fi

backup: ## Backup n8n data
	@mkdir -p $(BACKUP_DIR)
	@BACKUP_FILE=$(BACKUP_DIR)/n8n_backup_$$(date +%Y%m%d_%H%M%S).tar.gz; \
	echo -e "$(COLOR_GREEN)Creating backup...$(COLOR_RESET)"; \
	docker run --rm \
		-v $(VOLUME_NAME):/data \
		-v $$(pwd)/$(BACKUP_DIR):/backup \
		alpine tar czf /backup/$$(basename $$BACKUP_FILE) -C /data .; \
	echo -e "$(COLOR_GREEN)Backup created: $$BACKUP_FILE$(COLOR_RESET)"

restore: ## Restore n8n data from latest backup
	@LATEST_BACKUP=$$(ls -t $(BACKUP_DIR)/n8n_backup_*.tar.gz 2>/dev/null | head -1); \
	if [ -z "$$LATEST_BACKUP" ]; then \
		echo -e "$(COLOR_YELLOW)No backup found in $(BACKUP_DIR)$(COLOR_RESET)"; \
		exit 1; \
	fi; \
	echo -e "$(COLOR_GREEN)Restoring from: $$LATEST_BACKUP$(COLOR_RESET)"; \
	docker run --rm \
		-v $(VOLUME_NAME):/data \
		-v $$(pwd)/$(BACKUP_DIR):/backup \
		alpine sh -c "rm -rf /data/* && tar xzf /backup/$$(basename $$LATEST_BACKUP) -C /data"; \
	echo -e "$(COLOR_GREEN)Restore complete$(COLOR_RESET)"

update: stop ## Update to latest n8n version
	@echo -e "$(COLOR_GREEN)Pulling latest n8n image...$(COLOR_RESET)"
	@docker pull $(IMAGE)
	@$(MAKE) start
	@echo -e "$(COLOR_GREEN)Update complete$(COLOR_RESET)"

inspect-volume: ## Inspect n8n volume
	@docker volume inspect $(VOLUME_NAME)

list-backups: ## List all available backups
	@echo -e "$(COLOR_BLUE)Available backups:$(COLOR_RESET)"
	@ls -lh $(BACKUP_DIR)/n8n_backup_*.tar.gz 2>/dev/null || echo "No backups found"

open: ## Open n8n in browser
	@echo -e "$(COLOR_GREEN)Opening n8n...$(COLOR_RESET)"
	@xdg-open http://localhost:$(PORT) 2>/dev/null || open http://localhost:$(PORT) 2>/dev/null || echo "Please open http://localhost:$(PORT) in your browser"
