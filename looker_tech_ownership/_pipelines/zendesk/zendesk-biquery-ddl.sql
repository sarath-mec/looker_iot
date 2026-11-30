--==============================================================================
--
-- Common Schema for the Tech Ownership Summary dashboard
--
CREATE SCHEMA IF NOT EXISTS `looker_tech_model`
OPTIONS ( description = 'Looker Reporting Schema in US location for showing data from varous API', location = 'US');
--
--==============================================================================
--
-- Daily Dump Table for Zendesk job
--
CREATE TABLE IF NOT EXISTS `looker_tech_model.__dump_zendesk_daily`
(
  insert_time TIMESTAMP OPTIONS ( description = "Insert time of JSON data into BigQuery" ),
  result_type STRING    OPTIONS ( description = "Type of Result Data - ticket:Zendesk Ticket or field:Custom Fields" ),
  data        JSON      OPTIONS ( description = "JSON response from API request")
)
OPTIONS ( description = "Staging Table for Daily Airflow Job from Zendesk API" );
--
--==============================================================================
--
-- Final Table holding the Parsed JSON information from `looker_tech_model.__dump_zendesk_daily`
--
CREATE TABLE IF NOT EXISTS `looker_tech_model.zendesk_tickets`
(
  id                           INT64  NOT NULL OPTIONS ( description = "Ticket Unique Id"),
  status_bucket                STRING NOT NULL OPTIONS ( description = "By Life Cycle [List] - Open, Blocked, Dev-Review, Closed"),
  priority_bucket              INT64  NOT NULL OPTIONS ( description = "Highest to Lowest [List] - 2,1,0 or -1(Invalid)"),
  organization_name            STRING          OPTIONS ( description = "Ticket Organization"),
  group_name                   STRING          OPTIONS ( description = "Ticket Group"),
  brand_name                   STRING          OPTIONS ( description = "Ticket Brand"),
  via_channel                  STRING          OPTIONS ( description = "Ticket Via Channel"),
  status_category              STRING          OPTIONS ( description = "Ticket Status"),
  ticket_status                STRING          OPTIONS ( description = "Ticket Agent Status Label"),
  ticket_type                  STRING          OPTIONS ( description = "Ticket Type"),
  priority                     STRING          OPTIONS ( description = "Ticket Priority"),
  created                      TIMESTAMP       OPTIONS ( description = "Ticket Created Date"),
  updated                      TIMESTAMP       OPTIONS ( description = "Ticket Updated Date"),
  solved                       TIMESTAMP       OPTIONS ( description = "Ticket Solved Date"),
  assignee                     STRING          OPTIONS ( description = "Ticket Assigneed To"),
  requester                    STRING          OPTIONS ( description = "Ticket Requested By"),
  submitter                    STRING          OPTIONS ( description = "Ticket Submitted By"),
  subject                      STRING          OPTIONS ( description = "Ticket Subject"),
  description                  STRING          OPTIONS ( description = "Ticket Description"),
  satisfaction_rating          STRING          OPTIONS ( description = "Ticket Satisfaction Rating Score"),
  tags                         ARRAY<STRING>   OPTIONS ( description = "Ticket Tags [Array], which are not linked to custom fields"),
  custom_fields_selected       ARRAY<
                                 STRUCT<
                                   title       STRING OPTIONS ( description="Ticket Custom Field Title Name"),
                                   option      STRING OPTIONS ( description="Ticket Custom Field - Option Selected or if Free Form then the `#:<value>`"),
                                   linked_tag  STRING OPTIONS ( description="Ticket Custom Field - Linked Tag Value, if any")
                                 >
                               >,
  custom_fields_no_option      ARRAY<STRING>   OPTIONS ( description = "Ticket Custom Field Titles Assigned with No Options"),
  api_insert_time              TIMESTAMP       OPTIONS ( description = "API Refresh time of Initial Record" ),
  api_updated_time             TIMESTAMP       OPTIONS ( description = "API Refresh time of Updated Record" ),
  bq_updated_time              TIMESTAMP       OPTIONS ( description = "BigQuery Last Update Time" ),
  PRIMARY KEY (id) NOT ENFORCED
)
OPTIONS (description = "Final Table for Zendesk Tickets");
--
--==============================================================================
--
-- View Used to Parse & Bucket Data during Zendesk Data Pipeline Execution
--
CREATE OR REPLACE VIEW `looker_tech_model.__stg_zendesk_tickets`
AS
WITH result AS
(
SELECT
  SAFE.INT64(data.ticket.id) AS id,
  SAFE.STRING(data.organizations[0].name) AS organization_name, --Only 1 item in list
  SAFE.STRING(data.groups[0].name) AS group_name, --Only 1 item in list
  SAFE.STRING(data.brands[0].name) AS brand_name, --Only 1 item in list
  SAFE.STRING(data.ticket.via.channel) AS via_channel,
  INITCAP(SAFE.STRING(data.ticket.status)) AS status_category,
  SAFE.STRING(data.custom_statuses[0].agent_label) AS ticket_status,
  --SAFE.STRING(data.custom_statuses[0].status_category) AS status,  --Only 1 item in list
  SAFE.STRING(data.ticket.type) AS ticket_type,
  SAFE.STRING(data.ticket.priority) AS priority,
  PARSE_TIMESTAMP('%Y-%m-%dT%H:%M:%SZ', SAFE.STRING(data.ticket.created_at)) AS created,
  PARSE_TIMESTAMP('%Y-%m-%dT%H:%M:%SZ', SAFE.STRING(data.ticket.updated_at)) AS updated,
  PARSE_TIMESTAMP('%Y-%m-%dT%H:%M:%SZ', SAFE.STRING(data.ticket.dates.solved_at)) AS solved,
  (SELECT SAFE.STRING(users.name) FROM UNNEST(JSON_EXTRACT_ARRAY(data,'$.users')) AS users WHERE SAFE.INT64(users.id) = SAFE.INT64(data.ticket.assignee_id)) AS assignee,
  (SELECT SAFE.STRING(users.name) FROM UNNEST(JSON_EXTRACT_ARRAY(data,'$.users')) AS users WHERE SAFE.INT64(users.id) = SAFE.INT64(data.ticket.requester_id)) AS requester,
  (SELECT SAFE.STRING(users.name) FROM UNNEST(JSON_EXTRACT_ARRAY(data,'$.users')) AS users WHERE SAFE.INT64(users.id) = SAFE.INT64(data.ticket.submitter_id)) AS submitter,
  SAFE.STRING(data.ticket.subject) AS subject,
  SAFE.STRING(data.ticket.description) AS description,
  SAFE.STRING(data.ticket.satisfaction_rating.score) AS satisfaction_rating,
  ARRAY( SELECT SAFE.STRING(tag)
         FROM UNNEST(JSON_EXTRACT_ARRAY(data,'$.ticket.tags')) AS tag
              LEFT JOIN UNNEST(JSON_EXTRACT_ARRAY(data,'$.ticket.custom_fields')) AS custom_field
                ON ( SAFE.STRING(tag) = SAFE.STRING(custom_field.value) )
         WHERE SAFE.STRING(custom_field.value) IS NULL
       ) AS tags,
  --Form IDs under brands
  ARRAY((
    SELECT AS STRUCT
      SAFE.STRING(custom_field.title) AS title,
      COALESCE(SAFE.STRING(custom_field.option), "[" || SAFE.STRING(custom_field.value) || ']') AS option,
      SAFE.STRING(tag) AS linked_tag
    FROM UNNEST(JSON_EXTRACT_ARRAY(data,'$.ticket.custom_fields')) AS custom_field
         LEFT JOIN UNNEST(JSON_EXTRACT_ARRAY(data,'$.ticket.tags')) AS tag
            ON ( SAFE.STRING(tag) = SAFE.STRING(custom_field.value) )
    WHERE SAFE.STRING(custom_field.title) IS NOT NULL
    AND COALESCE(SAFE.STRING(custom_field.option), "[" || SAFE.STRING(custom_field.value) || ']') <> '[]'
  )) AS custom_fields_selected,
  ARRAY((
    SELECT SAFE.STRING(c.title)
    FROM UNNEST(JSON_EXTRACT_ARRAY(data,'$.ticket.custom_fields')) AS c
    WHERE SAFE.STRING(c.title) IS NOT NULL
    AND SAFE.INT64(c.options_count) = 0
    AND COALESCE(SAFE.STRING(c.option), "~"||SAFE.STRING(c.value)) IS NULL
  )) AS custom_fields_no_option,
  insert_time AS api_insert_time
FROM `looker_tech_model.__dump_zendesk_daily`
WHERE result_type = 'ticket'
),
deduped_data AS
(
SELECT * FROM result
WHERE id IS NOT NULL
QUALIFY ROW_NUMBER() OVER(PARTITION BY id ORDER BY updated DESC) = 1
)
SELECT
  CASE
    WHEN solved IS NOT NULL OR status_category IN ('Closed', 'Solved') THEN 'Closed'
    WHEN status_category IN ('Hold') THEN 'Blocked'
    WHEN status_category IN ('Pending')
        AND ( ticket_status IN ('Escalated to Development')
              OR ( SELECT COUNT(tag) FROM UNNEST(tags) AS tag WHERE tag LIKE '%jira%' ) > 0 ) THEN 'Development'
    WHEN status_category IN ('Pending', 'Open', 'New')  THEN 'Open'
    ELSE 'Unknown'
  END AS status_bucket,
  CASE
    WHEN priority = 'high' THEN 2
    WHEN priority = 'normal' THEN 1
    WHEN priority IS NULL THEN 0
    ELSE -1
  END AS priority_bucket,
  *
