from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.python import PythonOperator
import boto3
import os
from dotenv import load_dotenv

load_dotenv()  # load MINIO_* env vars

def list_buckets():
    s3 = boto3.client(
        "s3",
        endpoint_url=f"http://{os.getenv('MINIO_ENDPOINT')}",
        aws_access_key_id=os.getenv("MINIO_ACCESS_KEY"),
        aws_secret_access_key=os.getenv("MINIO_SECRET_KEY"),
    )
    buckets = s3.list_buckets().get("Buckets", [])
    print("Buckets:")
    for b in buckets:
        print(f" - {b['Name']}")
    return [b["Name"] for b in buckets]

default_args = {
    "owner": "airflow",
    "depends_on_past": False,
    "email_on_failure": False,
    "email_on_retry": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

with DAG(
    "minio_test_dag",
    default_args=default_args,
    description="Test DAG to connect Airflow with MinIO",
    schedule="@once",
    start_date=datetime(2023, 1, 1),
    catchup=False,
) as dag:

    list_buckets_task = PythonOperator(
        task_id="list_minio_buckets",
        python_callable=list_buckets,
    )

    list_buckets_task

