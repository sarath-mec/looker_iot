--=====================================================================================================
--
CREATE SCHEMA IF NOT EXISTS `looker_apis`
OPTIONS ( description = 'Looker Schema in `us-central1` for Tables using Remote Cloud Function API Call', location = 'us-central1');
--
--=====================================================================================================
--
-- https://cloud.google.com/bigquery/docs/remote-functions#create_a_remote_function
-- Create the Cloud Function & External Connection & IAM Access
-- bq mk --connection --location=us-central1 --project_id=<project_id> --connection_type=CLOUD_RESOURCE cloud_function_connection
--
CREATE OR REPLACE FUNCTION `looker_apis.grafana_uptime_data`(reports STRING, periods STRING)
  RETURNS JSON
REMOTE WITH CONNECTION `us-central1.cloud_function_connection`
OPTIONS ( endpoint = 'https://us-central1-<project_id>.cloudfunctions.net/grafana_uptime_data',
          max_batching_rows = 0,
          description = 'Remote Cloud Function Invoking Grafana API to get JSON Data for different Reports & Periods' );
--
--=====================================================================================================
--
-- View for All Metrics
--
CREATE OR REPLACE VIEW `looker_apis.grafana_uptime_metrics`
AS
SELECT
  SAFE.STRING(data.report) AS report,
  SAFE.STRING(data.period) AS period,
  CAST(REPLACE(SAFE.STRING(data.period), 'd', '') AS INT64) AS period_days,
  SAFE_CAST(JSON_EXTRACT_SCALAR(data, '$.uptime') AS BIGNUMERIC) AS uptime
FROM UNNEST(JSON_EXTRACT_ARRAY(`looker_apis.grafana_uptime_data`('Front-Line,Major-Supporting', '1d,7d,30d'))) AS data;
--
--=====================================================================================================
--
-- View for All Metrics Pivoted by Period
--
CREATE OR REPLACE VIEW `looker_apis.grafana_uptime_pivot`
AS
SELECT * FROM
(
SELECT
  SAFE.STRING(data.report) AS report,
  SAFE.STRING(data.period) AS period,
  SAFE_CAST(JSON_EXTRACT_SCALAR(data, '$.uptime') AS BIGNUMERIC) AS uptime
FROM UNNEST(JSON_EXTRACT_ARRAY(`looker_apis.grafana_uptime_data`('Front-Line,Major-Supporting', '1d,7d,30d'))) AS data
)
PIVOT
(
  SUM(uptime) AS uptime
  FOR period IN ('1d','7d','30d')
)
--=====================================================================================================
