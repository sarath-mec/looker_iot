import functions_framework
from flask import jsonify
import json
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from google.analytics.data_v1beta import BetaAnalyticsDataClient
from google.analytics.data_v1beta import (
    DateRange,
    Dimension,
    Metric,
    MetricType,
    RunReportRequest,
    FilterExpression,
    FilterExpressionList,
    Filter,
)
#==============================================================================================================================
# Reference: https://developers.google.com/analytics/devguides/reporting/data/v1/basics
#==============================================================================================================================
# Get Google GA4 Analytics Client
ga4_client = BetaAnalyticsDataClient()
#==============================================================================================================================
# GA4 Ordered Possible API Metric - Column Names, Dataype Function and whether common across all reports
metric_columns =  {
    "totalUsers": {
            "name": "Total users",
            "datatype": int,
            "common": True
        },
    "sessions": {
            "name": "Sessions",
            "datatype": int,
            "common": True
        },
    "sessionsPerUser": {
            "name": "Sessions per user",
            "datatype": float,
            "common": True
        },
    "engagementRate": {
            "name": "Engagement rate",
            "datatype": float,
            "format": "percent",
            "common": True
        },
    "activeUsers": {
            "name": "Active Users",
            "datatype": int
        },
    "newUsers": {
           "name": "New users",
            "datatype": int
        },
    "conversions": {
            "name": "Conversions",
            "datatype": float,
        },
    "screenPageViews": {
            "name": "Views",
            "datatype": int
        },
    "engagedSessions": {
            "name": "Engaged sessions",
            "datatype": int,
        }
    }
#==============================================================================================================================
# Report Date Ranges for Reports
report_dateRanges = [
    DateRange(name = "last_0_30_days", start_date="30daysAgo", end_date="today"),
    DateRange(name = "last_31_60_days", start_date="60daysAgo", end_date="31daysAgo")
]
#==============================================================================================================================
# GA4 Ordered Possible API Metric - Column Names, Dataype Function and whether common across all reports
metric_columns =  {
    "totalUsers": {
            "name": "Total users",
            "datatype": int,
            "common": True
        },
    "sessions": {
            "name": "Sessions",
            "datatype": int,
            "common": True
        },
    "sessionsPerUser": {
            "name": "Sessions per user",
            "datatype": float,
            "common": True
        },
    "engagementRate": {
            "name": "Engagement rate",
            "datatype": float,
            "format": "percent",
            "common": True
        },
    "activeUsers": {
            "name": "Active Users",
            "datatype": int
        },
    "newUsers": {
           "name": "New users",
            "datatype": int
        },
    "conversions": {
            "name": "Conversions",
            "datatype": float,
        },
    "screenPageViews": {
            "name": "Views",
            "datatype": int
        },
    "engagedSessions": {
            "name": "Engaged sessions",
            "datatype": int,
        }
    }
