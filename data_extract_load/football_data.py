import argparse
from datetime import date, timedelta
import os
from pathlib import Path
import time
import dlt
import requests

# Går till skriptets mapp så dlt hittar .dlt/secrets.toml
os.chdir(Path(__file__).parent)

BASE_URL = "https://api.football-data.org/v4"

# Börjar med Premier League
COMPETITIONS = ["PL", "PD", "SA", "BL1", "FL1"]

SEASONS = [2023, 2024, 2025, 2026]

LOOKBACK_DAYS = 7

PAUSE_SECONDS = 6.5


def _get_matches(competition: str, params: dict, api_key: str) -> list[dict]:
    url = f"{BASE_URL}/competitions/{competition}/matches"
    headers = {"X-Auth-Token": api_key}
    response = requests.get(url, headers=headers, params=params, timeout=30)

    if response.status_code == 429:
        wait = int(response.headers.get("X-RequestCounter-Reset", 60)) + 1
        print(f"Minutgräns nådd, väntar {wait} s")
        time.sleep(wait)
        return _get_matches(competition, params, api_key)

    response.raise_for_status()
    return response.json().get("matches", [])


def _build_requests(mode: str, competitions: list[str]) -> list[tuple[str, dict]]:
    if mode == "full":
        return [
            (competition, {"season": season})
            for competition in competitions
            for season in SEASONS
        ]

    date_to = date.today()
    date_from = date_to - timedelta(days=LOOKBACK_DAYS)
    params = {"dateFrom": date_from.isoformat(), "dateTo": date_to.isoformat()}
    return [(competition, params) for competition in competitions]


@dlt.resource(table_name="matches", write_disposition="merge", primary_key="id")
def matches_resource(
    api_key: str,
    mode: str = "incremental",
    competitions: list[str] | None = None,
):
    for competition, params in _build_requests(mode, competitions or COMPETITIONS):
        matches = _get_matches(competition, params, api_key)
        print(f"{competition} {params}: {len(matches)} matcher")
        yield matches
        time.sleep(PAUSE_SECONDS)


# dlt.source krävs för Dagster, api key hämtas från sources.football_data
@dlt.source
def football_data_source(
    api_key: str = dlt.secrets.value,
    mode: str = "incremental",
):
    return matches_resource(api_key=api_key, mode=mode)


def run_pipeline(mode: str) -> None:
    pipeline = dlt.pipeline(
        pipeline_name="football_data",
        destination="snowflake",
        dataset_name="staging",
    )
    load_info = pipeline.run(football_data_source(mode=mode))
    print(load_info)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Laddar matcher från football-data.org till Snowflake")
    parser.add_argument("--full", action="store_true", help="Ladda alla säsonger i SEASONS")
    args = parser.parse_args()
    run_pipeline("full" if args.full else "incremental")