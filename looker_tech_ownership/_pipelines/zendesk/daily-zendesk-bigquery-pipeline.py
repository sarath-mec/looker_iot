from airflow import DAG
from airflow.operators.python_operator import PythonOperator
from airflow.utils.log.logging_mixin import LoggingMixin
from airflow.providers.google.cloud.operators.bigquery import BigQueryInsertJobOperator
from airflow.models import Variable
from datetime import datetime, timedelta, timezone
import pytz
from google.cloud import bigquery
from google.cloud import secretmanager
import time
import simplejson as json
import requests
#=================================================================================
# Reading & Setting Global Variables
#---------------------------------------------------------------------------------
settings_dict = Variable.get(key="zendesk_pipeline_settings", deserialize_json=True)
serialized_start_date = settings_dict["pipeline_start_date"]
start_date = datetime.strptime( '%s' % serialized_start_date, '%Y-%m-%dT%H:%M:%S')
schedule_interval=timedelta(days=int(settings_dict["schedule_interval_days"]))
# Define default arguments for the DAG
default_args = {
    'depends_on_past': False,
    'owner': 'airflow',
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}
#=================================================================================
# Task to Truncate existing dump table
#---------------------------------------------------------------------------------
def truncate_dumptable():
    try:
        query = f"TRUNCATE TABLE `{table_ref}`"
        job_config = bigquery.QueryJobConfig()
        query_job = client.query(query, location=location, job_config=job_config)
        query_job.result()
        LoggingMixin().log.info(f"BQ Table truncated successfully | {query}")
    except Exception as e:
        LoggingMixin().log.error(f"BQ Table Exception :: {e}")
        # Schema definition of a table
        schema = [ bigquery.SchemaField("insert_time", "TIMESTAMP"),
                   bigquery.SchemaField("data", "JSON") ]
        table = bigquery.Table(table_ref, schema=schema)
        table = client.create_table(table)
        LoggingMixin().log.info(f"BigQuery table '{table_ref}' created successfully.")
    # Sleep after Truncate for Bigquery to Settle
    time.sleep(bq_sleep_seconds)
    #=================================================================================