#==============================================================================================================================
# Report Date Ranges for Reports
report_dateRanges = [
    DateRange(name = "last_0_30_days", start_date="30daysAgo", end_date="today"),
    DateRange(name = "last_31_60_days", start_date="60daysAgo", end_date="31daysAgo")
]
#==============================================================================================================================
# API Configuration Dictionary
report_config = [
    {
        "datasource": "Product Web + App",
        "property_id": '000000002',
        "extra_metrics" : [
                        "newUsers",
                        "engagedSessions",
                        "screenPageViews",
                    ],
        "report_and_filter":  [
                       {
                           "type": "Include",
                           "field_name": "hostname",
                           "match_type": "EXACT",
                           "value": "app.example.com"
                       }
                    ],
        "metric_and_filters":  {
                       "sessions" : {
                           "type": "Include",
                           "field_name": "pagePath",
                           "match_type": "EXACT",
                           "value": "/home"
                       }
                    }       
    },
   {
        "datasource": "Corporate Site - English",
        "property_id": '000000001',
        "extra_metrics" : [
                        "activeUsers",
                        "conversions",
                        "engagedSessions"
                    ],
        "report_and_filter":  [
                       {
                           "type": "Exclude",
                           "field_name": "source",
                           "match_type": "EXACT",
                           "value": "tagassistant.google.com"
                       },
                       {
                           "type": "Exclude",
                           "field_name": "source",
                           "match_type": "CONTAINS",
                           "value": "example"
                       },
                       {
                           "type": "Exclude",
                           "field_name": "pagePath",
                           "match_type": "BEGINS_WITH",
                           "value": "/pt-br"
                       }
                    ]
    },
    {
        "datasource": "E-commerce Site",
        "property_id": '000000003',
        "extra_metrics" : [
                        "newUsers",
                        "conversions",
                        "screenPageViews",
                    ]
    }
]
#------------------------------------------------------------------------------
# Commented as the following Property Reports are not required in the dashboard
#    ,{
#        "datasource": "Partner Site",
#        "property_id": '000000004',
#        "extra_metrics" : [
#                        "newUsers",
#                        "conversions",
#                        "screenPageViews",
#                    ]
#    },
#    {
#        "datasource": "Corporate Site - Portuguese",
#        "property_id": '000000001',
#        "extra_metrics" : [
#                        "activeUsers",
#                        "conversions",
#                        "engagedSessions"
#                    ],
#        "report_and_filter":  [
#                       {
#                           "type": "Exclude",
#                           "field_name": "source",
#                           "match_type": "EXACT",
#                           "value": "tagassistant.google.com"
#                       },
#                       {
#                           "type": "Include",
#                           "field_name": "pagePath",
#                           "match_type": "BEGINS_WITH",
#                           "value": "/pt-br"
#                       }
#                    ]
#    }
#------------------------------------------------------------------------------
#==============================================================================================================================
# Debug Function used in https://developers.google.com/analytics/devguides/reporting/data/v1/basics 
def print_run_report_response(response):
    """Prints results of a runReport call."""
    print(f"{response.row_count} rows received")
    for dimensionHeader in response.dimension_headers:
        print(f"Dimension header name: {dimensionHeader.name}")
    for metricHeader in response.metric_headers:
        metric_type = MetricType(metricHeader.type_).name
        print(f"Metric header name: {metricHeader.name} ({metric_type})")

    print("Report result:")
    for rowIdx, row in enumerate(response.rows):
        print(f"\nRow {rowIdx}")
        for i, dimension_value in enumerate(row.dimension_values):
            dimension_name = response.dimension_headers[i].name
            print(f"Dim+ {dimension_name}: {dimension_value.value}")

        for i, metric_value in enumerate(row.metric_values):
            metric_name = response.metric_headers[i].name
            print(f"Metric+ {metric_name}: {metric_value.value}")
#==============================================================================================================================
# Sub Function to Build the Filter Expression
def build_report_and_filter(report_filters):
    report_filter = None
    filter_expression_list = []
    if report_filters:
        for filter in report_filters:
            # Find the Filter Condition
            if filter['match_type'] == 'EXACT':
                filter_condition = Filter.StringFilter.MatchType.EXACT
            elif filter['match_type'] == 'CONTAINS':
                filter_condition = Filter.StringFilter.MatchType.CONTAINS
            elif filter['match_type'] == 'BEGINS_WITH':
                filter_condition = Filter.StringFilter.MatchType.BEGINS_WITH

            # Build the Filter Expression
            filter_expression = FilterExpression(
                                    filter = Filter(
                                                field_name = filter['field_name'],
                                                string_filter = Filter.StringFilter(
                                                                    match_type = filter_condition,
                                                                    value = filter['value']
                                                                    )))
            # Build the Filter Expression
            if filter['type'] == 'Exclude':
                filter_expression = FilterExpression( not_expression = filter_expression )

            #Append thew Filter Expression
            filter_expression_list.append(filter_expression)

        #Build the Final Filter
        report_filter = FilterExpression(
                            and_group = FilterExpressionList(expressions = filter_expression_list))

    # Debug Lines
    #print(f'{report_filter}\n{"*"*50}')

    return report_filter
