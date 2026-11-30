# looker_iot

> [!NOTE]
> **Archived, read-only.** This repo is kept as a portfolio piece and is no longer maintained. The code dates from 2022–2023 and targets the Looker, BigQuery, Airflow and GA4 APIs as they were then, so expect some of it to need updating before it runs today. **The ideas are the useful part:** borrow the patterns freely; treat the code as a reference, not a drop-in.

A personal repo of Looker work: dashboards, LookML and custom visualizations I have built. It was public so that a Looker instance could pull it in as a remote dependency, for example to load custom visualizations straight from GitHub.

> Everything here is sample or sanitized. Company, customer and person names, hostnames and IDs have been removed or replaced with placeholders, and are blurred in the GIFs.

## Ideas worth borrowing

If you only skim one section, make it this one. Each idea is explained in more detail further down.

| Idea | Where |
| --- | --- |
| **Custom HTML tiles as Looker plugins:** render query results into styled KPI cards with trend arrows and clickable drill-down numbers | [Section 1](#1-tech-ownership-summary), [`looker_tech_ownership/_plugins/`](looker_tech_ownership/_plugins) |
| **One nested table for a whole hierarchy:** pre-aggregate Region → Hub → Territory → Account → Device into a single row structure, unnest only as deep as the query needs, keep it in BI Engine for instant drill-downs | [How the explores work](#how-the-explores-work) |
| **Level-aware LookML fields:** use Liquid `_in_query` so one "Geo Point" or "Device Count" field switches to the right level's pre-computed value | [How the explores work](#how-the-explores-work) |
| **Store totals, not averages:** keep sum and count per level so every rollup is an exact weighted mean | [How the explores work](#how-the-explores-work) |
| **Stable legend colours:** inject placeholder rows for every status so filters never reshuffle map colours | [How the explores work](#how-the-explores-work) |
| **Map pins that never overlap:** fan co-located pins into rings computed in Web Mercator tile space, two rings for large groups, a "Void" cluster for devices with no GPS | [Map pins that never overlap](#the-part-i-find-most-interesting-map-pins-that-never-overlap) |
| **Change-only incremental loads with data-quality checks:** write history only when a record changes, reject stale, future or GPS-less records | [The main idea](#the-main-idea), [`looker_tech_ownership/_pipelines/`](looker_tech_ownership/_pipelines) |
| **Refresh-marker caching:** a marker table drives the Looker datagroup so dashboards reload exactly when new data lands | [The main idea](#the-main-idea) |

### If you want to reuse the code

- Check current Looker plugin, BigQuery and GA4 Data API docs first; several APIs used here have changed since 2023.
- If you import this repo as a LookML remote dependency, pin `ref` to a commit SHA rather than `main`.
- Issues and pull requests are closed. Fork it if you want to build on it.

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
| `IOT Dashboard.gif` | Demo of the IoT Region Level Map dashboard (see [section 2](#2-iot-device-health-dashboards)) |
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

## 2. IoT Device Health Dashboards

![IoT Dashboard](IOT%20Dashboard.gif)

A set of LookML dashboards that track the health of a fleet of field IoT devices. The GIF shows the Region Level Map:

- **Filters:** Pins Shown in Map (Valid / Both / Void), Heartbeat, Activity and Region.
- **Map:** clustered device pins on a Google map, with a legend for heartbeat status (Live, Lost, Error, Never, Defective).
- **Summary strip:** last heartbeat and activity times, total device count and table row count.
- **Detail table:** device counts by map pin, heartbeat, activity bucket (Current Week / Month / Quarter…) and region, with average heartbeat and activity age, colour-coded per status.

> The LookML project and pipelines behind these dashboards are not published here, because they are tied to a client's data model. This section explains the ideas in prose instead.

### The main idea

The project answers one operational question: **which devices have gone quiet, where are they, and who owns them?** It does this with two signals per device:

- **Heartbeat:** is the device still checking in? Each device is classified as *Live*, *Lost*, *Error*, *Never* (never reported) or *Defective*.
- **Activity:** when did it last do real work in the field? Each device falls into an age bucket: *Current Week*, *Month*, *Quarter*, *Year* or *Over a Year*.

Two Airflow pipelines feed BigQuery:

- **Daily:** loads the device master list, the ownership hierarchy and the latest activity.
- **Hourly:** loads heartbeats incrementally. Only records that actually changed are written to the history, and incoming records are checked for bad data such as stale timestamps, future timestamps, missing GPS and invalid status.

After each run, BigQuery rebuilds a pre-aggregated reporting layer. A refresh marker table drives Looker's cache, so dashboards reload as soon as new data lands and never before.

Every device belongs to a five-level ownership hierarchy: **Region → Hub → Territory/Rep → Customer account → Device**. There is one dashboard per level, plus:

- a device history search;
- a heartbeat/activity calendar;
- a "performance within hierarchy" bubble chart: device count as bubble size, average activity age on X, average heartbeat age on Y.

### How the explores work

- **One hierarchical explore drives all five map dashboards.** Instead of five separate models, a single pre-aggregated table stores the whole hierarchy nested inside itself: regions contain hubs, which contain territories, and so on down to devices. Each level already carries its own totals. The explore unnests only as deep as the fields a user picks.
- **Instant drill-downs: one nested table in memory, no joins.** The whole hierarchy lives in a single small table, kept in memory by BigQuery BI Engine. Every dashboard query is a read of that one table. Going from region to hub, territory, customer account and device only unnests arrays that are already inside the row; no table is joined at query time. Drilling from region to a single device therefore feels instant, with no wait between clicks.
- **Level-aware fields.** The location, hierarchy label and every measure use Liquid (`_in_query`) to detect the deepest level in the query and switch to that level's pin and pre-computed totals. Region-level queries never touch device rows, so the same "Geo Point" or "Device Count" field works at every level.
- **Averages that don't skew.** Each level stores *total age* and *device count* rather than an average, so the dashboards report an exact weighted mean. They never average a set of averages.
- **Filters that follow you down.** Every drill-down link carries the current map-pin mode, heartbeat, activity and parent hierarchy filters into the next dashboard. Clicking a region opens the hub view already filtered, and so on down to one device's history.
- **A legend that never changes colour.** The pipeline adds empty placeholder rows for every heartbeat status, and the custom filters always let those rows through. Every status therefore stays in the map legend with a fixed colour, even when a filter leaves no devices in that state.
- **Partition pruning in the history explore.** The device history explore uses templated filters to push the selected device and date range into the history subqueries. BigQuery then scans only the partitions it needs, not the whole history.
- **A flat explore for analysts.** Alongside the hidden map explore, a flat device-level explore exposes every attribute for ad-hoc analysis. The map explore is reserved for the formatted dashboards.

### The part I find most interesting: map pins that never overlap

A map of thousands of devices has two problems:

- many pins share the same location;
- some devices have no GPS fix at all.

The project solves both in SQL, before Looker draws anything:

1. **Pins sit at the centroid of their children.** A hub's pin sits at the geographic centre of its territories, a territory's pin at the centre of its customer accounts, and so on.
2. **Pins that share a spot are fanned out into a ring.** At each level, one location can hold several heartbeat × activity combinations. These are spread evenly around a circle in status order, with the first one (healthiest heartbeat and most recent activity) kept at the centre.
3. **The ring is calculated in map-tile space, not in degrees.** The UDF projects the point into Web Mercator tile coordinates for a given zoom level, offsets it by sine and cosine around the circle, and projects it back to latitude and longitude. The ring therefore has the same on-screen size wherever it is on the globe, with no stretching near the poles. Each hierarchy level uses its own zoom (deeper levels use tighter rings), so the pins look right at the zoom each dashboard opens at.
4. **Large groups get two rings.** Up to 12 pins fit on one ring. For more, about a third go on an inner ring and the rest on an outer ring at twice the radius, so pins never touch.
5. **Devices without GPS are parked in a "Void" cluster.** They are placed at a fixed point in the ocean and arranged in the same rings, ordered by hierarchy. They stay visible and clickable instead of disappearing. The *Pins Shown in Map* parameter (Valid / Both / Void) then filters valid and void pins on the dashboard.

All of this is computed once per pipeline run and stored as plain coordinates, so the dashboards stay fast. The Stack Overflow question below is where this circle logic started.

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

The IoT LookML model, its BigQuery datasets and the full `ranked_point` UDF are not included in this repo.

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
