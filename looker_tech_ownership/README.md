# looker_tech_ownership

A LookML project behind the **Tech Ownership Summary**: one Looker page that sums up the technology a team owns: support tickets, engineering issues, website analytics and platform uptime.

![Tech Ownership Summary](../Tech%20Ownership%20Summary.gif)

> Company, customer, project, ticket and host names have been removed or replaced with placeholders. Names in the GIF are blurred.

## How it works

Each summary tile on the dashboard is a **custom HTML visualization**: a JavaScript plugin registered with `looker.plugins.visualizations.add`. The plugin takes a single-row query result and renders it into a hand-built HTML/CSS card with Material Icons, coloured trend arrows (▲ ▼) and drill-down links. Clicking a number opens a filtered LookML dashboard (for example, *Status Bucket = Blocked*).

```
Source APIs ──► daily pipelines ──► BigQuery ──► LookML views / explores ──► custom HTML visualizations
(Zendesk, JIRA,   (Airflow DAGs,      (looker_tech_model,                     (_plugins/*.js)
 GA4, Grafana)     Cloud Functions)    looker_apis)                                │
                                                                                   ▼
                                                                  drill-down LookML dashboards
```

The ingestion pipelines (Airflow DAGs, Cloud Functions and BigQuery DDL/merge scripts) are not included in this repo.

## Custom visualizations

All of these are declared in [`manifest.lkml`](manifest.lkml).

| Visualization | File | Explore / view | What it renders |
| --- | --- | --- | --- |
| `x_Zendesk_Metrics` | [`_plugins/zendesk_metrics.js`](_plugins/zendesk_metrics.js) | `zendesk_summary_metrics` | Created / resolved (last 30 days vs 31–60), highest priority, in development review, blocked, idle for 1 week, total pending, satisfaction % |
| `x_Jira_Metrics` | [`_plugins/jira_metrics.js`](_plugins/jira_metrics.js) | `jira_summary_metrics` | Created / resolved trend, highest priority, in deployment review, total pending, currently blocked |
| `x_GA4_Metrics` | [`_plugins/ga4_metrics.js`](_plugins/ga4_metrics.js) | `ga4_summary_report` | One row per GA4 property: users, sessions, engagement and conversions, with % change from the previous period (uses jQuery) |
| `x_Grafana_Metrics` | [`_plugins/grafana_metrics.js`](_plugins/grafana_metrics.js) | `grafana_uptime_pivot` | 1, 7 and 30-day uptime for front-line and major-supporting services |
| `x_Query_Response` | [`_plugins/query_response.js`](_plugins/query_response.js) | any | Debug helper that prints the raw `queryResponse` as JSON |

[`_plugins/sample/`](_plugins/sample) has standalone HTML versions of each card with hard-coded sample data, so you can adjust the layout in a browser without Looker.

## LookML layout

| Folder | Contents |
| --- | --- |
| [`models/`](models) | `tech_ownership.model.lkml`: BigQuery connection, explore includes and a 1-hour caching datagroup |
| [`explores/`](explores) | Explores for Zendesk (with unnested tags and custom fields), JIRA, GA4 and Grafana |
| [`views/`](views) | Ticket and issue detail views, single-row `*_summary_metrics` views that feed the cards, GA4 summary and Grafana uptime views |
| [`dashboards/`](dashboards) | `zendesk_tickets` and `jira_issues`: filterable drill-down grids opened from the cards |

Features used in the detail views:

- Liquid `html:` for priority colours, satisfaction icons and tag/label chips
- `link:` parameters to jump to the source ticket or to a filtered drill-down dashboard
- `tier` dimensions for age buckets, plus *Age in Days* and *Idle Since Days* measures

## Setup

1. Point the `connection` in `models/tech_ownership.model.lkml` at your BigQuery connection, with the `looker_tech_model` and `looker_apis` datasets.
2. Replace the placeholder hosts:
   - `your-instance.cloud.looker.com`: your Looker instance (used for drill-down links in `_plugins/*.js`)
   - `your-subdomain.zendesk.com` and `your-site.atlassian.net`: in `views/zendesk_data.view.lkml` and `views/jira_data.view.lkml`
   - `your-grafana.example.com`: in `_plugins/grafana_metrics.js`
3. Edit `style_master_lookup` in `_plugins/ga4_metrics.js` so it maps your GA4 `datasource` names to their logos and links.
4. Build the Tech Ownership Summary by adding one tile per `*_summary_metrics`, `ga4_summary_report` or `grafana_uptime_pivot` explore and choosing the matching `x_*` visualization.
