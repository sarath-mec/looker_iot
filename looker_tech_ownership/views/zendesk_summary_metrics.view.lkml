# The name of this view in Looker is "Zendesk Summary Metrics"
view: zendesk_summary_metrics {

  view_label: "Fields"

  sql_table_name: `looker_tech_model.zendesk_summary_metrics` ;;

  dimension: created_last_0_30_days {
    type: number
    sql: ${TABLE}.created_last_0_30_days ;;
  }

  dimension: created_diff_31_60_days {
    type: number
    sql: ${TABLE}.created_diff_31_60_days ;;
  }

  dimension: resolved_last_0_30_days {
    type: number
    sql: ${TABLE}.resolved_last_0_30_days ;;
  }

  dimension: resolved_diff_31_60_days {
    type: number
    sql: ${TABLE}.resolved_diff_31_60_days ;;
  }

  dimension: highest_priority {
    type: number
    sql: ${TABLE}.highest_priority ;;
  }

  dimension: total_development {
    type: number
    sql: ${TABLE}.total_development ;;
  }

  dimension: total_open {
    type: number
    sql: ${TABLE}.total_open ;;
  }

  dimension: total_blocked {
    type: number
    sql: ${TABLE}.total_blocked ;;
  }

  dimension: total_idle_1w {
    type: number
    value_format_name: id
    sql: ${TABLE}.total_idle_1w ;;
  }

  dimension: satisfaction_percent {
    type: number
    sql: ${TABLE}.satisfaction_percent ;;
  }

}
