#!/bin/bash

DAG_ID="minio_test_dag"
TASK_ID="list_minio_buckets"

echo "Triggering DAG: $DAG_ID ..."
airflow dags trigger "$DAG_ID" --conf '{}'

# Wait a couple of seconds for the DAG run to be created
sleep 3

# Get the latest run_id from the DB
RUN_ID=$(airflow dags list-runs -d "$DAG_ID" | awk '/manual__/ {print $2; exit}')

if [ -z "$RUN_ID" ]; then
  echo "❌ Could not find a DAG run."
  exit 1
fi

echo "✅ DAG triggered. Run ID: $RUN_ID"

# Run the task locally
echo "Running task: $TASK_ID locally ..."
airflow tasks run "$DAG_ID" "$TASK_ID" "$RUN_ID" --local

