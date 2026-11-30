--==============================================================================
--
-- Common Schema for the Tech Ownership Summary dashboard
--
CREATE SCHEMA IF NOT EXISTS `looker_tech_model`
OPTIONS ( description = 'Looker Reporting Schema in US location for showing data from varous APIs', location = 'US');
--
--==============================================================================
--
-- Staging Table for Hourly Airflow Heartbeat Job
--
CREATE TABLE IF NOT EXISTS `looker_tech_model.__dump_jira_daily`
(
  insert_time TIMESTAMP OPTIONS ( description = "Insert time of JSON data into BigQuery" ),
  data        JSON      OPTIONS ( description = "JSON response from API request")
)
OPTIONS ( description = "Staging Table for Daily Airflow Job from JIRA API" );
--
--==============================================================================
--
-- Final Table holding the Parsed JSON information from `looker_tech_model.__dump_jira_daily`
--
CREATE TABLE IF NOT EXISTS `looker_tech_model.jira_issues`
(
  key               STRING NOT NULL OPTIONS ( description="JIRA Issue ID [PK]" ),
  status_bucket     STRING NOT NULL OPTIONS ( description="By Life Cycle [List] - Open, Blocked, Review, Closed"),
  priority_bucket   INT64  NOT NULL OPTIONS ( description="Highest to Lowest [List] - 4,3,2,1,0 or -1(Invalid)"),
  project           STRING          OPTIONS ( description="Issue assigned Project ID" ),
  status            STRING          OPTIONS ( description="Issue Status" ),
  priority          STRING          OPTIONS ( description="Issue Prioirty" ),
  issuetype         STRING          OPTIONS ( description="Issue Type" ),
  creator           STRING          OPTIONS ( description="Issue Created By" ),
  reporter          STRING          OPTIONS ( description="Issue Reported By" ),
  assignee          STRING          OPTIONS ( description="Issue Assigned To" ),
  created           TIMESTAMP       OPTIONS ( description="Issue Created Date" ),
  updated           TIMESTAMP       OPTIONS ( description="Issue Updated Date" ),
  resolved          TIMESTAMP       OPTIONS ( description="Issue Resolved Date" ),
  duedate           TIMESTAMP       OPTIONS ( description="Issue Due Date" ),
  labels            ARRAY<STRING>   OPTIONS ( description="Issue Labels [Array]" ),
  summary           STRING          OPTIONS ( description="Issue Heading Summary" ),
  description       STRING          OPTIONS ( description="Issue Description" ),
  api_insert_time  TIMESTAMP        OPTIONS ( description = "API Refresh time of Initial Record" ),
  api_updated_time TIMESTAMP        OPTIONS ( description = "API Refresh time of Updated Record" ),
  bq_updated_time   TIMESTAMP       OPTIONS ( description = "BigQuery Last Update Time" ),
  PRIMARY KEY (key) NOT ENFORCED
)
OPTIONS ( description = "Final Table for JIRA Issues" );
--
--==============================================================================
--
-- View Used to Parse & Bucket Data during JIRA Data Pipeline Execution
--
CREATE OR REPLACE VIEW `looker_tech_model.__stg_jira_issues`
AS
WITH all_data AS
(
SELECT
  SAFE.STRING(data.key) AS key,
  SAFE.STRING(data.fields.project.name) AS project,
  SAFE.STRING(data.fields.status.name) AS status,
  SAFE.STRING(data.fields.priority.name) AS priority,
  SAFE.STRING(data.fields.issuetype.name) AS issuetype,
  SAFE.STRING(data.fields.creator.displayName) AS creator,
  SAFE.STRING(data.fields.reporter.displayName) AS reporter,
  SAFE.STRING(data.fields.assignee.displayName) AS assignee,
  PARSE_TIMESTAMP('%FT%R:%E*S%z', SAFE.STRING(data.fields.created ), "UTC") AS created,
  PARSE_TIMESTAMP('%FT%R:%E*S%z', SAFE.STRING(data.fields.updated ), "UTC") AS updated,
  PARSE_TIMESTAMP('%FT%R:%E*S%z', SAFE.STRING(data.fields.resolutiondate), "UTC") AS resolved,
  PARSE_TIMESTAMP('%F',           SAFE.STRING(data.fields.duedate ), "UTC") AS duedate,
  ARRAY(SELECT SAFE.STRING(unnest_label) FROM UNNEST(JSON_EXTRACT_ARRAY(data,'$.fields.labels')) AS unnest_label) AS labels,
  SAFE.STRING(data.fields.summary) AS summary,
  SAFE.STRING(data.fields.description) AS description,
  insert_time AS api_insert_time
FROM `looker_tech_model.__dump_jira_daily`
),
deduped_data AS
(
SELECT * FROM all_data
WHERE key IS NOT NULL
QUALIFY ROW_NUMBER() OVER(PARTITION BY key ORDER BY updated DESC) = 1
)
SELECT
  CASE
    WHEN resolved IS NOT NULL OR status IN ('Closed','Completed','Done') THEN 'Closed'
    WHEN status IN ('Awaiting UAT Approval','Code Review','In QA Review','Ready for Production','Staged', 'UAT') THEN 'Deployment'
    WHEN status IN ('Backlog','Blocked','Waiting for Engineering','Waiting for Product','Waiting on Hardware') THEN 'Blocked'
    WHEN status IN ('In Progress', 'To Do', 'TODO') THEN 'Open'
    ELSE 'Unknown'
  END AS status_bucket,
  CASE
    WHEN priority = 'Highest' THEN 4
    WHEN priority = 'High' THEN 3
    WHEN priority = 'Medium' OR priority = 'Blocker' THEN 2
    WHEN priority = 'Low' THEN 1
    WHEN priority = 'Lowest' OR priority IS NULL THEN 0
    ELSE -1
  END AS priority_bucket,
  *
