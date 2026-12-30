-- Capa Gold: normalización de zonas/canales y cálculo de KPIs ejecutivos
-- Origen: workspace.default.silver_marketing_bogota

CREATE OR REPLACE TABLE workspace.default.gold_kpis_canal_zona AS
WITH base_normalizada AS (
  SELECT
    *,
    CASE
      WHEN LOWER(zona_bogota) LIKE 'chia%' THEN 'Chía'
      WHEN LOWER(zona_bogota) LIKE 'usaquen%' THEN 'Usaquén'
      WHEN LOWER(zona_bogota) LIKE 'bogota%' THEN 'Bogotá - Norte'
      WHEN zona_bogota IS NULL THEN 'Sin Zona'
      ELSE zona_bogota
    END AS zona_limpia,
    CASE
      WHEN LOWER(canal_marketing) = 'email' THEN 'Email Marketing'
      ELSE canal_marketing
    END AS canal_limpio
  FROM workspace.default.silver_marketing_bogota
)
SELECT
  canal_limpio AS canal_marketing,
  zona_limpia AS zona_bogota,
  COUNT(*) AS total_campanas,
  SUM(impresiones) AS total_impresiones,
  SUM(clics) AS total_clics,
  SUM(leads_totales) AS total_leads,
  SUM(ventas_cerradas) AS total_ventas,
  ROUND(SUM(inversion_cop), 0) AS inversion_total_cop,
  ROUND(SUM(ingresos_cop), 0) AS ingresos_totales_cop,
  ROUND(SUM(clics) * 100.0 / NULLIF(SUM(impresiones), 0), 2) AS ctr_pct,
  ROUND(SUM(inversion_cop) / NULLIF(SUM(leads_totales), 0), 0) AS cpl_cop,
  ROUND(SUM(inversion_cop) / NULLIF(SUM(ventas_cerradas), 0), 0) AS cac_cop,
  ROUND(SUM(ingresos_cop) / NULLIF(SUM(inversion_cop), 0), 2) AS roas,
  ROUND(SUM(CASE WHEN LOWER(estado_cliente) = 'churn' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS tasa_churn_pct
FROM base_normalizada
GROUP BY canal_limpio, zona_limpia
ORDER BY roas DESC;
