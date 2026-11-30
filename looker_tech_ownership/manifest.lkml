project_name: "Tech-Ownership-Summary"

# # Use local_dependency: To enable referencing of another project
# # on this instance with include: statements
#
# local_dependency: {
#   project: "name_of_other_project"
# }

visualization: {
  id: "x-GA4-Metrics"
  label: "x_GA4_Metrics"
  file: "_plugins/ga4_metrics.js"
  dependencies: [ "https://code.jquery.com/jquery-3.7.1.min.js" ]
}

visualization: {
  id: "x-Grafana-Metrics"
  label: "x_Grafana_Metrics"
  file: "_plugins/grafana_metrics.js"
}

visualization: {
  id: "x-Jira-Metrics"
  label: "x_Jira_Metrics"
  file: "_plugins/jira_metrics.js"
}

visualization: {
  id: "x-Zendesk-Metrics"
  label: "x_Zendesk_Metrics"
  file: "_plugins/zendesk_metrics.js"
}

visualization: {
  id: "x-Query-Response"
  label: "x_Query_Response"
  file: "_plugins/query_response.js"
}
