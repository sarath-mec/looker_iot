# The name of this view in Looker is "Ga4 Summary Report"
view: ga4_summary_report {

  sql_table_name: `looker_apis.ga4_summary_report` ;;

  dimension: report_order {
    primary_key: yes
    type: number
    sql: ${TABLE}.report_order ;;
  }

  dimension: datasource {
    type: string
    sql: ${TABLE}.datasource ;;
  }

  dimension: property_id {
    type: string
    sql: ${TABLE}.property_id ;;
  }

  dimension: metrics {
    type: string
    sql: TO_JSON_STRING(${TABLE}.metrics);;
  }

}
