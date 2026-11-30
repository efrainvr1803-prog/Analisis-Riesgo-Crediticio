import sqlite3
from pathlib import Path
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "base_banco.db"

# 1. Crear y poblar tabla pagos_mensuales (16 registros, créditos 101 - 105)
registros = [
    (101, "2024-05", "2024-08", 4, 12000.0, 65),
    (101, "2024-05", "2024-09", 5, 11500.0, 70),
    (101, "2024-05", "2024-10", 6, 11000.0, 75),
    (102, "2024-05", "2024-08", 4, 9000.0, 45),
    (102, "2024-05", "2024-09", 5, 8500.0, 35),
    (102, "2024-05", "2024-10", 6, 8000.0, 10),
    (103, "2024-06", "2024-08", 2, 10000.0, 0),
    (103, "2024-06", "2024-09", 3, 9800.0, 15),
    (103, "2024-06", "2024-10", 4, 9500.0, 40),
    (104, "2024-06", "2024-09", 3, 14250.0, 45),
    (104, "2024-06", "2024-10", 4, 14250.0, 0),
    (105, "2024-06", "2024-09", 3, 15000.0, 62),
    (105, "2024-06", "2024-10", 4, 15000.0, 68),
    (101, "2024-05", "2024-07", 3, 12500.0, 35),
    (102, "2024-05", "2024-07", 3, 9500.0, 20),
    (103, "2024-06", "2024-07", 1, 10200.0, 0),
]

conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()
cur.execute("""
CREATE TABLE IF NOT EXISTS pagos_mensuales (
    credito_id INTEGER,
    cosecha TEXT,
    mes_corte TEXT,
    mob INTEGER,
    saldo_insoluto REAL,
    dias_mora INTEGER
)
""")
cur.execute("DELETE FROM pagos_mensuales")
cur.executemany(
    "INSERT INTO pagos_mensuales (credito_id, cosecha, mes_corte, mob, saldo_insoluto, dias_mora) VALUES (?, ?, ?, ?, ?, ?)",
    registros,
)
conn.commit()

df = pd.read_sql_query("SELECT * FROM pagos_mensuales", conn)
conn.close()

# 2. Cubeta de mora
def clasifica_mora(dias: int) -> str:
    if dias <= 0:
        return "0_Vigente"
    elif dias <= 29:
        return "1_Mora_1_29"
    elif dias <= 59:
        return "2_Mora_30_59"
    else:
        return "3_Mora_60_mas"

df["cubeta_mora"] = df["dias_mora"].apply(clasifica_mora)
df["mora_30_mas"] = (df["dias_mora"] >= 30).astype(int)
df["mora_60_mas"] = (df["dias_mora"] >= 60).astype(int)
df["saldo_mora_30_mas"] = df["saldo_insoluto"] * df["mora_30_mas"]
df["saldo_mora_60_mas"] = df["saldo_insoluto"] * df["mora_60_mas"]

# 3. Resumen de cosechas (Vintage) -> resumen_vintage.csv
resumen_vintage = (
    df.groupby(["cosecha", "mob"], as_index=False)
    .agg(
        cuentas=("credito_id", "count"),
        saldo_total=("saldo_insoluto", "sum"),
        saldo_mora_30_mas=("saldo_mora_30_mas", "sum"),
        saldo_mora_60_mas=("saldo_mora_60_mas", "sum"),
        pct_cuentas_mora_30_mas=("mora_30_mas", "mean"),
        pct_cuentas_mora_60_mas=("mora_60_mas", "mean"),
    )
)
resumen_vintage["pct_saldo_mora_30_mas"] = (
    resumen_vintage["saldo_mora_30_mas"] / resumen_vintage["saldo_total"]
)
resumen_vintage["pct_saldo_mora_60_mas"] = (
    resumen_vintage["saldo_mora_60_mas"] / resumen_vintage["saldo_total"]
)
resumen_vintage.to_csv(BASE_DIR / "resumen_vintage.csv", index=False)

# 4. Roll rates (transición entre cortes consecutivos por crédito) -> matriz_roll_rates.csv
df_ord = df.sort_values(["credito_id", "mes_corte"]).copy()
df_ord["estado_siguiente"] = df_ord.groupby("credito_id")["cubeta_mora"].shift(-1)
trans = df_ord.dropna(subset=["estado_siguiente"])

matriz_roll = (
    trans.groupby(["cubeta_mora", "estado_siguiente"], as_index=False)
    .agg(
        cuentas=("credito_id", "count"),
        saldo_insoluto=("saldo_insoluto", "sum"),
    )
)
totales_origen = matriz_roll.groupby("cubeta_mora")["cuentas"].transform("sum")
matriz_roll["roll_rate_cuentas"] = matriz_roll["cuentas"] / totales_origen
matriz_roll.to_csv(BASE_DIR / "matriz_roll_rates.csv", index=False)

print("Listo: base_banco.db, resumen_vintage.csv y matriz_roll_rates.csv generados.")