{
 "cells": [],
 "metadata": {},
 "nbformat": 4,
 "nbformat_minor": 5
}
-- ============================================================================
-- 01. AUDITORÍA DE CALIDAD DE DATOS Y LIMPIEZA DE CARTERA (SQLite / DBeaver)
-- ============================================================================

-- 1. Detección de registros duplicados por crédito y fecha de corte
SELECT
    credito_id,
    fecha_corte,
    COUNT(*) AS repeticiones
FROM pagos_mensuales
GROUP BY credito_id, fecha_corte
HAVING COUNT(*) > 1;

-- 2. Deduplicación conservando el registro más reciente con ROW_NUMBER()
WITH base_rankeada AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY credito_id, fecha_corte
            ORDER BY saldo_insoluto DESC, dias_mora DESC
        ) AS rn
    FROM pagos_mensuales
)
SELECT
    credito_id,
    fecha_orig,
    fecha_corte,
    mob,
    saldo_insoluto,
    dias_mora
FROM base_rankeada
WHERE rn = 1;

-- 3. Validación de reglas de negocio (nulos, saldos negativos y mora inválida)
SELECT
    COUNT(*) AS total_registros,
    SUM(CASE WHEN saldo_insoluto IS NULL OR saldo_insoluto < 0 THEN 1 ELSE 0 END) AS err_saldo,
    SUM(CASE WHEN dias_mora IS NULL OR dias_mora < 0 THEN 1 ELSE 0 END) AS err_mora,
    SUM(CASE WHEN fecha_corte < fecha_orig THEN 1 ELSE 0 END) AS err_fechas
FROM pagos_mensuales;