FROM deduped_data;
--
ALTER VIEW `looker_tech_model.__stg_zendesk_tickets` SET OPTIONS ( description="View Used to Parse & Bucket Data during Zendesk Data Pipeline Execution");
--
--==============================================================================
--
-- Zendesk Custom Field Lookup View from the Latest API Dump
--
CREATE OR REPLACE VIEW `looker_tech_model._zendesk_custom_fields`
AS
SELECT
  SAFE.INT64(data.id) AS id,
  SAFE.STRING(data.type) AS type,
  SAFE.STRING(data.title) AS title,
  SAFE.STRING(data.description) AS description,
  SAFE.BOOL(data.active) AS active,
  SAFE.BOOL(data.required) AS required,
  SAFE.BOOL(data.removable) AS removable,
  SAFE.BOOL(data.visible_in_portal) AS visible_in_portal,
  SAFE.BOOL(data.editable_in_portal) AS editable_in_portal,
  SAFE.BOOL(data.required_in_portal) AS required_in_portal,
  SAFE.INT64(data.options_count) AS options_count,
  ARRAY((SELECT AS STRUCT SAFE.STRING(option.key) AS key, SAFE.STRING(option.value) AS name FROM UNNEST(JSON_EXTRACT_ARRAY(data,'$.options')) AS option)) AS options
