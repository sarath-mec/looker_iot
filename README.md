# looker_iot

A personal sandbox repo for Looker work on an IoT device-monitoring use case. It is public so that a Looker instance can pull it in as a remote dependency (for example, to load custom visualizations from GitHub).

## What's in here

| Path | Description |
| --- | --- |
| `plugins/x_single_line.js` | Custom Looker visualization (`~Single Line`) that puts every dimension value of a query on one line. |
| `IOT Dashboard.gif` | Demo of the IoT *Region Level Map* dashboard. |
| `Geo.gif` | Demo of the BigQuery geo logic behind the map pins. |

## Dashboards

### IoT Region Level Map

![IoT Dashboard](IOT%20Dashboard.gif)

A LookML dashboard showing a device fleet's health by region:

- **Filters:** Pins Shown in Map (Valid / Both / Void), Heartbeat, Activity and Region.
- **Map:** clustered device pins on a Google map, with a legend for heartbeat status (Live, Lost, Error, Never, Defective).
- **Summary strip:** last heartbeat and activity times, total device count and table row count.
- **Detail table:** device counts by map pin, heartbeat, activity bucket (Current Week / Month / Quarter…) and region, with average heartbeat and activity age, colour-coded per status.

### Geo point distribution (BigQuery)

![Geo](Geo.gif)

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

## Custom visualization: `~Single Line`

`plugins/x_single_line.js` registers a visualization through `looker.plugins.visualizations.add`. It:

- goes through every row and dimension in the result and concatenates the formatted cells with `LookerCharts.Utils.htmlForCell`
- right-aligns the text and centres it vertically
- has a **Font Size** option: Large (24px) or Small (10px)

It is meant for compact text tiles, such as the "Heartbeat: 40 minutes ago · Activity: 13 hours ago" status strip on the dashboard above.

### Using it in Looker

**Option 1: Admin → Visualizations**

1. Go to **Admin → Platform → Visualizations → Add Visualization**.
2. Set the ID to `x_single_line`, the label to `~Single Line`, and the main URL to the raw file:
   `https://raw.githubusercontent.com/sarath-mec/looker_iot/main/plugins/x_single_line.js`

**Option 2: Project manifest**

Import this repo as a remote dependency in your LookML project's `manifest.lkml` and declare the visualization:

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
```

## Notes

- This is a personal or sample repo, not a production project. The LookML model, the BigQuery datasets and the `ranked_point` UDF are not included.
- Anything committed here is public, because Looker pulls from this repo without credentials.
