-- Capa Silver: deduplicación, estandarización de fechas y tipado de columnas
-- Origen: workspace.default.bronze_marketing_bogota

CREATE OR REPLACE TABLE workspace.default.silver_marketing_bogota AS
WITH deduplicada AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY ID_Campana, Fecha
      ORDER BY Fecha DESC
    ) AS rn
  FROM workspace.default.bronze_marketing_bogota
)
SELECT
  TRIM(ID_Campana) AS id_campana,
  COALESCE(
    TRY_TO_DATE(Fecha, 'yyyy-MM-dd'),
    TRY_TO_DATE(Fecha, 'dd/MM/yyyy'),
    TRY_TO_DATE(Fecha, 'MM-dd-yyyy'),
    TRY_TO_DATE(Fecha, 'yyyy/MM/dd')
  ) AS fecha,
  INITCAP(TRIM(Canal_Marketing)) AS canal_marketing,
  INITCAP(TRIM(Zona_Bogota)) AS zona_bogota,
  TRIM(Producto) AS producto,
  TRY_CAST(Impresiones AS INT) AS impresiones,
  TRY_CAST(Clics AS INT) AS clics,
  TRY_CAST(Leads_Totales AS INT) AS leads_totales,
  TRY_CAST(MQL AS INT) AS mql,
  TRY_CAST(Ventas_Cerradas AS INT) AS ventas_cerradas,
  TRY_CAST(REGEXP_REPLACE(Inversion_COP, '[^0-9.]', '') AS DOUBLE) AS inversion_cop,
  TRY_CAST(REGEXP_REPLACE(Ingresos_COP, '[^0-9.]', '') AS DOUBLE) AS ingresos_cop,
  INITCAP(TRIM(Estado_Cliente)) AS estado_cliente
FROM deduplicada
WHERE rn = 1;
