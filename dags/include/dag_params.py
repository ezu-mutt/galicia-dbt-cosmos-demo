from airflow.models.param import Param


def get_date_params() -> dict[str, Param]:
    return {
        "data_interval_start": Param(
            default=None,
            type=["string", "null"],
            format="date",
            title="Fecha inicio (YYYY-MM-DD)",
            pattern=r"^\d{4}-\d{2}-\d{2}$",
            examples=["2025-12-19"],
        ),
        "data_interval_end": Param(
            default=None,
            type=["string", "null"],
            format="date",
            title="Fecha fin (YYYY-MM-DD)",
            pattern=r"^\d{4}-\d{2}-\d{2}$",
            examples=["2025-12-20"],
        ),
    }
