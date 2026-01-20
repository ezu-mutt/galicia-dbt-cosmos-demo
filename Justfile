set dotenv-load

default:
  @just --list

up-trino:
	docker compose -f docker-compose-trino.yml --env-file .env up -d

down-trino:
	docker compose -f docker-compose-trino.yml --env-file .env down -v

up-airflow:
	docker compose -f docker-compose-airflow.yml up airflow-init
	docker compose -f docker-compose-airflow.yml up --build -d

down-airflow:
	docker compose -f docker-compose-airflow.yml down -v

up-all: up-trino up-airflow

down-all: clean-all down-trino down-airflow

init-dummy-data:
	mkdir -p ./data/warehouse-dir
	cp -r ingestion/dummy_data/landing ./data
	docker exec trino trino --file /etc/trino/scripts/create_landing.sql

clean-all:
	rm -rf ./data/*
	- docker exec trino trino --execute "drop schema if exists hive.landing cascade"
	- docker exec trino trino --execute "drop schema if exists iceberg.bronze_iceberg cascade"
	- docker exec trino trino --execute "drop schema if exists iceberg.silver_iceberg cascade"
	- docker exec trino trino --execute "drop schema if exists iceberg.gold_iceberg cascade"

dbt-build *args:
	cd dbt_lakehouse_trino && uv run dbt build --exclude tag:end_to_end {{args}}

dbt-tests:
	cd dbt_lakehouse_trino && uv run dbt test

dbt-end-to-end:
	@. "{{justfile_directory()}}/.env.end_to_end"; \
		cd dbt_lakehouse_trino && \
		uv run dbt seed --full-refresh --select tag:end_to_end && \
		uv run dbt run --full-refresh --select +tag:end_to_end && \
		uv run dbt test --select tag:end_to_end --store-failures

sqlfluff:
	uv run sqlfluff fix dbt_lakehouse_trino

dbt-docs:
	cd dbt_lakehouse_trino && uv run dbt docs generate
	cd dbt_lakehouse_trino && uv run dbt docs serve --port 8083
