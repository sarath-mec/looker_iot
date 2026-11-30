include: "/views/jira_*.view.lkml"
include: "/dashboards/jira_*.dashboard.lookml"

explore: jira_issues {
  group_label: "Metrics - JIRA"
}
explore: jira_summary_metrics {
  group_label: "Metrics - JIRA"
}
