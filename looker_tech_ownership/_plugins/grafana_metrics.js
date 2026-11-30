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
            font-size: 18px;
            color: #7a7b7b;
            padding: 5px;
        }

        table {
            width: 100%;
            border-spacing: 0 6px;
        }

        tr {
            box-shadow: 0px 3px 0px 0px #c3c4c4;
            border-radius: 10px;
        }

        tr:nth-child(odd) {
            vertical-align: middle;
            background-color: #f6f7f7;
        }

        tr:nth-child(even) {
            vertical-align: middle;
            background-color: #f6f7f7;
        }

        td:nth-child(1) {
            text-align: left;
            padding: 5px;
            font-size: 12px;
            border-radius: 0px 0px 0px 10px;
        }

        td:nth-child(2) {
            text-align: center;
        }

        td:nth-child(3) {
            text-align: center;
        }

        td:nth-child(4) {
            text-align: center;
            border-radius: 0px 0px 10px 0px;
        }

        .topstyle {
            font-size: 16px;
        }

        .substyle {
            font-size: 12px;
        }

        .topstyle1 {
            font-size: 12px;
        }

        .substyle1 {
            color: #ABACAC;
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
        <img style="vertical-align:bottom;"
            src="https://upload.wikimedia.org/wikipedia/commons/thumb/3/3b/Grafana_icon.svg/351px-Grafana_icon.svg.png"
            width="22" />
        <b class="title">Platform Service Uptime</b>
        <table>
            <colgroup>
                <col span="1" style="width: 40%; ">
                <col span="1" style="width: 20%; ">
                <col span="1" style="width: 20%; ">
                <col span="1" style="width: 20%; ">
            </colgroup>
            <tr style="color:#626262;">
                <td><span class="material-icons md-24">space_dashboard</span><a
                        href="https://your-grafana.example.com/d/your-dashboard-uid/overall-system-status?orgId=1&refresh=30s"
                        target="_blank"><b style="font-size: 14px"> Front-Line</b></a></td>
                <td>
                    <b id="fl_uptime_1d" class="topstyle">{v} %</b>
                    <br>
                    <b class="substyle">1 Day</b>
                </td>
                <td>
                    <b id="fl_uptime_7d_symbol" class="topstyle1">{s} </b>
                    <b id="fl_uptime_7d" class="topstyle1">{v} %</b>
                    <br>
                    <b class="substyle1">7 Days</b>
                </td>
                <td>
                    <b id="fl_uptime_30d_symbol" class="topstyle1">{s} </b>
                    <b id="fl_uptime_30d" class="topstyle1">{v} %</b>
                    <br>
                    <b class="substyle1">30 Days</b>
                </td>
            </tr>
            <tr style="color:#626262 ;">
                <td><span class="material-icons md-24">lan</span><a
                        href="https://your-grafana.example.com/d/your-dashboard-uid/overall-system-status?orgId=1&refresh=30s"
                        target="_blank"><b style="font-size: 14px"> Major-Supporting</b></a></td>
                <td>
                    <b id="ms_uptime_1d" class="topstyle">{v} %</b>
                    <br>
                    <b class="substyle">1 Day</b>
                </td>
                <td>
                    <b id="ms_uptime_7d_symbol" class="topstyle1">{s} </b>
                    <b id="ms_uptime_7d" class="topstyle1">{v} %</b>
                    <br>
                    <b class="substyle1">7 Days</b>
                </td>
                <td>
                    <b id="ms_uptime_30d_symbol" class="topstyle1">{s} </b>
                    <b id="ms_uptime_30d" class="topstyle1">{v} %</b>
                    <br>
                    <b class="substyle1">30 Days</b>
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

            /* Get the Values from the Row */
            fl_uptime_1d = (rowData['fl_uptime_1d'] * 100).toFixed(2);
            fl_uptime_7d = (rowData['fl_uptime_7d'] * 100).toFixed(2);
            fl_uptime_30d = (rowData['fl_uptime_30d'] * 100).toFixed(2);
            ms_uptime_1d = (rowData['ms_uptime_1d'] * 100).toFixed(2);
            ms_uptime_7d = (rowData['ms_uptime_7d'] * 100).toFixed(2);
            ms_uptime_30d = (rowData['ms_uptime_30d'] * 100).toFixed(2);

            /* Frontline Services*/
            if (fl_uptime_1d >= 99.9) { color = "LimeGreen"; } else if (fl_uptime_1d >= 99) { color = "Orange"; } else { color = "Tomato"; }
            document.getElementById("fl_uptime_1d").style["color"] = color;
            document.getElementById("fl_uptime_1d").innerHTML = document.getElementById("fl_uptime_1d").innerHTML.replace('{v}', fl_uptime_1d);

            if (fl_uptime_7d >= 99.9) { color = "LimeGreen"; } else if (fl_uptime_7d >= 99) { color = "Orange"; } else { color = "Tomato"; }
            document.getElementById("fl_uptime_7d").style["color"] = color;
            document.getElementById("fl_uptime_7d").innerHTML = document.getElementById("fl_uptime_7d").innerHTML.replace('{v}', fl_uptime_7d);
            if (fl_uptime_7d >= fl_uptime_1d) { color = "Green"; symbol = "▲"; } else { color = "Red"; symbol = "▼"; };
            document.getElementById("fl_uptime_7d_symbol").innerHTML = document.getElementById("fl_uptime_7d_symbol").innerHTML.replace('{s}', symbol);
            document.getElementById("fl_uptime_7d_symbol").style["color"] = color;

            if (fl_uptime_30d >= 99.9) { color = "LimeGreen"; } else if (fl_uptime_30d >= 99) { color = "Orange"; } else { color = "Tomato"; }
            document.getElementById("fl_uptime_30d").style["color"] = color;
            document.getElementById("fl_uptime_30d").innerHTML = document.getElementById("fl_uptime_30d").innerHTML.replace('{v}', fl_uptime_30d);
            if (fl_uptime_30d >= fl_uptime_7d) { color = "Green"; symbol = "▲"; } else { color = "Red"; symbol = "▼"; };
            document.getElementById("fl_uptime_30d_symbol").innerHTML = document.getElementById("fl_uptime_30d_symbol").innerHTML.replace('{s}', symbol);
            document.getElementById("fl_uptime_30d_symbol").style["color"] = color;



            /* Major Supporting Services*/
            if (ms_uptime_1d >= 99.9) { color = "LimeGreen"; } else if (ms_uptime_1d >= 99) { color = "Orange"; } else { color = "Tomato"; }
            document.getElementById("ms_uptime_1d").style["color"] = color;
            document.getElementById("ms_uptime_1d").innerHTML = document.getElementById("ms_uptime_1d").innerHTML.replace('{v}', ms_uptime_1d);

            if (ms_uptime_7d >= 99.9) { color = "LimeGreen"; } else if (ms_uptime_7d >= 99) { color = "Orange"; } else { color = "Tomato"; }
            document.getElementById("ms_uptime_7d").style["color"] = color;
            document.getElementById("ms_uptime_7d").innerHTML = document.getElementById("ms_uptime_7d").innerHTML.replace('{v}', ms_uptime_7d);
            if (ms_uptime_7d >= ms_uptime_1d) { color = "Green"; symbol = "▲"; } else { color = "Red"; symbol = "▼"; };
            document.getElementById("ms_uptime_7d_symbol").innerHTML = document.getElementById("ms_uptime_7d_symbol").innerHTML.replace('{s}', symbol);
            document.getElementById("ms_uptime_7d_symbol").style["color"] = color;

            if (ms_uptime_30d >= 99.9) { color = "LimeGreen"; } else if (ms_uptime_30d >= 99) { color = "Orange"; } else { color = "Tomato"; }
            document.getElementById("ms_uptime_30d").style["color"] = color;
            document.getElementById("ms_uptime_30d").innerHTML = document.getElementById("ms_uptime_30d").innerHTML.replace('{v}', ms_uptime_30d);
            if (ms_uptime_30d >= ms_uptime_7d) { color = "Green"; symbol = "▲"; } else { color = "Red"; symbol = "▼"; };
            document.getElementById("ms_uptime_30d_symbol").innerHTML = document.getElementById("ms_uptime_30d_symbol").innerHTML.replace('{s}', symbol);
            document.getElementById("ms_uptime_30d_symbol").style["color"] = color;

        };

        // Check if there is data available
        if (queryResponse.data && queryResponse.data.length == 2) {

            try {
                // Two Rows of Data 1. Front-Line 2. Major-Supporting
                var queryRow = queryResponse.data;
                var rowData = {};

                for (row in queryRow) {
                    if (queryRow[row]['grafana_uptime_pivot.report']['value'] == 'Front-Line') {
                        var prefix = 'fl_'
                    }
                    else if (queryRow[row]['grafana_uptime_pivot.report']['value'] == 'Major-Supporting') {
                        var prefix = 'ms_'
                    }
                    for (const [metric_key, result] of Object.entries(queryRow[row])) {
                        var metric = metric_key.replace('grafana_uptime_pivot.', '');
                        if (metric != 'report') {
                            rowData[prefix + metric] = result['value'];
                        }
                    }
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
            this.addError({ title: "Grafana Metrics - Data Error", message: "Data Error from BigQuery Database. Check  `select * from looker_grafana.grafana_uptime_pivot`" });
        }
        // We are done rendering! Let Looker know.
        doneRendering();
    }

};

looker.plugins.visualizations.add(visObject);
