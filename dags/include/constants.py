"Contains constants used in the DAGs"

from pathlib import Path

from cosmos import ExecutionConfig

DBT_PROJECT_PATH = Path("/opt/airflow") / "dbt_lakehouse_trino"

VENV_EXECUTION_CONFIG = ExecutionConfig(
    dbt_executable_path=str(Path("/opt/airflow/dbt_venv/bin/dbt"))
)
