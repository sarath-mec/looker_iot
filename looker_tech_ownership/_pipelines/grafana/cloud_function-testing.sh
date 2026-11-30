curl -m 70 -X POST https://us-central1-<project_id>.cloudfunctions.net/grafana_uptime_data \
-H "Authorization: bearer $(gcloud auth print-identity-token)" \
-H "Content-Type: application/json" \
-d '{
 "calls": [["Front-Line,Major-Supporting","1d"]]
}'