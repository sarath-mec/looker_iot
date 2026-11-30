include: "/views/zendesk_*.view.lkml"
include: "/dashboards/zendesk_*.dashboard.lookml"

explore: zendesk_tickets {
  group_label: "Metrics - Zendesk"
  join: extra_tags {
    type: left_outer
    sql: LEFT JOIN UNNEST(${zendesk_tickets.tags}) AS extra_tags;;
    relationship: one_to_many
  }
  join: selected_custom_field {
    type: left_outer
    sql: LEFT JOIN UNNEST(${zendesk_tickets.custom_fields_selected}) AS selected_custom_field;;
    relationship: one_to_many
  }
# Not an important field
#join: no_option_custom_field {
#    type: left_outer
#    sql: LEFT JOIN UNNEST(${zendesk_tickets.custom_fields_no_option}) AS no_option_custom_field;;
#    relationship: one_to_many }
}

explore: zendesk_custom_fields {
  group_label: "Custom Fields - Zendesk"
  join: zendesk_custom_fields__options {
    type: left_outer
    sql: LEFT JOIN UNNEST(${zendesk_custom_fields.options}) AS zendesk_custom_fields__options;;
    relationship: one_to_many
  }
}

explore: zendesk_summary_metrics {
  group_label: "Summary Metrics - Zendesk"
}