FROM deduped_data;
--
ALTER VIEW `looker_tech_model.__stg_jira_issues` SET OPTIONS ( description="View Used to Parse & Bucket Data during JIRA Data Pipeline Execution");
--
--==============================================================================
--
-- Consolidated View derived from jira_issues for Summary Metrics
--
CREATE OR REPLACE VIEW `looker_tech_model.jira_summary_metrics`
AS
WITH date_range AS
(
SELECT TIMESTAMP_TRUNC(CURRENT_TIMESTAMP(), DAY, 'UTC') _current_day,
       TIMESTAMP_ADD(TIMESTAMP_TRUNC(CURRENT_TIMESTAMP(), DAY, 'UTC'), INTERVAL -30 DAY) AS _30_days_ago,
       TIMESTAMP_ADD(TIMESTAMP_TRUNC(CURRENT_TIMESTAMP(), DAY, 'UTC'), INTERVAL -31 DAY) AS _31_days_ago,
       TIMESTAMP_ADD(TIMESTAMP_TRUNC(CURRENT_TIMESTAMP(), DAY, 'UTC'), INTERVAL -60 DAY) AS _60_days_ago
),
summary AS
(
SELECT
    COUNT(CASE WHEN TIMESTAMP_TRUNC(created, DAY, 'UTC') BETWEEN _30_days_ago AND _current_day THEN 1 END) AS created_last_0_30_days,
    COUNT(CASE WHEN TIMESTAMP_TRUNC(created, DAY, 'UTC') BETWEEN _60_days_ago AND _31_days_ago THEN 1 END) AS created_last_31_60_days,
    COUNT(CASE WHEN status_bucket  = 'Closed'  AND TIMESTAMP_TRUNC(resolved, DAY, 'UTC') BETWEEN _30_days_ago AND _current_day THEN 1 END) AS resolved_last_0_30_days,
    COUNT(CASE WHEN status_bucket  = 'Closed'  AND TIMESTAMP_TRUNC(resolved, DAY, 'UTC') BETWEEN _60_days_ago AND _31_days_ago THEN 1 END) AS resolved_last_31_60_days,
    COUNT(CASE WHEN status_bucket <> 'Closed'  AND priority = 'Highest' THEN 1 END) AS highest_priority,
    COUNT(CASE WHEN status_bucket  = 'Deployment'  THEN 1 END) AS total_deployment,
    COUNT(CASE WHEN status_bucket <> 'Closed'  THEN 1 END) AS total_open,
    COUNT(CASE WHEN status_bucket  = 'Blocked' THEN 1 END) AS total_blocked,
    --COUNT(CASE WHEN status_bucket <> 'Closed' AND assignee IS NULL THEN 1 END) AS unassigned,
    --COUNT(CASE WHEN status_bucket NOT IN ('Closed','Blocked') AND TIMESTAMP_DIFF(CURRENT_TIMESTAMP, resolved,  DAY) > 7 THEN 1 END) AS no_update_7d
FROM `looker_tech_model.jira_issues`
      JOIN date_range ON ( 1=1 )
)
SELECT
  created_last_0_30_days,
  (created_last_0_30_days - created_last_31_60_days) AS created_diff_31_60_days,
  resolved_last_0_30_days,
  (resolved_last_0_30_days - resolved_last_31_60_days) AS resolved_diff_31_60_days,
  highest_priority,
  total_deployment,
  total_open,
  total_blocked
FROM summary;
--
--==============================================================================
