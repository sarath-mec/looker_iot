include: "/views/grafana_*.view.lkml"
#include: "/dashboards/grafana_*.dashboard.lookml"

explore: grafana_uptime_pivot {
  group_label: "Pivot - Grafana"
}
explore: grafana_uptime_metrics {
  group_label: "Metrics - Grafana"
}