# Task to fetch data from API and load it to BQ (load only incremental data)
#---------------------------------------------------------------------------------
def run_data_pipeline():
    #-----------------------------------------------------------------------------
    # Sub Function to fetch Data from API URL
    #-----------------------------------------------------------------------------
    def fetch_data_from_api():
        try:
            credentials = api_user, api_pass
            session = requests.Session()
            session.auth = credentials

            date_filter = fetch_date.strftime('%Y-%m-%d')
            LoggingMixin().log.info(f'Zendek URL : "{api_url}" | User : {api_user} | Date Filter : {date_filter}')

            # Fetch all the Custom Field Ids
            LoggingMixin().log.info(f"Fetching Custom Fields used for Zendesk Tickets")
            url = f'{api_url}/api/v2/ticket_fields/'
            custom_fields = {}
            while url:
                response = session.get(url)
                if response.status_code != 200:
                    LoggingMixin().log.error(f'Error from URL:"{url}" | {response.status_code}')
                    exit()
                data = response.json()
                for field in data['ticket_fields']:
                    custom_fields[field["id"]] = { "type": field["type"],
                                                   "title": field["title"],
                                                   "description" : field.get("agent_description") or field.get("title_in_portal") or field.get("raw_title_in_portal"),
                                                   "active": field.get("active"),
                                                   "required": field.get("required"),
                                                   "visible_in_portal": field.get("visible_in_portal"),
                                                   "editable_in_portal": field.get("editable_in_portal"),
                                                   "required_in_portal": field.get("required_in_portal"),
                                                   "removable": field.get("removable"),
                                                   "options_count" : len(field.get("custom_field_options", [])),
                                                   "options": { option['value'] : option['name'] for option in field.get("custom_field_options", []) } }
                if data.get('next_page'):
                    url = data['next_page']
                else:
                    url = None

            if last_run_time is None:
                LoggingMixin().log.info(f'Zendesk URL : "{api_url}" | User : {api_user} | Full-Load')
                # Make the initial request to get the initial JSON response
                url = f'{api_url}/api/v2/tickets.json'
                full_load_tickets = []
                while url:
                    response = session.get(url)
                    if response.status_code != 200:
                        LoggingMixin().log.error(f'Error from URL:"{url}" | {response.status_code}')
                        exit()
                    data = response.json()
                    full_load_tickets.extend(data['tickets'])
                    if data.get('next_page'):
                        url = data['next_page']
                    else:
                        url = None
                # Extract IDs from the initial response
                ticket_ids = [ticket['id'] for ticket in full_load_tickets]

            else:
                # Make the incremental request to get the new created tickets JSON response
                LoggingMixin().log.info(f'Zendesk URL : "{api_url}" | User : {api_user} | Date Filter : {date_filter}')
                url = f"{api_url}/api/v2/search.json?query=updated_at>{date_filter}"
                incremental_tickets = []
                while url:
                    response = session.get(url)
                    if response.status_code != 200:
                        LoggingMixin().log.info(f'Error from URL:"{url}" | {response.status_code}')
                        exit()
                    data = response.json()
                    for result in data['results']:
                        if result['result_type'] == 'ticket':
                            incremental_tickets.append(result)
                    if data.get('next_page'):
                        url = data['next_page']
                    else:
                        url = None
                if not incremental_tickets:
                    LoggingMixin().log.error("No New Tickets Created")
                # Extract IDs from the initial response
                ticket_ids = [ticket['id'] for ticket in incremental_tickets]

            # Create an empty list to store JSON data
            ticket_data_list = []
            LoggingMixin().log.info(f"Fetching Data for {len(ticket_ids)} Zendesk Tickets")
            for ticket_id in ticket_ids:
                LoggingMixin().log.info(f"Ticket: {ticket_id}")
                url = f"{api_url}/api/v2/tickets/{ticket_id}?&include=brands,custom_statuses,users,groups,organizations,dates"
                single_ticket_response = session.get(url)
                single_ticket_data = single_ticket_response.json()
                # Lookup the Custom Field Title, Options Count and Selected Option
                for field in single_ticket_data['ticket'].get('custom_fields', []):
                    lookup_field = custom_fields.get(field['id'])
                    if lookup_field:
                        field['title'] = lookup_field['title']
                        field['active'] = lookup_field['active']
                        field['required'] = lookup_field['required']
                        field['options_count'] = lookup_field['options_count']
                        if field['value'] and field['options_count'] > 0:
                            field['option'] = lookup_field['options'].get(field['value'])
                # Append the JSON data to the list
                ticket_data_list.append(single_ticket_data)

            # Convert the Master Fields Lookup Dict to List for BigQuery
            custom_fields_list = []
            for id, data in custom_fields.items():
                copy_data = dict(data)
                copy_data.update({"id": id})
                copy_data['options'] = [ {"key": k, "value":v} for k,v in data['options'].items() ]
                custom_fields_list.append(copy_data)

            return ticket_data_list, custom_fields_list
        except response as e:
            LoggingMixin().log.error(f'Error from URL:"{url}" | {e.status_code} : {e.text}')
            return None, None
    #-----------------------------------------------------------------------------
    # Sub Function to Load results to BigQuery
    #-----------------------------------------------------------------------------
    def load_data_to_bq(result_type, result_data):
        # Get the Biguery Table Client
        table = client.get_table(table_ref)
        # Get the Total Number of Records
        array_size = len(result_data)
        #-----------------------------------------
        # Sub Function to Split into batches
        def batch_sets():
            for idx in range(0, array_size, bq_batch_size):
                yield [
                        {
                            "insert_time": insert_time.isoformat(),
                            "result_type": result_type,
                            "data": json.dumps(record)
                        }
                        for record in result_data[idx:min(idx + bq_batch_size, array_size)]
                    ]
        #-----------------------------------------
        # Build the Batched Rows Array for BQ Insertion
        for batch_rows in batch_sets():
            try:
                errors = client.insert_rows_json(table, batch_rows)
                if errors == []:
                    LoggingMixin().log.info(f"Inserted {len(batch_rows)} BQ rows")
                else:
                    LoggingMixin().log.error(f"Inserting {len(batch_rows)} BQ rows: {errors}")
            except Exception as e:
                LoggingMixin().log.error(f"[EXCEPTION] Inserting {len(batch_rows)} BQ rows:: {e}")
        # Log Message
        if array_size == 0:
            LoggingMixin().log.info("No BQ rows to insert.")
    #-----------------------------------------------------------------------------
    # Start Point of the Fetch and Load into BQ Task
    #-----------------------------------------------------------------------------
    # Current Run Time in UTC
    curr_run_time = datetime.now(pytz.utc)
    # Parse Last Run Time from Airflow Variables & Calculate Fetch Time
    last_run_time_str = Variable.get("zendesk_pipeline_last_runtime")
    if last_run_time_str and not full_refresh:
        last_run_time = datetime.fromisoformat(last_run_time_str).replace(tzinfo=timezone.utc)
        fetch_date = last_run_time - timedelta(days=1)
    else:
        last_run_time = None
        fetch_date = datetime(2000, 1, 1, 00, 00)
    # Fetch Data from API
    zendesk_tickets, custom_fields = fetch_data_from_api()
    # Load Data into BQ
    if zendesk_tickets:
        load_data_to_bq('ticket', zendesk_tickets)
    if custom_fields:
        load_data_to_bq('field', custom_fields)
    # Set the Last Run Time if Succesful
    Variable.set("zendesk_pipeline_last_runtime", curr_run_time.isoformat())