#==============================================================================================================================
# Sub Function to Run the Individual Report Request & Parse the metric_dict
def get_report_metrics(property_id, report_metrics, report_filters, metric_dict):
    # Debug Lines
    #print(f'{report_metrics}\n{report_filters}\n{"="*50}')

    # Build the Filter Expression
    dimension_filter = build_report_and_filter(report_filters)

    # Run the Request for the Report
    request = RunReportRequest(
            property = "properties/" + property_id,
            metrics = report_metrics,
            date_ranges = report_dateRanges,
            dimension_filter = dimension_filter )

    # Get the Reponse
    response = ga4_client.run_report(request)

    # Uncomment to see how the data looks like
    #print_run_report_response(response)
    
    # There will be 2 Rows 1 - last_0_30_days and 2 - last_31_60_days
    # Loop Through the Results and add to metric_dict    
    for rowIdx, row in enumerate(response.rows):
        # Get the Current Row Date Range Dimension - last_0_30_days or last_31_60_days
        for i, dimension_value in enumerate(row.dimension_values):
            dimension_name = dimension_value.value
        # Loop through Metrics and Assign corresponding value to second level date Range dimension key
        for i, metric_value in enumerate(row.metric_values):
            metric_name = response.metric_headers[i].name
            metric_dict[metric_name][dimension_name] = metric_value.value
#==============================================================================================================================
# Sub Function to Run the Report Request & Parse the Result
def combine_report_metrics(order, report):

    # Build the Metric Columns as Report Level or Metric Level Filtered
    # Get the Original Column Order as per metric_columns for used in HTML Dashboard
    report_metrics = { "report_level": [], "metric_level": [] }
    metric_order = []
    for column, definition in metric_columns.items():
        if definition.get('common') or column in report['extra_metrics']:
            # Append the Metric Column Order
            metric_order.append(column)
            # Split out Metrics which has extra filters
            if column in report.get('metric_and_filters', {}):
                report_metrics['metric_level'].append( Metric(name = column) )
            else:
                report_metrics['report_level'].append( Metric(name = column) )

    # Declare the Combined Metric Nested Dictionary : { "metric_name": { "last_0_30_days": "value", "last_31_60_days": "value" } }
    metric_dict = defaultdict(lambda: defaultdict(int))

    # Get Metric Data for Report Level Filtered Metrics
    get_report_metrics( report['property_id'],
                        report_metrics['report_level'],
                        report.get('report_and_filter'),
                        metric_dict )
    
    # Get Metric Level Filtered Data One at a Time by Adding the Specific And Filter
    for column in report_metrics['metric_level']:
        metric_and_filter = [ report['metric_and_filters'][column.name] ]
        get_report_metrics( report['property_id'],
                            [ column ],
                            report.get('report_and_filter') + metric_and_filter,
                            metric_dict )

    # Order the Metrics Dict by the Order Defined in metric_columns
    # Format by Data Type & Get Data Format
    report_metrics = []
    for metric in metric_order:
        # Leverage the Datatype Function in metric_columns
        datatype_func = metric_columns[metric]['datatype']
        # Get the Last 0-30 days and 31-60 Days
        last_0_30_days = datatype_func(metric_dict[metric]['last_0_30_days'])
        last_31_60_days = datatype_func(metric_dict[metric]['last_31_60_days'])
        # Metric Column name Lookup from metric_columns
        metric_ordered = { 
            "name": metric_columns[metric]['name'],
            "format": metric_columns[metric].get('format', datatype_func.__name__),
            "last_0_30_days": last_0_30_days,
            "last_31_60_days": last_31_60_days
        }
        report_metrics.append( metric_ordered )

    # Build the Report Output
    report_output = { k:v for k,v in report.items() if k in ('datasource', 'property_id') }
    report_output['metrics'] = report_metrics

    # Return the Report Ouput with Order
    return order, report_output
#==============================================================================================================================
def invoke_ga4_api():
    all_reports = []

    # Executing in parallel threads
    with ThreadPoolExecutor(max_workers=5) as executor:
        threads = [ executor.submit(combine_report_metrics, i, k) for i, k in enumerate(report_config) ]

    # Append Result to All Reports
    for thread_log in threads:
        if thread_log.result():
            all_reports.append(thread_log.result())

    # Sort by the Report Order
    all_reports.sort()

    # Return the Ordered List of Reports
    return [report[1] for report in all_reports]
#==============================================================================================================================
@functions_framework.http
def ga4_summary_data(request):
    try:
        replies = []
        request_json = request.get_json()
        calls = request_json['calls']
        for call in calls:
          # For each call append to replies
          replies.append(invoke_ga4_api())
        # Build the combined result & return
        return_json = jsonify( { "replies":  replies } )
        return return_json
    except Exception as e:
        return jsonify( { "errorMessage": str(e) } ), 400
#==============================================================================================================================
