# The name of this view in Looker is " Zendesk Custom Fields"
view: zendesk_custom_fields {

  view_label: " Fields"

  sql_table_name: `looker_tech_model._zendesk_custom_fields` ;;

  dimension: id {
    primary_key: yes
    type: number
    label: "   ID"
    description: "Custom Field Id"
    sql: ${TABLE}.id ;;
    value_format_name: id
  }

  dimension: title {
    type: string
    label: "   Title"
    description: "Custom Field Title"
    sql: ${TABLE}.title ;;
  }

  dimension: description {
    type: string
    label: "  Description"
    description: "Custom Field Description"
    sql: ${TABLE}.description ;;
  }

  dimension: type {
    type: string
    label: "  Type"
    description: "Custom Field Type"
    sql: ${TABLE}.type ;;
  }

  dimension: active {
    type: yesno
    label: " Active"
    description: "Custom Field Active or Not"
    sql: ${TABLE}.active ;;
  }

  dimension: required {
    type: yesno
    label: " Required"
    description: "Custom Field Required or Not"
    sql: ${TABLE}.required ;;
  }

  dimension: removable {
    type: yesno
    label: " Removable"
    description: "Custom Field Removable or Not"
    sql: ${TABLE}.removable ;;
  }

  dimension: editable_in_portal {
    type: yesno
    label: "Editable In Portal"
    description: "Custom Field Editable In Portal or Not"
    sql: ${TABLE}.editable_in_portal ;;
  }

  dimension: required_in_portal {
    type: yesno
    label: "Required In Portal"
    description: "Custom Field Required In Portal or Not"
    sql: ${TABLE}.required_in_portal ;;
  }

  dimension: visible_in_portal {
    type: yesno
    label: "Visible In Portal"
    description: "Custom Field Visible In Portal or Not"
    sql: ${TABLE}.visible_in_portal ;;
  }

  dimension: _options_count {
    hidden:  yes
    type: number
    description: "Custom Field Count of Options to Choose from"
    sql: ${TABLE}.options_count ;;
  }

  dimension: options {
    hidden: yes
    sql: ${TABLE}.options ;;
  }

  measure: options_count {
    type: sum
    label: "Total Options"
    description: "Custom Field Count of Options to Choose from"
    sql: ${TABLE}.options_count ;;
    value_format_name: id
  }

  measure: count {
    type: count
    label: "Count of IDs"
    drill_fields: [id]
    value_format_name: id
  }

}

# The name of this view in Looker is " Zendesk Custom Fields Options"
view: zendesk_custom_fields__options {

  view_label: "Options"

  dimension: key {
    type: string
    label: "Key"
    description: "Option Key"
    sql: ${TABLE}.key ;;
  }

  dimension: name {
    type: string
    label: "Name"
    description: "Option Name"
    sql: ${TABLE}.name ;;
  }

}
