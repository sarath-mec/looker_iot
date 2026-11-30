# The name of this view in Looker is "Zendesk Tickets"
view: zendesk_tickets {

  view_label: " Tickets"

  sql_table_name: `looker_tech_model.zendesk_tickets` ;;

  dimension: status_bucket {
    type: string
    label: "  Status Bucket"
    group_label: "      Tier"
    description: "By Life Cycle [List] - Open, Closed"
    sql: ${TABLE}.status_bucket ;;
  }

  dimension: priority_bucket {
    type: number
    label: " Prioirty Bucket"
    group_label: "      Tier"
    description: "Highest to Lowest [List] - 2,1,0 or -1(Invalid)"
    sql: ${TABLE}.priority_bucket ;;
  }

  dimension: created_days_ago_tier {
    type: tier
    tiers: [0,31,61,121,241,481]
    style: integer
    label: "Created Days Ago"
    group_label: "      Tier"
    description: "For All tickets - created period range"
    sql: TIMESTAMP_DIFF(CURRENT_TIMESTAMP, ${TABLE}.created, DAY) ;;
  }

  dimension: updated_days_ago_tier {
    type: tier
    tiers: [0,31,61,121,241,481]
    style: integer
    label: "Updated Days Ago"
    group_label: "      Tier"
    description: "For tickets in Bucket **** Closed - closed period range. Others - updated period range."
    sql: TIMESTAMP_DIFF(CURRENT_TIMESTAMP, COALESCE(${TABLE}.solved, ${TABLE}.updated), DAY) ;;
  }

  dimension: group_name {
    type: string
    label: "     Group Name"
    description: "Ticket Group"
    sql: ${TABLE}.group_name ;;
  }

  dimension_group: created {
    type: time
    label: "    Created"
    description: "Ticket Created Date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.created ;;
  }

  dimension_group: updated {
    type: time
    label: "    Updated"
    description: "Ticket Updated Date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.updated ;;
  }

  dimension_group: solved {
    type: time
    label: "    Solved"
    description: "Ticket Solved Date"
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.solved ;;
  }

  dimension: id {
    primary_key: yes
    type: number
    label: "   ID"
    description: "Ticket Unique Id"
    value_format_name: id
    sql: ${TABLE}.id ;;
    link: {
      label: "Zendesk Ticket: {{ value }}"
      url: "https://your-subdomain.zendesk.com/agent/tickets/{{ value }}"
    }
  }

  dimension: status_category {
    type: string
    label: "   Status Category"
    description: "Ticket Status"
    sql: ${TABLE}.status_category ;;
  }

  dimension: ticket_status {
    type: string
    label: "   Ticket Status"
    description: "Ticket Agent Status Label"
    sql: ${TABLE}.ticket_status ;;
  }

  # Not an important field
  dimension: ticket_type {
    hidden: yes
    type: string
    label: "   Ticket Type"
    description: "Ticket Agent Status Label"
    sql: ${TABLE}.ticket_type ;;
  }

  dimension: priority {
    type: string
    label: "  Priority"
    description: "Ticket Priority"
    sql: ${TABLE}.priority ;;
    html:
    {%- if priority_bucket._value == 2 -%}
      {%- assign font_color = "#f02300" -%}
    {%- elsif priority_bucket._value == 1 -%}
      {%- assign font_color = "#14b74c" -%}
    {%- elsif priority_bucket._value == -1 -%}
      {%- assign font_color = "#3f85ff" -%}
    {%- endif -%}
    <span style="color:{{ font_color }};">{{ rendered_value }}</span>;;
  }

  dimension: assignee {
    type: string
    label: "Assignee"
    group_label: "  User"
    description: "Ticket Assigneed To"
    sql: ${TABLE}.assignee ;;
  }

  dimension: requester {
    type: string
    label: "Requester"
    group_label: "  User"
    description: "Ticket Requested By"
    sql: ${TABLE}.requester ;;
  }

  dimension: submitter {
    type: string
    label: "Submitter"
    group_label: "  User"
    description: "Ticket Submitted By"
    sql: ${TABLE}.submitter ;;
  }

  dimension: brand_name {
    type: string
    label: " Brand Name"
    group_label: " Details"
    description: "Ticket Brand"
    sql: ${TABLE}.brand_name ;;
  }

  dimension: organization_name {
    type: string
    label: " Organization Name"
    group_label: " Details"
    description: "Ticket Organization"
    sql: ${TABLE}.organization_name ;;
  }

  dimension: heading {
    type: string
    label: "  Heading"
    group_label: " Details"
    description: "Ticket Subject with ID"
    sql: ${TABLE}.id || ' : ' || ${TABLE}.subject ;;
    link: {
      label: "Zendesk Ticket: {{ zendesk_tickets.id._value }}"
      url: "https://your-subdomain.zendesk.com/agent/tickets/{{ zendesk_tickets.id._value }}"
    }
  }

  dimension: via_channel {
    type: string
    label: " via Channel"
    group_label: " Details"
    description: "Ticket Channel"
    sql: ${TABLE}.via_channel ;;
  }

  dimension: subject {
    type: string
    group_label: " Details"
    description: " Subject"
    sql: ${TABLE}.subject ;;
  }

  dimension: description {
    type: string
    label: "Description"
    group_label: " Details"
    description: "Ticket Description"
    sql: ${TABLE}.description ;;
  }

  dimension: tag_list {
    type: string
    label: "   Tags List"
    group_label: " Details"
    description: "List of Ticket Tags [Array], which are not linked to custom fields"
    sql: CASE WHEN ARRAY_LENGTH(${TABLE}.tags) > 0 THEN '#' || ARRAY_TO_STRING(${TABLE}.tags,"|, #") || '|' END;;
    html: {{ value | replace: "#","<span style='background:#DCEDFF;color:#0E3D73'>️#" | replace: "|","</span>" }};;
  }

  dimension: satisfaction_rating {
    type: string
    label: "  Satisfaction Rating"
    description: "Ticket Satisfaction Rating Score"
    sql: ${TABLE}.satisfaction_rating ;;
    html:
    {%- if satisfaction_rating._value == "good" -%}
      {%- assign font_color = "darkgreen" -%}
      {%- assign symbol = "👍" -%}
    {%- elsif satisfaction_rating._value == "bad" -%}
      {%- assign font_color = "red" -%}
      {%- assign symbol = "👎" -%}
    {%- else -%}
      {%- assign font_color = "#272d38" -%}
      {%- assign symbol = "❔" -%}
    {%- endif -%}
    <span style="color:{{ font_color }};">{{ symbol }}{{ rendered_value }}</span>;;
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

  dimension: tags {
    hidden: yes
    type: string
    description: "Ticket Tags [Array], which are not linked to custom fields"
    sql: ${TABLE}.tags;;
  }

  dimension: custom_fields_selected {
    hidden: yes
    description: "Nested Custom Field Selected Array with Title & Option Selected"
    sql: ${TABLE}.custom_fields_selected ;;
  }

  dimension: custom_fields_no_option {
    hidden: yes
    description: "Nested Custom Field Selected With No Options"
    sql: ${TABLE}.custom_fields_no_option ;;
  }

  measure: count {
    type: count
    label: "  Total Tickets"
    description: "Count of Tickets"
    value_format_name: id
    drill_fields: [id, group_name, status_category, priority, via_channel, submitter, assignee, created_date, updated_date, solved_date, satisfaction_rating, tag_list, subject, total_custom_fields ]
  }

  measure: age_in_days {
    type: average
    label: " Age in Days"
    sql: CASE WHEN ${TABLE}.status_bucket = 'Closed' THEN TIMESTAMP_DIFF(COALESCE(${TABLE}.solved, ${TABLE}.updated), ${TABLE}.created, DAY) ELSE TIMESTAMP_DIFF(CURRENT_TIMESTAMP, ${TABLE}.created, DAY) END ;;
    description: "For tickets in Bucket **** Closed - age when closed. Others - age since created."
    value_format_name: id
  }

  measure: idle_since_days {
    type: average
    label: " Idle Since Days"
    sql: CASE WHEN ${TABLE}.status_bucket <> 'Closed' THEN TIMESTAMP_DIFF(CURRENT_TIMESTAMP, ${TABLE}.updated, DAY) END ;;
    description: "For tickets in Bucket **** Closed - Null as not Alive. Others - age since last updated."
    value_format_name: id
  }

  measure: total_tags {
    type: number
    label: "Tag Count"
    description: "Total Number of Tags in Nested Tags Column"
    sql: NULLIF(SUM(ARRAY_LENGTH(${TABLE}.tags)), 0) ;;
    value_format_name: id
  }

  measure: total_custom_fields {
    type: number
    label: "Field Count"
    description: "Total Number of Rows in Nested Custom Fields Selected Column"
    sql: NULLIF(SUM(ARRAY_LENGTH(${TABLE}.custom_fields_selected)), 0) ;;
    drill_fields: [ id, group_name, status_category, priority, subject, tag_list, selected_custom_field.title, selected_custom_field.option, selected_custom_field.linked_tag ]
    value_format_name: id
    html: <b>➕️ {{ value }}</b>;;
  }

}

view: extra_tags {

  view_label: "Extra Tags"

  dimension: tag {
    primary_key: yes
    type: string
    label: "Tag"
    description: "Unnested Ticket Tag which are not linked to custom fields"
    sql: ${TABLE} ;;
  }

}

view: selected_custom_field {

  view_label: "Fields - Available"

  dimension: title {
    primary_key: yes
    type: string
    label: "  Title"
    skip_drill_filter: yes
    description: "Ticket Custom Field Title Name"
    sql: ${TABLE}.title ;;
    html: <span style='background:#fff6b2;color:#251f1a;'><i>{{ value }}</i></span>;;
  }

  dimension: tag_field {
    type: string
    label: "  Tag Field"
    description: "Ticket Custom Field - Linked to a Tag"
    sql: CASE WHEN ${linked_tag} IS NOT NULL THEN ${TABLE}.option END;;
    link:
    {
      label: "Search for `{{ value }}`"
      url: "/dashboards/tech_ownership::zendesk_tickets?Status+Bucket=-Closed&Field+Count=>0&Linked+Field={{ value }}"
    }
  }

  dimension: option {
    type: string
    label: " Option"
    description: "Ticket Custom Field - Option Selected or if Free Form then the `[value]`"
    sql: ${TABLE}.option ;;
    html: {%- unless value contains '[' and value contains ']' -%}<span style='background:#dab6f2;color:#281e2c'>{%- endunless -%}
            <b>{{ value | replace: "[","<span style='background:#e0eee6;color:#0e1915;font-size:smaller'>" | replace: "]","</span>" }}</b>
          {%- unless value contains '[' and value contains ']' -%}</span>{%- endunless -%};;
  }

  dimension: linked_tag {
    type: string
    label: "Linked Tag ID"
    description: "Ticket Custom Field - Linked Tag Value, if any"
    sql: ${TABLE}.linked_tag ;;
    html: <span style='background:#e7eae9;color:#070708;font-size:smaller'><b>{{ value }}</b></span>;;
  }

}

# Not an important View
view: no_option_custom_field {

  view_label: "Fields - Unavailable"

  dimension: title {
    hidden: yes
    primary_key: yes
    type: string
    label: "Title"
    description: "Ticket Custom Field Titles Assigned with No Chosen Options"
    sql: ${TABLE} ;;
  }

}
