# 📊 Análisis de Riesgo Crediticio — Portafolio de Proyectos

Repositorio de analítica de datos, econometría aplicada y modelado de riesgo crediticio desarrollado por **Efraín Velasco Rojas** (Licenciatura en Economía, UAM Azcapotzalco). Reúne tres módulos independientes orientados a la evaluación de impago, construcción de *scorecards*, seguimiento de cosechas (*vintage*), matrices de transición (*roll rates*) y estimación de pérdida esperada.

## 📁 Estructura del Repositorio

* **[`modelo-logit-riesgo/`](modelo-logit-riesgo/)**: Estimación de un modelo econométrico de Regresión Logística (**Logit**) para evaluar la probabilidad de cartera vencida a partir de variables financieras y sociodemográficas (ingreso, monto del préstamo y tenencia de vivienda), apoyado en SQLite/DBeaver, R y visualización (`dashboard_riesgo.png`).
* **[`riesgo-credito-scorecard-python/`](riesgo-credito-scorecard-python/)**: Desarrollo y validación en Python y Jupyter Notebooks de un *scorecard* basado en *Weight of Evidence* (`WOE` / `IV`) y regresión logística, escalamiento a puntos (`PDO`), métricas de discriminación y estabilidad (`ROC-AUC`, `Gini`, `KS`, `PSI`), análisis *Vintage* y *Roll Rates*, cálculo de Pérdida Esperada ($EL = PD \times LGD \times EAD$) y validación *Train/Test* y *Out-of-Time*.
* **[`sql-riesgo-cartera-vintage/`](sql-riesgo-cartera-vintage/)**: Auditoría de calidad de datos, construcción de cosechas por antigüedad (`MOB`), cálculo de morosidad a 30+ y 60+ días y evaluación de transiciones entre cubetas de mora (*roll rates*) mediante scripts SQL (`SQLite` / `DBeaver`) y automatización en Python (`pandas` / `sqlite3`) con exportación a CSV.

## 🛠️ Stack Técnico
* **Lenguajes y entornos:** Python (`pandas`, `sqlite3`, Jupyter Notebooks), R, SQL.
* **Bases de datos y herramientas:** SQLite, DBeaver, Git / GitHub, Power BI / Excel.

## 👤 Autor
**Efraín Velasco Rojas** — Licenciatura en Economía (Economía Aplicada), UAM Azcapotzalco.
