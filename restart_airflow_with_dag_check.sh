#!/bin/bash

# restart_airflow_with_dag_check.sh
# Stops any running Airflow processes, removes stale files,
# starts scheduler and webserver, then polls for DAG status.

DAG_NAME="minio_test_dag"
MAX_CHECKS=12
CHECK_INTERVAL=5  # seconds
AIRFLOW_HOME="${AIRFLOW_HOME:-$HOME/data-pipeline-local/airflow}"

echo "Stopping any running Airflow processes..."
pkill -f "airflow webserver" 2>/dev/null
pkill -f "airflow scheduler" 2>/dev/null

echo "Removing stale PID and lock files..."
rm -f "$AIRFLOW_HOME/airflow-webserver.pid" "$AIRFLOW_HOME/airflow-scheduler.pid" "$AIRFLOW_HOME/airflow-scheduler.lock"

echo "Starting Airflow scheduler in background..."
nohup airflow scheduler > "$AIRFLOW_HOME/scheduler.log" 2>&1 &

echo "Starting Airflow webserver on port 8080 in background..."
nohup airflow webserver --port 8080 > "$AIRFLOW_HOME/webserver.log" 2>&1 &

echo "Waiting a few seconds for Airflow to initialize..."
sleep 10

echo "Checking status of DAG '$DAG_NAME'..."
success=false
for ((i=1;i<=MAX_CHECKS;i++)); do
    STATUS=$(airflow dags list-runs -d $DAG_NAME 2>/dev/null | tail -n +2 | awk '{print $6}' | head -n 1)
    if [[ "$STATUS" == "success" || "$STATUS" == "running" ]]; then
        success=true
        echo "✅ DAG '$DAG_NAME' is $STATUS!"
        break
    else
        echo "Attempt $i/$MAX_CHECKS: DAG not running yet. Status: $STATUS"
        sleep $CHECK_INTERVAL
    fi
done

if [ "$success" = false ]; then
    echo "⚠️ DAG '$DAG_NAME' did not start successfully. Check logs:"
    echo "  Scheduler -> $AIRFLOW_HOME/scheduler.log"
    echo "  Webserver -> $AIRFLOW_HOME/webserver.log"
fi

echo "Web UI: http://localhost:8080"

