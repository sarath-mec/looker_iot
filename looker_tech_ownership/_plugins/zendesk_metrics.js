const visObject = {
  //////////////////////////////////////////////////////////////////////////////////////////
  // Set up the initial state of the visualization
  //////////////////////////////////////////////////////////////////////////////////////////
  create: function (element, config) {

    element.innerHTML = `
<!DOCTYPE html>
<html>
<head>
  <!--====================== Copy Starts Here ======================-->
  <style>
    @import url('https://fonts.googleapis.com/css2?family=Roboto&display=swap');
  </style>
  <style>
    .block {
      font-family: 'Roboto', sans-serif;
      text-align: center;
    }

    .title {
      font-size: 20px;
      color: #527074;
      padding: 5px;
    }

    table {
      width: 100%;
      border-spacing: 0 7px;
    }

    tr {
      box-shadow: 0px 3px 0px 0px #acacac;
      border-radius: 10px;
    }

    tr:nth-child(odd) {
      vertical-align: middle;
      background-color: #f8f6f5;
    }

    tr:nth-child(even) {
      vertical-align: middle;
      background-color: #f8f6f5;
    }

    td:nth-child(1) {
      text-align: left;
      padding: 5px;
      font-size: 14px;
      border-radius: 0px 0px 0px 10px;
    }

    td:nth-child(2) {
      text-align: center;
    }

    td:nth-child(3) {
      text-align: center;
      border-radius: 0px 0px 10px 0px;
    }

    .topstyle {
      font-size: 18px;
    }

    .substyle {
      font-size: 12px;
    }

    .topstyle1 {
      font-size: 13px;
    }

    .substyle1 {
      color: #555555;
      font-size: 10px;
    }

    a {
      color: inherit;
      text-decoration: inherit;
    }

    a:hover {
      text-decoration: underline;
    }

    .material-icons.md-24 {
      font-size: 24px;
      vertical-align: -8px;
    }
  </style>
</head>
<body>
  <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
  <div class="block">
    <img style="vertical-align:bottom;" src="https://cdn4.iconfinder.com/data/icons/logos-brands-5/24/zendesk-512.png" width="22" />
    <b class="title">Zendesk Tickets</b>
    <table>
      <colgroup>
        <col span="1" style="width: 30%; ">
        <col span="1" style="width: 35%; ">
        <col span="1" style="width: 35%; ">
      </colgroup>
      <tr style="color:#2b67e7;">
        <td><span class="material-icons md-24">add_circle</span><b> Created</b></td>
        <td>
          <b id="created_last_0_30_days" class="topstyle">
            <a href="{u}" target="_blank">{v}</a>
          </b>
          <br>
          <b class="substyle">Last 30 Days</b>
        </td>
        <td>
          <b id="created_diff_31_60_days" class="topstyle1">
            {s} <a href="{u}" target="_blank">{v}</a>
          </b>
          <br>
          <b class="substyle1">from 31-60 Days</b>
        </td>
      </tr>
      <tr style="color:#338459">
        <td><span class="material-icons md-24">check_circle</span><b> Resolved</b></td>
        <td>
          <b id="resolved_last_0_30_days" class="topstyle">
            <a href="{u}" target="_blank">{v}</a>
          </b>
          <br>
          <b class="substyle">Last 30 Days</b>
        </td>
        <td>
          <b id="resolved_diff_31_60_days" class="topstyle1">
            {s} <a href="{u}" target="_blank">{v}</a>
          </b>
          <br>
          <b class="substyle1">from 31-60 Days</b>
        </td>
      </tr>
      <tr style="color:#c13526">
        <td><span class="material-icons md-24">error</span><b> Highest</b></td>
        <td>
          <b id="highest_priority" class="topstyle">
            <a href="{u}" target="_blank">{v}</a>
          </b>
          <br>
          <b class="substyle">Priority Issues</b>
        </td>
        <td>
          <b id="total_development" class="topstyle1" style="color:#a84788">
            🧿 <a href="{u}" target="_blank">{v}</a>
          </b>
          <br>
          <b class="substyle1">In Development Review</b>
        </td>
      </tr>
      <tr style="color:purple">
        <td><span class="material-icons md-24">pause_circle</span><b> Delay</b></td>
        <td>
          <b id="total_blocked" class="topstyle">
            <a href="{u}" target="_blank">{v}</a>
          </b>
          <br>
          <b class="substyle">Currently Blocked</b>
        </td>
        <td>
          <b id="total_idle_1w" class="topstyle1" style="color:darkviolet">
            🔘 <a href="{u}" target="_blank">{v}</a>
          </b>
          <br>
          <b class="substyle1">Idle 1 Week</b>
        </td>
      </tr>
      <tr style="color:DarkOliveGreen">
        <td><span class="material-icons md-24">pending</span><b> Total</b></td>
        <td>
          <b id="total_open" class="topstyle">
            <a href="{u}" target="_blank">{v}</a>
          </b>
          <br>
          <b class="substyle">Pending Issues</b>
        </td>
        <td>
          <b id="satisfaction_percent" class="topstyle1" style="color:DeepPink">
            ⭐ <a href="{u}" target="_blank">{v} %</a>
          </b>
          <br>
          <b class="substyle1">Satisfaction Percent</b>
        </td>
      </tr>
    </table>
  </div>
  <!--====================== Copy Ends Here ======================-->
</body>
</html>
`;
    },

    //////////////////////////////////////////////////////////////////////////////////////////
    // Render in response to the data or settings changing
    //////////////////////////////////////////////////////////////////////////////////////////
    updateAsync: function (data, element, config, queryResponse, details, doneRendering) {

        // Clear any errors from previous updates
        this.clearErrors();

        function renderValues(rowData) {

            /* Basic Drilldown Dashboard URL*/
            drillldown_url = "https://your-instance.cloud.looker.com/dashboards/tech_ownership::zendesk_tickets?"

            /* Get the Values from the Row */
            created_last_0_30_days = rowData['created_last_0_30_days'];
            created_diff_31_60_days = rowData['created_diff_31_60_days'];
            resolved_last_0_30_days = rowData['resolved_last_0_30_days'];
            resolved_diff_31_60_days = rowData['resolved_diff_31_60_days'];
            highest_priority = rowData['highest_priority'];
            total_development = rowData['total_development'];
            total_blocked = rowData['total_blocked'];
            total_idle_1w = rowData['total_idle_1w'];
            total_open = rowData['total_open'];
            satisfaction_percent = rowData['satisfaction_percent'];


            /* Created Row */
            document.getElementById("created_last_0_30_days").innerHTML = document.getElementById("created_last_0_30_days").innerHTML
                .replace('{v}', created_last_0_30_days)
                .replace('{u}', drillldown_url + "Created+Date=31+day");
            if (created_diff_31_60_days > 0) { color = "red"; symbol = "▲"; } else { color = "green"; symbol = "▼"; };
            document.getElementById("created_diff_31_60_days").innerHTML = document.getElementById("created_diff_31_60_days").innerHTML
                .replace('{s}', symbol)
                .replace('{v}', created_diff_31_60_days)
                .replace('{u}', drillldown_url + "Created+Date=60+days+ago+for+30+days");

            document.getElementById("created_diff_31_60_days").style["color"] = color;

            /* Resolved Row */
            document.getElementById("resolved_last_0_30_days").innerHTML = document.getElementById("resolved_last_0_30_days").innerHTML
                .replace('{v}', resolved_last_0_30_days)
                .replace('{u}', drillldown_url + "Status+Bucket=Closed&Solved+Date=31+day");
            if (resolved_diff_31_60_days > 0) { color = "green"; symbol = "▲"; } else { color = "red"; symbol = "▼"; };
            document.getElementById("resolved_diff_31_60_days").innerHTML = document.getElementById("resolved_diff_31_60_days").innerHTML
                .replace('{s}', symbol)
                .replace('{v}', resolved_diff_31_60_days)
                .replace('{u}', drillldown_url + "Status+Bucket=Closed&Solved+Date=60+days+ago+for+30+days");
            document.getElementById("resolved_diff_31_60_days").style["color"] = color;

            /* Highest Row */
            document.getElementById("highest_priority").innerHTML = document.getElementById("highest_priority").innerHTML
                .replace('{v}', highest_priority)
                .replace('{u}', drillldown_url + "Status+Bucket=-Closed&Priority=high");
            document.getElementById("total_development").innerHTML = document.getElementById("total_development").innerHTML
                .replace('{v}', total_development)
                .replace('{u}', drillldown_url + "Status+Bucket=Development");

            /* Delay Row */
            document.getElementById("total_blocked").innerHTML = document.getElementById("total_blocked").innerHTML
                .replace('{v}', total_blocked)
                .replace('{u}', drillldown_url + "Status+Bucket=Blocked");
            document.getElementById("total_idle_1w").innerHTML = document.getElementById("total_idle_1w").innerHTML
                .replace('{v}', total_idle_1w)
                .replace('{u}', drillldown_url + "Status+Bucket=Open,Unknown&Created+Date=before+7+day+ago");

            /* Total Row */
            document.getElementById("total_open").innerHTML = document.getElementById("total_open").innerHTML
                .replace('{v}', total_open)
                .replace('{u}', drillldown_url + "Status+Bucket=-Closed");
            document.getElementById("satisfaction_percent").innerHTML = document.getElementById("satisfaction_percent").innerHTML
                .replace('{v}', (satisfaction_percent * 100).toFixed(0))
                .replace('{u}', drillldown_url + "Satisfaction=good,bad");
        };

        // Check if there is data available
        if (queryResponse.data && queryResponse.data.length == 1) {

            try {
                // Assuming only one row of data
                var queryRow = queryResponse.data[0];
                var rowData = {};

                for (const [metric_key, result] of Object.entries(queryRow)) {
                    var metric = metric_key.replace('zendesk_summary_metrics.', '');
                    rowData[metric] = result['value'];
                }

                // For Debugging the HTML Code
                //element.innerHTML = JSON.stringify(rowData, null, 2)
                renderValues(rowData)
            }
            catch (err) {
                element.innerHTML = err.message;
            }

        } else {

            // Handle the case where there is no data
            this.addError({ title: "Zendesk Metrics - Data Error", message: "Data Error from BigQuery Database. Check  `select * from looker_tech_model.zendesk_summary_metrics`" });
        }
        // We are done rendering! Let Looker know.
        doneRendering();
    }

};

looker.plugins.visualizations.add(visObject);
