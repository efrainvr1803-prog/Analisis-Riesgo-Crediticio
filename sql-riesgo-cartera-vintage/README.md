# Análisis de Riesgo de Cartera: Cosechas (Vintage) y Roll Rates

Proyecto de análisis de riesgo crediticio en **SQLite**, **DBeaver** y **Python (`pandas` / `sqlite3`)** orientado a auditar la calidad de datos, medir el deterioro de cartera por antigüedad (`MOB`) y evaluar las transiciones mensuales entre cubetas de mora.

* Estructura del proyecto
- `01_limpieza_y_calidad_datos.sql`: detección de duplicados (`GROUP BY` / `HAVING`), deduplicación con `ROW_NUMBER()` y validación de reglas de negocio (`saldo_insoluto`, `dias_mora` y consistencia de fechas).
- `02_cosechas_vintage_y_mora.sql`: construcción de cosechas (`YYYY-MM`), cálculo de morosidad a 30+ y 60+ días por cuenta y por saldo, y variación mes a mes en puntos porcentuales (`delta_mora60_pp` con `LAG()`).
- `03_roll_rates_y_transiciones.sql`: clasificación en cubetas (`0_Vigente`, `1_Mora_1_29`, `2_Mora_30_59`, `3_Mora_60_mas`), proyección del siguiente estado con `LEAD()` y cálculo de tasas de transición por cuentas y saldo.
- `analisis_riesgo.py` / notebook: extracción desde `base_banco.db` (16 registros de `pagos_mensuales`, créditos `101`–`105`), cálculo en Python y exportación a `resumen_vintage.csv` y `matriz_roll_rates.csv`.

## Principales resultados (base de prueba: 16 registros)
- **Calidad de datos:** 16 registros validados con `0` errores en saldo, mora y fechas.
- **Deterioro por cosecha:**
  - `2024-08` (`MOB 4`): alcanza `20,400.0` de saldo en mora 60+ sobre `35,700.0` de saldo total (`50.0%` de cuentas en mora 60+).
  - `2024-09` (`MOB 3`): alcanza `31,500.0` de saldo en mora 60+ sobre `45,000.0` de saldo total (`50.0%` de cuentas en mora 60+).
- **Roll rates y curas:**
  - De `1_Mora_1_29` a `2_Mora_30_59`: `100.00%` (2 cuentas, `57,800.0`).
  - De `2_Mora_30_59` a `3_Mora_60_mas`: `66.67%` (2 cuentas, `54,850.0`), mientras `33.33%` (1 cuenta, `14,250.0`) se cura a `0_Vigente`.

## Cómo reproducir
1. Crear y poblar la tabla `pagos_mensuales` en `base_banco.db`.
2. Ejecutar los scripts SQL en DBeaver (`01` → `02` → `03`) o correr el script en Python para generar `resumen_vintage.csv` y `matriz_roll_rates.csv`.
