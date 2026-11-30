import os
import functions_framework
import requests
from flask import jsonify
from google.cloud import secretmanager
import json

project_id = os.environ['PROJECT_ID']
secret_id = os.environ['SECRET_ID']
client = secretmanager.SecretManagerServiceClient()
secret_name = f"projects/{project_id}/secrets/{secret_id}/versions/latest"
response = client.access_secret_version(request={"name": secret_name})
payload = response.payload.data.decode("UTF-8")
secrets = json.loads(payload)['Grafana']

# Global Variables
grafana_url = secrets['url'] + "api/ds/query"
grafana_token = { "Authorization": f"Bearer {secrets['access_token']}" }
report_filter = {
    "Front-Line": "www.example.com|app.example.com|api.example.com|auth.example.com",
    "Major-Supporting": "service-a.internal.example.com/api/health/|service-b.internal.example.com/api/health/"
  }
datasource = { "type": secrets['datasource_type'],
               "uid": secrets['datasource_uid']
    }
req_body = {
        "queries": [],
        "from": "now-1d",
        "to": "now"
    }

def invoke_grafana_api(reports, periods):
    # Build the Report Needed
    if reports:
        reports = reports.split(',')
    else:
        reports = report_filter.keys()
    # Build the Periods Needed
    if periods:
       periods = periods.split(',')
    else:
        periods = ['1d','7d','30d']

    # Combine the 6 Queries into 1
    req_body['queries'] = []
    for report in reports:
        for period in periods:
            req_expr = 'min(avg_over_time(probe_success{domain=~\"' + report_filter[report] + '\"}[' + period + ']))'
            req_body['queries'].append({
              "datasource": datasource,
              "expr": req_expr,
              "intervalMs": 900000,
              "maxDataPoints" : 1,
              "refId": report + ':' + period
              })
    #print(req_body)
    response = requests.post(url=grafana_url, headers=grafana_token, json=req_body)
    #Parse the Result from Response
    uptime_metrics = []
    if response.status_code == 200:
        parsed_data = response.json()
        for report, data in parsed_data.get("results", {}).items():
            data_set = data.get("frames", [])[0].get("data", {}).get("values", [])
            uptime_metrics.append( { "report": report.split(":")[0], "period": report.split(":")[1],  "uptime": min([record for record in data_set[1]]) } )
    else:
        print(f"Request failed : {response.status_code}-{response.reason}")
        uptime_metrics = []
    #print(uptime_metrics)
    return uptime_metrics

@functions_framework.http
def grafana_uptime_data(request):
    try:
        replies = []
        request_json = request.get_json()
        calls = request_json['calls']
        for call in calls:
          # For each call append to replies
          replies.append(invoke_grafana_api(call[0], call[1]))
        # Build the combined result & return
        return_json = jsonify( { "replies":  replies } )
        return return_json
    except Exception as e:
        return jsonify( { "errorMessage": str(e) } ), 400