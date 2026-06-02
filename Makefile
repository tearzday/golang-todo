include .env

export PROJECT_ROOT=${shell pwd}

env-up:
	@docker compose up -d todoapp-postgres

env-down:
	@docker compose down todoapp-postgres

env-cleanup:
	@read -p "Очистить все данные в базе данных? (y/n) " ans; \
	if [ "$$ans" = "y" ]; then \
		docker compose down todoapp-postgres && \
		rm -rf out/pgdata && \
		echo "Данные в базе данных очищены."; \
	else \
		echo "Операция отменена."; \
	fi

env-port-forward:
	@docker compose up -d port-forwarder

env-port-forward-close:
	@docker compose down port-forwarder

migrate-create:
	@if [ -z "${seq}" ]; then \
		echo "Ошибка: переменная seq не установлена. Используйте 'make migrate-create seq=название_миграции'"; \
		exit 1; \
	fi;
	docker compose run --rm todoapp-postgres-migrate \
		create \
		-ext sql \
		-dir /migrations \
		-seq "${seq}"

migrate-up:
	@make migration-action action=up

migrate-down:
	@make migration-action action=down

migration-action:
	@if [ -z "${action}" ]; then \
    	echo "Ошибка: переменная action не установлена. Используйте 'make migration-action action=up|down'"; \
    	exit 1; \
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
    	-path /migrations \
    	-database "postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@todoapp-postgres:5432/${POSTGRES_DB}?sslmode=disable" \
    	${action}