FROM `looker_tech_model.__dump_zendesk_daily`
WHERE result_type = 'field';
--
ALTER VIEW `looker_tech_model._zendesk_custom_fields` SET OPTIONS ( description="Zendesk Custom Field Lookup View from the Latest API Dump");
--
ALTER VIEW `looker_tech_model._zendesk_custom_fields`
  ALTER COLUMN id SET OPTIONS ( description="Custom Field Id" ),
  ALTER COLUMN type SET OPTIONS ( description="Custom Field Type" ),
  ALTER COLUMN title SET OPTIONS ( description="Custom Field Title" ),
  ALTER COLUMN description SET OPTIONS ( description="Custom Field Description" ),
  ALTER COLUMN active SET OPTIONS ( description="Custom Field Active or Not" ),
  ALTER COLUMN required SET OPTIONS ( description="Custom Field Required or Not" ),
  ALTER COLUMN removable SET OPTIONS ( description="Custom Field Removable or Not" ),
  ALTER COLUMN visible_in_portal SET OPTIONS ( description="Custom Field Visible In Portal or Not" ),
  ALTER COLUMN editable_in_portal SET OPTIONS ( description="Custom Field Editable In Portal or Not" ),
  ALTER COLUMN required_in_portal SET OPTIONS ( description="Custom Field Required In Portal or Not" ),
  ALTER COLUMN options_count SET OPTIONS ( description="Custom Field Count of Options to Choose from" ),
  ALTER COLUMN options SET OPTIONS ( description="Array of Key Value Pair Data for Options" );
--
--==============================================================================
--
-- Consolidated View derived from zendesk_tickets for Summary Metrics
--
CREATE OR REPLACE VIEW `looker_tech_model.zendesk_summary_metrics`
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
    COUNT(CASE WHEN status_bucket  = 'Closed'  AND TIMESTAMP_TRUNC(solved, DAY, 'UTC') BETWEEN _30_days_ago AND _current_day THEN 1 END) AS resolved_last_0_30_days,
    COUNT(CASE WHEN status_bucket  = 'Closed'  AND TIMESTAMP_TRUNC(solved, DAY, 'UTC') BETWEEN _60_days_ago AND _31_days_ago THEN 1 END) AS resolved_last_31_60_days,
    COUNT(CASE WHEN status_bucket <> 'Closed'  AND priority = 'high' THEN 1 END) AS highest_priority,
    COUNT(CASE WHEN status_bucket  = 'Development'  THEN 1 END) AS total_development,
    COUNT(CASE WHEN status_bucket <> 'Closed'  THEN 1 END) AS total_open,
    COUNT(CASE WHEN status_bucket  = 'Blocked' THEN 1 END) AS total_blocked,
    COUNT(CASE WHEN status_bucket IN ('Open','Unknown') AND TIMESTAMP_DIFF(CURRENT_TIMESTAMP, updated,  DAY) > 7 THEN 1 END) AS total_idle_1w,
    COUNT(CASE WHEN satisfaction_rating  = 'good'  THEN 1 END) / COUNT(CASE WHEN satisfaction_rating IN ('good','bad') THEN 1 END) AS satisfaction_percent
FROM `looker_tech_model.zendesk_tickets`
      JOIN date_range ON ( 1=1 )
)
SELECT
  created_last_0_30_days,
  (created_last_0_30_days - created_last_31_60_days) AS created_diff_31_60_days,
  resolved_last_0_30_days,
  (resolved_last_0_30_days - resolved_last_31_60_days) AS resolved_diff_31_60_days,
  highest_priority,
  total_development,
  total_open,
  total_blocked,
  total_idle_1w,
  satisfaction_percent
FROM summary;
--
--==============================================================================