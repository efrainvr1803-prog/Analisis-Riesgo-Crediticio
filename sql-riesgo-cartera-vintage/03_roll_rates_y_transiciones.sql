{
 "cells": [],
 "metadata": {},
 "nbformat": 4,
 "nbformat_minor": 5
}
-- ============================================================================
-- 03. MATRIZ DE TRANSICIÓN (ROLL RATES) ENTRE CUBETAS DE MORA
-- ============================================================================

WITH cubetas_mensuales AS (
    SELECT
        credito_id,
        fecha_corte,
        saldo_insoluto,
        CASE
            WHEN dias_mora = 0 THEN '0_Vigente'
            WHEN dias_mora BETWEEN 1 AND 29 THEN '1_Mora_1_29'
            WHEN dias_mora BETWEEN 30 AND 59 THEN '2_Mora_30_59'
            ELSE '3_Mora_60_mas'
        END AS cubeta_actual
    FROM pagos_mensuales
),
transiciones AS (
    SELECT
        credito_id,
        fecha_corte,
        saldo_insoluto,
        cubeta_actual,
        LEAD(cubeta_actual) OVER (
            PARTITION BY credito_id
            ORDER BY fecha_corte
        ) AS cubeta_siguiente
    FROM cubetas_mensuales
)
SELECT
    cubeta_actual,
    cubeta_siguiente,
    COUNT(*) AS cuentas,
    ROUND(SUM(saldo_insoluto), 2) AS saldo_transicion_mxn,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY cubeta_actual),
        2
    ) AS pct_transicion_cuentas
FROM transiciones
WHERE cubeta_siguiente IS NOT NULL
GROUP BY cubeta_actual, cubeta_siguiente
ORDER BY cubeta_actual, cubeta_siguiente;
