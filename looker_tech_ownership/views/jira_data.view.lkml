#==============================================================================
# The name of this view in Looker is "Jira Issues"
#------------------------------------------------------------------------------
view: jira_issues {

  view_label: "Issues"

  sql_table_name: `looker_tech_model.jira_issues` ;;

  dimension: status_bucket {
    type: string
    label: "  Status Bucket"
    group_label: "      Tier"
    description: "By Life Cycle [List] - Open, Blocked, Deployment, Closed"
    sql: ${TABLE}.status_bucket ;;
  }

  dimension: priority_bucket {
    type: number
    label: " Prioirty Bucket"
    group_label: "      Tier"
    description: "Highest to Lowest [List] - 4,3,2,1,0 or -1(Invalid)"
    sql: ${TABLE}.priority_bucket ;;
  }

  dimension: created_days_ago_tier {
    type: tier
    tiers: [0,31,61,121,241,481]
    style: integer
    label: "Created Days Ago"
    group_label: "      Tier"
    description: "For All issues - created period range"
    sql: TIMESTAMP_DIFF(CURRENT_TIMESTAMP, ${TABLE}.created, DAY) ;;
  }

  dimension: updated_days_ago_tier {
    type: tier
    tiers: [0,31,61,121,241,481]
    style: integer
    label: "Updated Days Ago"
    group_label: "      Tier"
    description: "For issues in Bucket **** Closed - closed period range. Others - updated period range."
    sql: TIMESTAMP_DIFF(CURRENT_TIMESTAMP, COALESCE(${TABLE}.resolved, ${TABLE}.updated), DAY) ;;
  }

  dimension: project {
    type: string
    label: "     Project"
    description: "Issue assigned Project ID"
    sql: ${TABLE}.project ;;
    link: {
      label: "Search for `{{ value }}`"
      url: "/dashboards/tech_ownership::jira_issues?Status+Bucket=-Closed&Project={{ value }}"
    }
  }

  dimension_group: created {
    type: time
    label: "    Created"
    description: "Issue Created Date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.created ;;
  }

  dimension_group: updated {
    type: time
    label: "    Updated"
    description: "Issue Updated Date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.updated ;;
  }

  dimension_group: resolved {
    type: time
    label: "    Resolved"
    description: "Issue Resolved Date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.resolved ;;
  }

  dimension: key {
    primary_key: yes
    type: string
    label: "   Key"
    description: "JIRA Issue ID [PK]"
    sql: ${TABLE}.key ;;
    link: {
      label: "JIRA Ticket: {{ value }}"
      url: "https://your-site.atlassian.net/browse/{{ value }}"
    }
  }

  dimension: status {
    type: string
    label: "   Status"
    description: "Issue Status"
    sql: ${TABLE}.status ;;
  }

  dimension: priority {
    type: string
    label: "  Priority"
    description: "Issue Prioirty"
    sql: ${TABLE}.priority ;;
    order_by_field: priority_bucket
    html:
    {%- if priority_bucket._value == 4 -%}
      {%- assign font_color = "#f02300" -%}
    {%- elsif priority_bucket._value == 3 -%}
      {%- assign font_color = "#ff6f39" -%}
    {%- elsif priority_bucket._value == 2 -%}
      {%- assign font_color = "#ffc318" -%}
    {%- elsif priority_bucket._value == 1 -%}
      {%- assign font_color = "#14b74c" -%}
    {%- elsif priority_bucket._value == 0 -%}
      {%- assign font_color = "#48e47b" -%}
    {%- elsif priority_bucket._value == -1 -%}
      {%- assign font_color = "#3f85ff" -%}
    {%- endif -%}
    <span style="color:{{ font_color }};">{{ rendered_value }}</span>;;
  }

  dimension: creator {
    type: string
    label: "Creator"
    group_label: "  User"
    description: "Issue Created By"
    sql: ${TABLE}.creator ;;
  }

  dimension: reporter {
    type: string
    label: "Reporter"
    group_label: "  User"
    description: "Issue Reported By"
    sql: ${TABLE}.reporter ;;
  }

  dimension: assignee {
    type: string
    label: "Assignee"
    group_label: "  User"
    description: "Issue Assigned To"
    sql: ${TABLE}.assignee ;;
  }

  dimension: labels {
    type: string
    label: "   Labels"
    group_label: " Details"
    sql: CASE WHEN ARRAY_LENGTH(${TABLE}.labels) > 0 THEN '#' || ARRAY_TO_STRING(${TABLE}.labels,"|, #") || '|' END;;
    html: {{ value | replace: "#","<span style='background:#DCEDFF;color:#0E3D73'>#" | replace: "|","</span>" }};;
  }

  dimension: heading {
    type: string
    label: "  Heading"
    group_label: " Details"
    description: "Issue Heading with Key"
    sql: ${TABLE}.key || ' : ' || ${TABLE}.summary ;;
    link: {
      label: "JIRA Ticket: {{ jira_issues.key._value }}"
      url: "https://your-site.atlassian.net/browse/{{ jira_issues.key._value }}"
    }
  }

  dimension: issuetype {
    type: string
    label: "   Type"
    description: "Issue Type"
    group_label: " Details"
    sql: ${TABLE}.issuetype ;;
  }

  dimension: summary {
    type: string
    label: "  Summary"
    group_label: " Details"
    description: "Issue Heading Summary"
    sql: ${TABLE}.summary ;;
  }

  dimension: description {
    type: string
    label: "Description"
    group_label: " Details"
    description: "Issue Description"
    sql: ${TABLE}.description ;;
  }

  dimension: duedate {
    type: date
    label: "Due Date"
    group_label: " Details"
    description: "Issue Due Date"
    sql: ${TABLE}.duedate ;;
  }

  dimension: api_insert_time {
    type: date_minute
    label: "API Insert Time"
    group_label: "Pipeline Debug"
    description: "API Refresh time of Initial Record"
    sql: ${TABLE}.api_insert_time ;;
  }

  dimension: api_updated_time {
    type: date_minute
    label: "API Updated Time"
    group_label: "Pipeline Debug"
    description: "API Refresh time of Updated Record"
    sql: ${TABLE}.api_updated_time ;;
  }

  dimension: bq_updated_time {
    type: date_minute
    label: "BQ Updated Time"
    group_label: "Pipeline Debug"
    description: "BigQuery Last Update Time"
    sql: ${TABLE}.bq_updated_time ;;
  }

  measure: count {
    type: count
    label: " Total Issues"
    description: "Count of Issues"
    drill_fields: [issuetype, key, project, status, priority, reporter, assignee, created_date, updated_date, labels, summary ]
    value_format_name: id
  }

  measure: age_in_days {
    type: average
    label: "Age in Days"
    sql: CASE WHEN ${TABLE}.status_bucket = 'Closed' THEN TIMESTAMP_DIFF(COALESCE(${TABLE}.resolved, ${TABLE}.updated), ${TABLE}.created, DAY) ELSE TIMESTAMP_DIFF(CURRENT_TIMESTAMP, ${TABLE}.created, DAY) END ;;
    description: "For issues in Bucket **** Closed - age when closed. Others - age since created."
    value_format_name: id
  }

  measure: idle_since_days {
    type: average
    label: "Idle Since Days"
    sql: CASE WHEN ${TABLE}.status_bucket <> 'Closed' THEN TIMESTAMP_DIFF(CURRENT_TIMESTAMP, ${TABLE}.updated, DAY) END ;;
    description: "For issues in Bucket **** Closed - Null as not Alive. Others - age since last updated."
    value_format_name: id
  }

  measure: total_labels {
    type: number
    label: "Label Count"
    description: "Total Number of Labels in Nested Column"
    sql: NULLIF(SUM(ARRAY_LENGTH(${TABLE}.labels)), 0) ;;
    value_format_name: id
  }

}
