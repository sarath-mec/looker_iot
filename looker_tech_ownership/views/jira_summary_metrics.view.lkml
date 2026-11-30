# The name of this view in Looker is "Jira Summary Metrics"
# Used with Custom Visualisation x_Jira_Metrics
view: jira_summary_metrics {

  view_label: "Fields"

  sql_table_name: `looker_tech_model.jira_summary_metrics` ;;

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

  dimension: total_open {
    type: number
    sql: ${TABLE}.total_open ;;
  }

  dimension: total_deployment {
    type: number
    sql: ${TABLE}.total_deployment ;;
  }

  dimension: total_blocked {
    type: number
    sql: ${TABLE}.total_blocked ;;
  }

}
