"""Simulação do ambiente de dados da aula.

Este arquivo faz o papel de dois sistemas que o time de dados NÃO controla:

1. o **sistema de origem**, que entrega um arquivo CSV por dia com as viagens
   do dia anterior;
2. o **agendador** (o "Airflow" da empresa), que dispara o job de carga toda
   manhã às 6h.

Para a aula, finja que ele é uma caixa-preta: os incidentes do mês estão
escritos aqui embaixo, e a graça é descobri-los com SQL. O gabarito só é
aberto no fim do notebook.
"""

from pathlib import Path

import numpy as np
import pandas as pd

SEED = 42
MONTH_DAYS = pd.date_range("2016-12-01", "2016-12-31", freq="D").date

# Gabarito: o que deu errado em cada dia (descrição em pt-BR, é texto de aula).
INCIDENTS = {
    "2016-12-13": "carga duplicada: o job rodou duas vezes (retentativa)",
    "2016-12-15": "gorjeta zerada: a origem parou de enviar tip_amount",
    "2016-12-17": "arquivo não chegou (a origem reenviou depois)",
    "2016-12-20": "valores em centavos: tip, tolls e total multiplicados por 100",
    "2016-12-22": "zona de embarque nula em 30% das viagens",
    "2016-12-28": "arquivo cortado: só as viagens até 11h59",
}

COLUMNS = [
    "trip_id", "vendor_id", "pickup_at", "dropoff_at", "pickup_zone_id",
    "dropoff_zone_id", "passenger_count", "rate_code_id", "tip_amount",
    "tolls_amount", "total_amount",
]
MONEY = ["tip_amount", "tolls_amount", "total_amount"]


def prepare_trips(raw: pd.DataFrame) -> pd.DataFrame:
    """Converte o dataset do OpenML no formato que a origem exporta.

    O OpenML guarda dia, hora e minuto em colunas separadas; aqui elas
    voltam a ser timestamps. Corridas que embarcam em 31/12 e desembarcam
    no dia 1 terminaram em janeiro de 2017.
    """
    df = raw.copy()
    pickup = pd.to_datetime(dict(
        year=2016, month=12,
        day=df["lpep_pickup_datetime_day"],
        hour=df["lpep_pickup_datetime_hour"],
        minute=df["lpep_pickup_datetime_minute"],
    ))
    crosses_month = (df["lpep_dropoff_datetime_day"]
                     < df["lpep_pickup_datetime_day"])
    dropoff = pd.to_datetime(dict(
        year=np.where(crosses_month, 2017, 2016),
        month=np.where(crosses_month, 1, 12),
        day=df["lpep_dropoff_datetime_day"],
        hour=df["lpep_dropoff_datetime_hour"],
        minute=df["lpep_dropoff_datetime_minute"],
    ))
    out = pd.DataFrame({
        "vendor_id": df["VendorID"].astype(int),
        "pickup_at": pickup,
        "dropoff_at": dropoff,
        "pickup_zone_id": df["PULocationID"].astype(int),
        "dropoff_zone_id": df["DOLocationID"].astype(int),
        "passenger_count": df["passenger_count"].astype(int),
        "rate_code_id": df["RatecodeID"].astype(int),
        "tip_amount": df["tip_amount"],
        "tolls_amount": df["tolls_amount"],
        "total_amount": df["total_amount"],
    })
    # A origem numera as viagens em ordem de embarque.
    out = out.sort_values("pickup_at", kind="stable").reset_index(drop=True)
    out.insert(0, "trip_id", np.arange(1, len(out) + 1))
    out["pickup_zone_id"] = out["pickup_zone_id"].astype("Int64")
    return out[COLUMNS]


def _file_path(folder: Path, day) -> Path:
    return Path(folder) / f"trips_{day}.csv"


def _write(day_df: pd.DataFrame, folder: Path, day) -> None:
    day_df.to_csv(_file_path(folder, day), index=False,
                  date_format="%Y-%m-%d %H:%M:%S")


def deliver_month(trips: pd.DataFrame, folder) -> list:
    """Escreve os arquivos do mês como a origem os entregou (com os incidentes)."""
    folder = Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    for old in folder.glob("trips_*.csv"):
        old.unlink()
    rng = np.random.default_rng(SEED)
    day_of = trips["pickup_at"].dt.date
    delivered = []
    for day in MONTH_DAYS:
        df = trips[day_of == day].copy()
        key = str(day)
        if key == "2016-12-15":
            df["total_amount"] = (df["total_amount"] - df["tip_amount"]).round(2)
            df["tip_amount"] = 0.0
        elif key == "2016-12-17":
            continue  # nenhum arquivo neste dia
        elif key == "2016-12-20":
            for col in MONEY:
                df[col] = (df[col] * 100).round().astype(int)
        elif key == "2016-12-22":
            hit = rng.random(len(df)) < 0.30
            df.loc[hit, "pickup_zone_id"] = pd.NA
        elif key == "2016-12-28":
            df = df[df["pickup_at"].dt.hour < 12]
        _write(df, folder, day)
        delivered.append(key)
    return delivered


def redeliver(trips: pd.DataFrame, folder, days) -> list:
    """A origem reenvia os arquivos corrigidos (ou atrasados) desses dias."""
    day_of = trips["pickup_at"].dt.date
    written = []
    for key in days:
        day = pd.Timestamp(key).date()
        _write(trips[day_of == day], folder, day)
        written.append(str(day))
    return written


def run_schedule() -> pd.DataFrame:
    """O log do agendador: uma execução por dia, às 6h do dia seguinte.

    Em 14/12, a primeira tentativa de carregar o dia 13 gravou os dados e
    depois estourou o tempo; o agendador tentou de novo às 6h40.
    """
    rows = []
    for day in MONTH_DAYS:
        ran_at = pd.Timestamp(day) + pd.Timedelta(days=1, hours=6)
        rows.append((str(day), 1, ran_at))
        if str(day) == "2016-12-13":
            rows.append((str(day), 2, ran_at + pd.Timedelta(minutes=40)))
    return pd.DataFrame(rows, columns=["file_date", "attempt", "ran_at"])
