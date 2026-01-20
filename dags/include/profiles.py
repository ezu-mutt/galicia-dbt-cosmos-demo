"Contains profile mappings used in the project"

from cosmos import ProfileConfig
from include.constants import DBT_PROJECT_PATH

airflow_db = ProfileConfig(
    profile_name="dbt_lakehouse_trino",
    target_name="dev_airflow",
    profiles_yml_filepath=DBT_PROJECT_PATH / "profiles.yml",
)
