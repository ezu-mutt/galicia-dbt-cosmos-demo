# Demo dbt + Airflow (Cosmos)

Este repositorio muestra un flujo completo con **dbt** orquestado por **Airflow** usando **Cosmos**, y un stack local con **Trino** como motor.

## Requisitos
- Docker y Docker Compose
- uv (gestión de dependencias Python)

## Instalación
```sh
uv sync
```

## Comandos de Make (servicios)
Flujo recomendado para levantar el stack y preparar datos locales.

```sh
just up-all
```
Levanta todo el stack: Trino + Airflow.

```sh
just clean-all
```
Limpia datos locales y borra schemas del metastore.

```sh
just init-dummy-data
```
Carga datos de ejemplo en `landing` y registra las tablas en Trino.

En caso de necesitar levantar servicios por separado, usar `just up-trino` y `just up-airflow`.

## Comandos de dbt
Estos comandos se ejecutan desde el root del repo de dbt (usan `uv`):

Los schemas se configuran vía `.env`:
- `LANDING_SCHEMA`
- `BRONZE_SCHEMA`
- `SILVER_SCHEMA`
- `GOLD_SCHEMA`

Para corridas end-to-end usa `.env.end_to_end`.

```sh
just dbt-build
```
Ejecuta todos los modelos.

```sh
cd dbt_lakehouse_trino
uv run dbt docs generate
```
Genera la documentación de dbt.

```sh
cd dbt_lakehouse_trino
uv run dbt docs serve --port 8083 --no-browser
```
Levanta el sitio de docs en `http://localhost:8083`.

```sh
cd dbt_lakehouse_trino
uv run dbt test --select gold_top_make_by_country_year
```
Ejecuta unit tests de dbt (por ejemplo, `gold_top_make_by_country_year`).

```sh
uv run sqlfluff fix dbt_lakehouse_trino
uv run sqlfluff lint dbt_lakehouse_trino
```
Formatea y valida SQL con SQLFluff (templater dbt).

### Ejecutar modelos individuales
Para correr un modelo puntual, usa `uv run dbt` dentro de `dbt_lakehouse_trino`.

```sh
cd dbt_lakehouse_trino
uv run dbt build --select silver_products
```

```sh
cd dbt_lakehouse_trino
uv run dbt build --select gold_top_make_by_country_year
```

```sh
cd dbt_lakehouse_trino
uv run dbt build --select +silver_products
```
Incluye dependencias upstream del modelo.

```sh
cd dbt_lakehouse_trino
uv run dbt build --select silver_products+
```
Incluye dependencias downstream del modelo.

### Ejecutar tests individuales
```sh
cd dbt_lakehouse_trino
uv run dbt test --select gold_top_make_by_country_year
```

### Corrida end-to-end con schemas aislados
Ejecuta el build solo de recursos `end_to_end` (y dependencias) usando un `.env`
alternativo para aislar schemas.

```sh
just dbt-end-to-end
```

## Apagar servicios
```sh
just down-all
```
Detiene y elimina contenedores del stack.

## Acceso a servicios

| Servicio | Puerto | Usuario | Password |
| --- | --- | --- | --- |
| Airflow | 8081 | airflow | airflow |
| Trino | 8082 | hive | (vacío) |
| dbt docs | 8083 | (N/A) | (N/A) |
