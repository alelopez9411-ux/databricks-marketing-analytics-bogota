# Databricks Marketing Analytics — Bogotá & Chía

Pipeline end-to-end en **Databricks SQL** bajo arquitectura **Medallion (Bronze → Silver → Gold)** para analizar el rendimiento de campañas de marketing, adquisición y retención en Bogotá y Chía.

## Arquitectura Medallion

- **Bronze (`bronze_marketing_bogota`):** Ingesta de datos crudos de campañas y ventas sin alterar su estructura original.
- **Silver (`silver_marketing_bogota`):** Deduplicación con `ROW_NUMBER()`, estandarización de fechas (`TRY_TO_DATE` / `COALESCE`), limpieza de textos y conversión segura de tipos (`TRY_CAST`). Ver [`sql/01_bronze_to_silver.sql`](sql/01_bronze_to_silver.sql).
- **Gold (`gold_kpis_canal_zona`):** Normalización de zonas y canales (ej. unificación de tildes como `Chía` y `Usaquén`) y agregación de KPIs de negocio. Ver [`sql/02_silver_to_gold.sql`](sql/02_silver_to_gold.sql).

## KPIs calculados

- **CTR (%)**: `(clics * 100.0) / impresiones`
- **CPL (COP)**: `inversion_cop / leads_totales`
- **CAC (COP)**: `inversion_cop / ventas_cerradas`
- **ROAS**: `ingresos_cop / inversion_cop`
- **Tasa de Churn (%)**: porcentaje de registros marcados como `churn`

## Decisión analítica clave en visualización

En la visualización de **ROAS por canal** en Databricks (`Visualization.csv`), se utiliza **`AVG(roas)`** en lugar de `SUM(roas)` para evitar inflar artificialmente el retorno al sumar proporciones entre distintas zonas geográficas.

## Estructura del repositorio

```text
├── README.md
├── Visualization.csv
└── sql/
    ├── 01_bronze_to_silver.sql
    └── 02_silver_to_gold.sql
