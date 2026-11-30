{
 "cells": [],
 "metadata": {},
 "nbformat": 4,
 "nbformat_minor": 5
}
-- ============================================================================
-- 02. ANÁLISIS DE COSECHAS (VINTAGE) Y MOROSIDAD POR CUENTA Y SALDO
-- ============================================================================

WITH cartera_base AS (
    SELECT
        credito_id,
        strftime('%Y-%m', fecha_orig) AS cosecha,
        mob,
        saldo_insoluto,
        dias_mora,
        CASE WHEN dias_mora >= 30 THEN 1 ELSE 0 END AS es_mora_30plus,
        CASE WHEN dias_mora >= 60 THEN 1 ELSE 0 END AS es_mora_60plus,
        CASE WHEN dias_mora >= 60 THEN saldo_insoluto ELSE 0 END AS saldo_mora_60plus
    FROM pagos_mensuales
    WHERE mob BETWEEN 1 AND 12
),
resumen_vintage AS (
    SELECT
        cosecha,
        mob,
        COUNT(DISTINCT credito_id) AS creditos_activos,
        ROUND(SUM(saldo_insoluto), 2) AS saldo_total_mxn,
        ROUND(100.0 * SUM(es_mora_30plus) / NULLIF(COUNT(*), 0), 2) AS pct_cuentas_mora30,
        ROUND(100.0 * SUM(es_mora_60plus) / NULLIF(COUNT(*), 0), 2) AS pct_cuentas_mora60,
        ROUND(100.0 * SUM(saldo_mora_60plus) / NULLIF(SUM(saldo_insoluto), 0), 2) AS pct_saldo_mora60
    FROM cartera_base
    GROUP BY cosecha, mob
)
SELECT
    cosecha,
    mob,
    creditos_activos,
    saldo_total_mxn,
    pct_cuentas_mora30,
    pct_cuentas_mora60,
    pct_saldo_mora60,
    LAG(pct_saldo_mora60) OVER (PARTITION BY cosecha ORDER BY mob) AS pct_saldo_mora60_prev,
    ROUND(
        pct_saldo_mora60 - LAG(pct_saldo_mora60) OVER (PARTITION BY cosecha ORDER BY mob),
        2
    ) AS delta_mora60_pp
FROM resumen_vintage
ORDER BY cosecha, mob;
