# looker_iot

A personal repo of Looker work: dashboards, LookML and custom visualizations I have built. It is public so that a Looker instance can pull it in as a remote dependency, for example to load custom visualizations straight from GitHub.

> Everything here is sample or sanitized. Company, customer and person names, hostnames and IDs have been removed or replaced with placeholders, and are blurred in the GIFs.

## About this code: written by hand, tidied up with AI

I wrote all of the code in this repo by hand about 3–4 years ago (2022–2023), without any AI assistance. That covers the LookML models, views, explores and dashboards, the custom HTML visualizations, the BigQuery SQL and geo logic, and the Airflow and Cloud Function data pipelines.

In 2026 I used an AI coding assistant (Claude Code) only to get the repo ready to publish. It:

- **Wrote the documentation:** this README and `looker_tech_ownership/README.md`.
- **Removed company and customer details:** it replaced company, customer and product names, hostnames, emails, GCP project IDs, GA4 property IDs and internal project names with generic placeholders.
- **Edited the demo GIFs:** it blurred names, ticket details and hostnames frame by frame, and replaced the dashboard title on screen.
- **Renamed the dashboard:** it changed the original "CTO" naming to *Tech Ownership Summary* in folders, files and LookML identifiers.
- **Made a few small fixes:**
  - a text fallback when a GA4 property has no logo
  - example settings keys corrected to match what the DAGs read
  - a `.gitignore`

The dashboard design, the data modelling and how the code works are unchanged from the original hand-written work.

## Contents

| Path | What it is |
| --- | --- |
| [`looker_tech_ownership/`](looker_tech_ownership) | LookML project and **custom HTML visualizations** for the Tech Ownership Summary |
| [`plugins/x_single_line.js`](plugins/x_single_line.js) | `~Single Line` custom visualization |
| `Tech Ownership Summary.gif` | Demo of the Tech Ownership Summary and its drill-downs |
| `IOT Dashboard.gif` | Demo of the IoT Region Level Map dashboard |
| `Geo.gif` | Demo of the BigQuery geo logic behind the IoT map pins |

---

## 1. Tech Ownership Summary

![Tech Ownership Summary](Tech%20Ownership%20Summary.gif)

A one-page view of the technology estate a team owns: support tickets, engineering issues, web analytics and platform uptime in one place. Each summary tile is a **custom HTML visualization**: a Looker JavaScript plugin that renders query results into a styled HTML/CSS card, with trend arrows and clickable numbers that open filtered drill-down dashboards.

| Tile | Visualization | Shows |
| --- | --- | --- |
| Zendesk Tickets | `x_Zendesk_Metrics` | Created / resolved (last 30 days vs previous 30), highest priority, blocked, idle, total pending, satisfaction % |
| Customer Issues (JIRA) | `x_Jira_Metrics` | Created / resolved trend, highest priority, in deployment review, pending, blocked |
| Google Analytics Summary | `x_GA4_Metrics` | Users, sessions, engagement and conversions for each GA4 property vs the previous period |
| Platform Service Uptime | `x_Grafana_Metrics` | 1, 7 and 30-day uptime for front-line and supporting services |
| Tag word clouds | — | Project tags on pending JIRA issues, field tags on pending Zendesk tickets |

The GIF also shows the drill-down flow: the Zendesk and JIRA detail dashboards (LookML), a Grafana uptime board and a Looker Studio web-analytics report.

**Data flow:** Zendesk, JIRA, GA4 and Grafana APIs → daily Airflow DAGs and Cloud Functions → BigQuery → LookML views and explores → custom HTML visualizations.

The full LookML, plugin code, sample HTML, data pipelines (Airflow DAGs, Cloud Functions, BigQuery DDL) and setup steps are in [`looker_tech_ownership/README.md`](looker_tech_ownership/README.md).

---

## 2. IoT Region Level Map

![IoT Dashboard](IOT%20Dashboard.gif)

A LookML dashboard showing a device fleet's health by region:

- **Filters:** Pins Shown in Map (Valid / Both / Void), Heartbeat, Activity and Region.
- **Map:** clustered device pins on a Google map, with a legend for heartbeat status (Live, Lost, Error, Never, Defective).
- **Summary strip:** last heartbeat and activity times, total device count and table row count.
- **Detail table:** device counts by map pin, heartbeat, activity bucket (Current Week / Month / Quarter…) and region, with average heartbeat and activity age, colour-coded per status.

### Geo point distribution (BigQuery)

![Geo](Geo.gif)

> I asked how to do this on Stack Overflow: [Giving a spatial GEOGPOINT in BigQuery, how can we plot X points surrounded equally?](https://stackoverflow.com/questions/77226936/giving-a-spatial-geogpoint-in-bigquery-how-can-we-plot-x-points-surrounded-equa)

Devices without exact coordinates are spread around a central point so they don't stack on one map pin. A BigQuery UDF, `looker_iot_model.ranked_point`, places `num_points` points evenly on a circle around a `geo_point`, and the circle's diameter scales with the map zoom level. The GIF shows this in BigQuery Geo Viz with 48 points around San Francisco:

```sql
WITH params AS (
  SELECT
    ST_GEOGPOINT(-122.4194, 37.7749) AS geo_point, -- central point
    48 AS num_points,                              -- number of points needed
    14 AS zoom                                     -- zoom level / diameter
)
SELECT
  seq,
  looker_iot_model.ranked_point(STRUCT(geo_point, seq, num_points), zoom) AS circular_geo_point,
  POW(2, (20 - zoom)) AS size
FROM params
```

The IoT LookML model, its BigQuery datasets and the `ranked_point` UDF are not included in this repo.

---

## 3. Custom visualization: `~Single Line`

`plugins/x_single_line.js` registers a visualization through `looker.plugins.visualizations.add`. It:

- goes through every row and dimension in the result and concatenates the formatted cells with `LookerCharts.Utils.htmlForCell`
- right-aligns the text and centres it vertically
- has a **Font Size** option: Large (24px) or Small (10px)

It is meant for compact text tiles, such as the "Heartbeat: 40 minutes ago · Activity: 13 hours ago" status strip on the IoT dashboard.

---

## Using these visualizations in Looker

**Option 1: Admin → Visualizations**

1. Go to **Admin → Platform → Visualizations → Add Visualization**.
2. Set the ID and label, and use the raw GitHub URL as the main URL, for example:
   `https://raw.githubusercontent.com/sarath-mec/looker_iot/main/plugins/x_single_line.js`

**Option 2: Project manifest**

Import this repo as a remote dependency in your LookML project's `manifest.lkml` and declare the visualizations you want:

```lookml
remote_dependency: looker_iot {
  url: "https://github.com/sarath-mec/looker_iot"
  ref: "main"
}

visualization: {
  id: "x_single_line"
  label: "~Single Line"
  file: "//looker_iot/plugins/x_single_line.js"
}

visualization: {
  id: "x-Zendesk-Metrics"
  label: "x_Zendesk_Metrics"
  file: "//looker_iot/looker_tech_ownership/_plugins/zendesk_metrics.js"
}
```

`looker_tech_ownership/` is also a complete LookML project in its own right, with its own `manifest.lkml`.
