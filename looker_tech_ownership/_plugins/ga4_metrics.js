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
            color: #757575;
            padding: 5px;
        }

        table {
            width: 100%;
            border-spacing: 0 7px;
        }

        tr {
            box-shadow: 0px 3px 0px 0px #acacac;
            border-radius: 10px;
            vertical-align: middle;
            background-color: #f7f7f7;
        }

        td {
            text-align: center;
            padding: 3px;
            border-radius: 0px 0px 0px 0px;
        }

        td:first-child {
            text-align: left;
            padding: 0px;
            border-radius: 0px 0px 0px 10px;
        }

        td:nth-child(1) {
            padding: 0px;
        }

        td:last-child {
            border-radius: 0px 0px 10px 0px;
        }

        .metricstyle {
            font-size: 12px;
            color: #5f6368;
        }

        .topstyle {
            font-size: 16px;
            color: #5f6368;
        }

        .substyle {
            font-size: 11px;
            color: #5f6368;
        }

        a {
            color: inherit;
            text-decoration: inherit;
        }

        a:hover {
            text-decoration: underline;
        }

    </style>
</head>

<body>
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <div class="block">
        <img style="vertical-align:bottom;"
            src="https://upload.wikimedia.org/wikipedia/commons/thumb/7/77/GAnalytics.svg/1200px-GAnalytics.svg.png"
            width="25" />
        <b class="title">Google Analytics Summary: Last 30 Days vs Previous Period</b>
        <table id="ga4_table">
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
        $('#ga4_table').empty();

        // Map each GA4 `datasource` value to its links and logo.
        // Replace these placeholders with your own properties; leave "icon" empty to show the name instead.
        style_master_lookup = {
            "Corporate Site - English": {
                "report_link": "https://lookerstudio.google.com/reporting/your-report-id",
                "website": "https://www.example.com/",
                "icon": "",
                "icon_height": 24,
                "icon_style": "",
                "analytics_link": "https://analytics.google.com/analytics/web/#/p000000001/reports/intelligenthome"
            },
            "Corporate Site - Portuguese": {
                "report_link": "https://lookerstudio.google.com/reporting/your-report-id",
                "website": "https://www.example.com/pt-br/",
                "icon": "",
                "icon_height": 24,
                "icon_style": "",
                "analytics_link": "https://analytics.google.com/analytics/web/#/p000000001/reports/intelligenthome"
            },
            "Product Web + App": {
                "report_link": "https://lookerstudio.google.com/reporting/your-report-id",
                "website": "https://app.example.com/",
                "icon": "",
                "icon_height": 24,
                "icon_style": "",
                "analytics_link": "https://analytics.google.com/analytics/web/#/p000000002/reports/intelligenthome"
            },
            "E-commerce Site": {
                "report_link": "https://lookerstudio.google.com/reporting/your-report-id",
                "website": "https://shop.example.com/",
                "icon": "",
                "icon_height": 24,
                "icon_style": "",
                "analytics_link": "https://analytics.google.com/analytics/web/#/p000000003/reports/intelligenthome"
            },
            "Partner Site": {
                "report_link": "https://lookerstudio.google.com/reporting/your-report-id",
                "website": "https://partner.example.com/",
                "icon": "",
                "icon_height": 24,
                "icon_style": "",
                "analytics_link": "https://analytics.google.com/analytics/web/#/p000000004/reports/intelligenthome"
            }
        };

        function renderValues(allRowData) {

            // Clear the Tables before Rendering again
            $('#ga4_table').empty();

            // Loop Through Each Report
            allRowData.forEach(function (reportRow) {

                // Create a new row
                var row$ = $('<tr/>');

                // Create the Logo Column
                styleRow = style_master_lookup[reportRow.datasource]
                logo = styleRow.icon ? `<img ${styleRow.icon_style} src="${styleRow.icon}" height="${styleRow.icon_height}" />` : `<b>${reportRow.datasource}</b>`;
                row$.append($('<td/>').html(`<a href="${styleRow.website}" target="_blank">${logo}</a>`));

                // Create the Analytics Column
                row$.append($('<td/>').html(`<b class="substyle"><a href="${styleRow.analytics_link}" target="_blank">${reportRow.property_id}</a></b><br><b class="metricstyle"><a href="${styleRow.report_link}" target="_blank">${reportRow.datasource}</a></b>`));

                // Loop through Metrics and Add Columns
                reportRow.metrics.forEach(function (metricColumn) {

                    // Format the Datatype to be displayed
                    if (metricColumn.format == 'float') {
                        last_0_30_days = metricColumn.last_0_30_days.toFixed(1).toString();;
                    }
                    else if (metricColumn.format == 'percent') {
                        last_0_30_days = (metricColumn.last_0_30_days * 100).toFixed(1).toString() + ' %';
                    }
                    else {
                        last_0_30_days = metricColumn.last_0_30_days.toString();
                    }

                    // Format the Previous Period Change %
                    prev_period_chng = ((metricColumn.last_0_30_days - metricColumn.last_31_60_days) / metricColumn.last_31_60_days * 100).toFixed(1).toString();
                    if (prev_period_chng >= 1) { prev_color = "Green"; prev_symbol = "▲"; } else { prev_color = "Red"; prev_symbol = "▼"; };

                    // Append the Column to the Row
                    row$.append($('<td/>').html(`<span class="metricstyle">${metricColumn.name}</span><br><b class="topstyle">${last_0_30_days}</b><br><b class="substyle" style="color:${prev_color}">${prev_symbol} ${prev_period_chng} %</b>`));

                });

                // Append the row to the table
                $('#ga4_table').append(row$);

            });
        };

        // Check if there is data available
        if (queryResponse.data) {

            try {

                allRowData = [];

                // Clean the Data to remove ga4_summary_report.
                queryResponse.data.forEach(function (queryRow) {

                    var rowData = {};

                    for (const [field_key, result] of Object.entries(queryRow)) {

                        var field = field_key.replace('ga4_summary_report.', '');

                        if (field == 'metrics') {
                            rowData[field] = JSON.parse(result['value']);
                        }
                        else {
                            rowData[field] = result['value'];
                        }
                    };

                    allRowData.push(rowData);

                });

                // For Debugging the HTML Code
                //element.innerHTML = JSON.stringify(allRowData, null, 2);
                renderValues(allRowData);

            }
            catch (err) {
                element.innerHTML = err.message;
            }

        } else {

            // Handle the case where there is no data
            this.addError({ title: "Google Analytics Metrics - Data Error", message: "Data Error from BigQuery Database. Check  `select * from looker_apis.ga4_summary_report" });
        }
        // We are done rendering! Let Looker know.
        doneRendering();
    }

};

looker.plugins.visualizations.add(visObject);
