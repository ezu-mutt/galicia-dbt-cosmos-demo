from datetime import datetime
from airflow.decorators import dag
from airflow.providers.standard.operators.empty import EmptyOperator
from cosmos import DbtTaskGroup, ProjectConfig, RenderConfig
from include.constants import DBT_PROJECT_PATH, VENV_EXECUTION_CONFIG
from include.dag_params import get_date_params
from include.profiles import airflow_db


@dag(
    schedule="@hourly",
    start_date=datetime(2025, 12, 18),
    catchup=True,
    max_active_runs=1,
    params=get_date_params(),
    tags=["product"],
)
def dbt_lakehouse_product() -> None:
    """
    The simplest example of using Cosmos to render a dbt project as a TaskGroup.
    """
    start = EmptyOperator(task_id="start")

    dbt = DbtTaskGroup(
        group_id="dbt_lakehouse",
        render_config=RenderConfig(
            select=["tag:product"],
            exclude=["tag:end_to_end"],
        ),
        project_config=ProjectConfig(str(DBT_PROJECT_PATH)),
        profile_config=airflow_db,
        execution_config=VENV_EXECUTION_CONFIG,
        operator_args={
            "vars": (
                "{"
                '"data_interval_start": "'
                "{{ params.data_interval_start or (data_interval_start | ds) }}"
                '", "data_interval_end": "'
                "{{ params.data_interval_end or (data_interval_end | ds) }}"
                '"}'
            ),
            "install_deps": True,
            "dbt_cmd_flags": [
                "--no-use-colors",
                "--log-format=text",
            ],
        },
    )

    end = EmptyOperator(task_id="end")

    start >> dbt >> end


dbt_lakehouse_product()
