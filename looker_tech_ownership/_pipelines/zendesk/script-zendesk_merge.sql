--==============================================================================
-- Start a transaction
BEGIN TRANSACTION;
--
--------------------------------------------------------------------------------
--
-- Merge into the target table from the temporary table
--
MERGE INTO `looker_tech_model.zendesk_tickets` T
USING `looker_tech_model.__stg_zendesk_tickets` S
ON (T.id = S.id) -- Assuming `id` is the unique key
-- When matched, update the target table with data from the temporary table
WHEN MATCHED THEN
  UPDATE SET
    api_updated_time = S.api_insert_time,
    status_bucket = S.status_bucket,
    priority_bucket = S.priority_bucket,
    organization_name = S.organization_name,
    group_name = S.group_name,
    brand_name = S.brand_name,
    via_channel = S.via_channel,
    status_category = S.status_category,
    ticket_status = S.ticket_status,
    ticket_type = S.ticket_type,
    priority = S.priority,
    created = S.created,
    updated = S.updated,
    solved = S.solved,
    assignee = S.assignee,
    requester = S.requester,
    submitter = S.submitter,
    subject = S.subject,
    description = S.description,
    satisfaction_rating = S.satisfaction_rating,
    tags = S.tags,
    custom_fields_selected = S.custom_fields_selected,
    custom_fields_no_option = S.custom_fields_no_option,
    bq_updated_time = CURRENT_TIMESTAMP
-- When not matched, insert new records from the temporary table into the target table
WHEN NOT MATCHED BY TARGET THEN
  INSERT (   id,   status_bucket,   priority_bucket,   organization_name,   group_name,   brand_name,   via_channel,   status_category,   ticket_status,   ticket_type,   priority,   created,   updated,   solved,   assignee,   requester,   submitter,   subject,   description,   satisfaction_rating,   tags,   custom_fields_selected,   custom_fields_no_option,   api_insert_time,  api_updated_time,   bq_updated_time )
  VALUES ( S.id, S.status_bucket, S.priority_bucket, S.organization_name, S.group_name, S.brand_name, S.via_channel, S.status_category, S.ticket_status, S.ticket_type, S.priority, S.created, S.updated, S.solved, S.assignee, S.requester, S.submitter, S.subject, S.description, S.satisfaction_rating, S.tags, S.custom_fields_selected, S.custom_fields_no_option, S.api_insert_time, S.api_insert_time, CURRENT_TIMESTAMP );
--
--------------------------------------------------------------------------------
--
-- Commit the transaction
COMMIT TRANSACTION;
--
--==============================================================================