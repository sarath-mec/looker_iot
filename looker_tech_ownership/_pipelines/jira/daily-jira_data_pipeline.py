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
from jira import JIRA, JIRAError
#=================================================================================
# Reading & Setting Global Variables
#---------------------------------------------------------------------------------
settings_dict = Variable.get(key="jira_pipeline_settings", deserialize_json=True)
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
            date_filter = fetch_date.strftime('%Y-%m-%d')
            LoggingMixin().log.info(f'JIRA URL : "{api_url}" | User : {api_user} | Date Filter : {date_filter}')
            jiraOptions = {'server': api_url}
            jira = JIRA(options=jiraOptions, basic_auth=( api_user, api_token))
            #----------------------------------------------------------------------------
            # Define your JQL query to search for issues
            jql_query = f'project not in ("Internal Project A", "Internal Project B") and labels in (ps,jira_escalated)'
            jql_query += f' and updated >= "{date_filter}"'
            #----------------------------------------------------------------------------
            # Set the maximum number of issues to retrieve in each request (e.g., 100)
            max_issues = 100
            # Use startAt to implement pagination
            start_at = 0
            # Variable to hold the data
            jira_issues = []
            # Loop Through issues, 100 at a time
            while True:
                issues = jira.search_issues(jql_str=jql_query, startAt=start_at, maxResults=max_issues)
                if not issues:
                    break  # No more issues to retrieve
                # Append records to List
                for issue in issues:
                    jira_issues.append(issue.raw)
                LoggingMixin().log.info(f'Added {start_at} upto {max_issues} : {len(issues)} Issues')
                # Increment the startAt value for the next iteration
                start_at += max_issues
            LoggingMixin().log.info(f'Total Retreived Issues : {len(jira_issues)}')
            # Get a Pandas Dataframe for issues
            return jira_issues
        except JIRAError as e:
            LoggingMixin().log.error(f'Error from API URL:"{api_url}" | {e.status_code} : {e.text}')
            return None
    #-----------------------------------------------------------------------------
    # Sub Function to Load results to BigQuery
    #-----------------------------------------------------------------------------
    def load_data_to_bq(result_data):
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
                            "data": json.dumps(record, use_decimal=True)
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
    last_run_time_str = Variable.get("jira_pipeline_last_runtime")
    if last_run_time_str and not full_refresh:
        last_run_time = datetime.fromisoformat(last_run_time_str).replace(tzinfo=timezone.utc)
        fetch_date = last_run_time - timedelta(days=1)
    else:
        last_run_time = None
        fetch_date = datetime(2000, 1, 1, 00, 00)
    # Fetch Data from API
    jira_issues = fetch_data_from_api()
    # Load Data into BQ
    if jira_issues:
        load_data_to_bq(jira_issues)
    # Set the Last Run Time if Succesful
    Variable.set("jira_pipeline_last_runtime", curr_run_time.isoformat())
#=================================================================================
# Task defintion within the pipeline
#---------------------------------------------------------------------------------
with DAG(
    "daily-jira-bigquery-pipeline",
    default_args=default_args,
    description="Daily JIRA data pipeline to fetch data from API, Stage into BigQuery and Merge into Final Tables",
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
    api_url = secrets['JIRA']['url']
    api_user = secrets['JIRA']['user']
    api_token = secrets['JIRA']['access_token']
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