#=================================================================================
# Task defintion within the pipeline
#---------------------------------------------------------------------------------
with DAG(
    "daily-zendesk-bigquery-pipeline",
    default_args=default_args,
    description="Daily zendesk data pipeline to fetch data from API, Stage into BigQuery and Merge into Final Tables",
    schedule_interval=schedule_interval,
    start_date = start_date,
    template_searchpath='/home/airflow/gcs/data',
    catchup=False,
) as dag:
    #=================================================================================
    # Get API base URL from the Secret Manager
    #-----------------------------------------------------------------------------
    sm_client = secretmanager.SecretManagerServiceClient()
    secret_name = settings_dict["secret_access_key"]
    response = sm_client.access_secret_version(request={"name": secret_name})
    payload = response.payload.data.decode("UTF-8")
    secrets = json.loads(payload)
    api_url = secrets['Zendesk']['url'].replace('/agent/dashboard','')
    api_user = secrets['Zendesk']['user']
    api_pass = secrets['Zendesk']['pass']
    #-----------------------------------------------------------------------------
    # Get BigQuery Variables from Airflow Settings Dict
    #-----------------------------------------------------------------------------
    client = bigquery.Client()
    dataset_id = settings_dict["dataset_id"]
    project_id = settings_dict["project_id"]
    table_id = settings_dict["table_id"]
    location = settings_dict["location"]
    # Get the Fully Qualified Table Name
    table_ref = f"{project_id}.{dataset_id}.{table_id}"
    #-----------------------------------------------------------------------------
    full_refresh = bool(settings_dict["full_refresh"])
    bq_sleep_seconds = int(settings_dict["bq_sleep_seconds"])
    bq_batch_size = int(settings_dict["bq_batch_size"])
    # Get the insert time for BQ.
    insert_time = datetime.now(pytz.utc)
    #=================================================================================
    # Define Task to Truncate Dump Table
    #-----------------------------------------------------------------------------
    t0 = PythonOperator(
        task_id='task_truncate_dumptable',
        python_callable=truncate_dumptable,
        dag=dag,
    )
    #-----------------------------------------------------------------------------
    # Define Task to Fetch Data from API and Load into BigQuery Dump Table
    #-----------------------------------------------------------------------------
    t1 = PythonOperator(
        task_id='task_run_data_pipeline',
        python_callable=run_data_pipeline,
        dag=dag,
    )
    #-----------------------------------------------------------------------------
    # Define Task to Merge into the Final BigQuery Tables
    #-----------------------------------------------------------------------------
    merge_script = settings_dict.get('merge_script')
    t2 = BigQueryInsertJobOperator(
    task_id='task_final_table_merge',
    configuration={
        'query': {
            'query': f"""{{% include '{merge_script}' %}}""",
            'useLegacySql': False,
        }
      },
    )
#=================================================================================
# DAG defintion of the pipeline
#---------------------------------------------------------------------------------
t0 >> t1 >> t2
#=================================================================================