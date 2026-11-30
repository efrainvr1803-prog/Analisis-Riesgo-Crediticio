# 📊 Análisis Predictivo de Riesgo Crediticio (Modelo Logit)

## 🎯 Objetivo del Proyecto
Desarrollo de un modelo econométrico de Regresión Logística (**Logit**) para estimar la probabilidad de impago (cartera vencida) en solicitudes y perfiles crediticios, simulando un entorno de evaluación de riesgo bancario. El objetivo es identificar los factores sociodemográficos y financieros que inciden en la morosidad para apoyar la toma de decisiones de originación y control de riesgo.

## 🛠️ Herramientas Utilizadas
* **SQL (DBeaver):** Consulta, limpieza y filtrado de registros en base de datos relacional (`base_banco.db`).
* **R (RStudio):** Exploración estadística, preparación de variables y estimación del modelo Logit (`modelo_logit.R..R`).
* **Power BI / Visualización:** Análisis de concentración de riesgo y resumen visual (`dashboard_riesgo.png`).

## 📁 Estructura de la Carpeta
* `base_banco.db`: Base de datos utilizada para las consultas y extracción de información.
* `credit_risk_dataset.csv`: Conjunto de datos estructurado empleado para el análisis y modelado.
* `limpieza_datos.sql..sql`: Consultas y reglas de depuración aplicadas a los datos.
* `modelo_logit.R..R`: Script en R con el ajuste del modelo de regresión logística e interpretación de efectos.
* `dashboard_riesgo.png`: Captura del tablero de resultados y concentración de morosidad.

## 📈 Hallazgos Principales del Modelo
1. **Ingreso como factor determinante:** A mayor nivel de ingreso del solicitante, la probabilidad de caer en cartera vencida disminuye de manera estadísticamente significativa ($p < 2 \times 10^{-16}$).
2. **Monto del préstamo (Foco rojo):** Existe una relación directa entre el monto otorgado y la propensión al impago, concentrándose las mayores pérdidas o exposiciones operativas en los segmentos de mayor riesgo relativo (calificaciones C y D de la cartera).
3. **Tenencia de vivienda como señal de riesgo:** Los clientes que rentan vivienda presentan una morosidad más elevada (**21.8%**), en contraste con quienes son propietarios de vivienda (**7.4%**).
