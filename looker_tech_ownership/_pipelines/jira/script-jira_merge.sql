--==============================================================================
--
BEGIN TRANSACTION;
--
--------------------------------------------------------------------------------
--
-- Merge into Final Jira Issues from the Staging Table using Jira Issue Key
--
MERGE INTO `looker_tech_model.jira_issues` T
  USING `looker_tech_model.__stg_jira_issues` S
    ON ( T.key = S.key )
WHEN MATCHED THEN
   UPDATE SET api_updated_time = S.api_insert_time,
              status_bucket    = S.status_bucket,
              priority_bucket  = S.priority_bucket,
              project          = S.project,
              status           = S.status,
              priority         = S.priority,
              issuetype        = S.issuetype,
              creator          = S.creator,
              reporter         = S.reporter,
              assignee         = S.assignee,
              created          = S.created,
              updated          = S.updated,
              resolved         = S.resolved,
              duedate          = S.duedate,
              labels           = S.labels,
              summary          = S.summary,
              description      = S.description,
              bq_updated_time  = CURRENT_TIMESTAMP
-- Insert New Issues from the API
WHEN NOT MATCHED BY TARGET THEN
   INSERT (   key,   status_bucket,   priority_bucket,  project,   status,   priority,   issuetype,   creator,   reporter,   assignee,   created,   updated,   resolved,   duedate,   labels,   summary,   description,   bq_updated_time,   api_insert_time,  api_updated_time )
   VALUES ( S.key, S.status_bucket, S.priority_bucket, S.project, S.status, S.priority, S.issuetype, S.creator, S.reporter, S.assignee, S.created, S.updated, S.resolved, S.duedate, S.labels, S.summary, S.description, CURRENT_TIMESTAMP, S.api_insert_time, S.api_insert_time );
--
--------------------------------------------------------------------------------
--
COMMIT TRANSACTION;
--
--==============================================================================