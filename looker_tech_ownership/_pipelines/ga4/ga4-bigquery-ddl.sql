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
CREATE OR REPLACE FUNCTION `looker_apis.ga4_summary_data`()
  RETURNS JSON
REMOTE WITH CONNECTION `us-central1.cloud_function_connection`
OPTIONS ( endpoint = 'https://us-central1-<project_id>.cloudfunctions.net/ga4_summary_data',
          max_batching_rows = 0,
          description = 'Remote Cloud Function Invoking Google Analytics GA4 API to get JSON Data for different Reports & Periods' );
--
--=====================================================================================================
--
-- View for All Report Metrics
--
CREATE OR REPLACE VIEW `looker_apis.ga4_summary_report`
AS
SELECT
  report_order,
  SAFE.STRING(report.datasource) AS datasource,
  SAFE.STRING(report.studio_report) AS studio_report,
  SAFE.STRING(report.website) AS website,
  SAFE.STRING(report.icon) AS icon,
  SAFE.STRING(report.property_id) AS property_id,
  report.metrics
FROM UNNEST(JSON_EXTRACT_ARRAY(`looker_apis.ga4_summary_data`())) AS report WITH OFFSET AS report_order;
--
--=====================================================================================================
