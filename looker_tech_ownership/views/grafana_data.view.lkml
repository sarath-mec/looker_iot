#=======================================================================
# The name of this view in Looker is "Grafana Uptime Pivot"
#-----------------------------------------------------------------------
view: grafana_uptime_pivot {

  view_label: "Fields"

  sql_table_name: `looker_apis.grafana_uptime_pivot` ;;

  dimension: report {
    type: string
    description: "Report Type - `Front-Line` or `Major-Supporting`"
    sql: ${TABLE}.report ;;
  }

  measure: uptime_1d {
    type: max
    label: "  Uptime 1d"
    description: "Minimum Uptime Metrics Percentage for 1 Day"
    sql: ${TABLE}.uptime_1d ;;
    value_format_name: percent_2
  }

  measure: uptime_7d {
    type: max
    label: " Uptime 7d"
    description: "Minimum Uptime Metrics Percentage for 7 Days"
    sql: ${TABLE}.uptime_7d ;;
    value_format_name: percent_2
  }

  measure: uptime_30d {
    type: max
    label: "Uptime 30d"
    description: "Minimum Uptime Metrics Percentage for 30 Days"
    sql: ${TABLE}.uptime_30d ;;
    value_format_name: percent_2
  }

}

#=======================================================================
# The name of this view in Looker is "Grafana Uptime Metrics"
#-----------------------------------------------------------------------
view: grafana_uptime_metrics {

  view_label: "Fields"

  sql_table_name: `looker_apis.grafana_uptime_metrics` ;;

  dimension: report {
    type: string
    description: "Report Type - `Front-Line` or `Major Supporting`"
    sql: ${TABLE}.report ;;
  }

  dimension: period {
    type: string
    description: "Report Period - `1d`, '7d' or `30d`"
    sql: ${TABLE}.period ;;
    order_by_field: period_days
  }

  dimension: period_days {
    hidden: yes
    type: number
    description: "Report Period Days As Integer - 1, 7 or 30"
    sql: ${TABLE}.period_days ;;
  }

  measure: uptime {
    type: max
    description: "Minimum Uptime Metrics Percentage"
    sql: ${TABLE}.uptime ;;
    value_format_name: percent_2
  }

}
