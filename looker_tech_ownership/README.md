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

The ingestion code is in [`_pipelines/`](_pipelines) (see [Data pipelines](#data-pipelines)).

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

## Data pipelines

Every source lands in BigQuery: Zendesk and JIRA go through daily Airflow (Cloud Composer) DAGs into `looker_tech_model`, while GA4 and Grafana go through Cloud Functions called live by BigQuery remote functions in `looker_apis`.

| Source | Files | How it works |
| --- | --- | --- |
| Zendesk | [`daily-zendesk-bigquery-pipeline.py`](_pipelines/zendesk/daily-zendesk-bigquery-pipeline.py), [`zendesk-biquery-ddl.sql`](_pipelines/zendesk/zendesk-biquery-ddl.sql), [`script-zendesk_merge.sql`](_pipelines/zendesk/script-zendesk_merge.sql), [`settings.txt`](_pipelines/zendesk/settings.txt) | An Airflow DAG truncates a JSON dump table, then pulls tickets (a full load, or incremental by `updated_at`) together with custom-field definitions. A staging view parses the JSON and buckets each ticket's status and priority, the merge script upserts into `zendesk_tickets`, and `zendesk_summary_metrics` rolls everything up into one row. |
| JIRA | [`daily-jira_data_pipeline.py`](_pipelines/jira/daily-jira_data_pipeline.py), [`jira-biquery-ddl.sql`](_pipelines/jira/jira-biquery-ddl.sql), [`script-jira_merge.sql`](_pipelines/jira/script-jira_merge.sql), [`settings.txt`](_pipelines/jira/settings.txt) | The same pattern, using a JQL search with pagination. Statuses are bucketed into Open, Blocked, Deployment and Closed, and the results are merged into `jira_issues` and `jira_summary_metrics`. |
| GA4 | [`cloud_function-ga4_summary_data.py`](_pipelines/ga4/cloud_function-ga4_summary_data.py), [`ga4-bigquery-ddl.sql`](_pipelines/ga4/ga4-bigquery-ddl.sql) | A Cloud Function calls the GA4 Data API for each configured property, running them in parallel threads. It returns the last 30 days and the previous 30 days, with report-level and metric-level filters. The `ga4_summary_report` view unnests the result. |
| Grafana | [`cloud_function-grafana_uptime_data.py`](_pipelines/grafana/cloud_function-grafana_uptime_data.py), [`grafana-bigquery-ddl.sql`](_pipelines/grafana/grafana-bigquery-ddl.sql) | A Cloud Function sends Prometheus `probe_success` queries through the Grafana API for each group of hosts and period (1d, 7d, 30d). The `grafana_uptime_metrics` and `grafana_uptime_pivot` views expose the results. |

The `settings.txt` files show the Airflow Variables and Secret Manager JSON each DAG expects, with placeholder values. The `cloud_function-testing.sh` scripts call a deployed function with `curl`.

## Setup

1. Run the DDL scripts in `_pipelines/*/` and deploy the DAGs and Cloud Functions, replacing `<project_id>`, the GA4 `report_config` and the Grafana `report_filter` hosts with your own.
2. Point the `connection` in `models/tech_ownership.model.lkml` at your BigQuery connection, with the `looker_tech_model` and `looker_apis` datasets.
3. Replace the placeholder hosts:
   - `your-instance.cloud.looker.com`: your Looker instance (used for drill-down links in `_plugins/*.js`)
   - `your-subdomain.zendesk.com` and `your-site.atlassian.net`: in `views/zendesk_data.view.lkml` and `views/jira_data.view.lkml`
   - `your-grafana.example.com`: in `_plugins/grafana_metrics.js`
4. Edit `style_master_lookup` in `_plugins/ga4_metrics.js` so it maps your GA4 `datasource` names to their logos and links.
5. Build the Tech Ownership Summary by adding one tile per `*_summary_metrics`, `ga4_summary_report` or `grafana_uptime_pivot` explore and choosing the matching `x_*` visualization.
