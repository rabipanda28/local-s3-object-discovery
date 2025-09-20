#!/bin/bash
# restart_airflow.sh
# Usage: ./restart_airflow.sh
# Make executable: chmod +x restart_airflow.sh

set -e

# 1️⃣ Set AIRFLOW_HOME (update if different)
export AIRFLOW_HOME="$HOME/data-pipeline-local/airflow"

echo "Stopping any running Airflow processes..."
pkill -f "airflow scheduler" || true
pkill -f "airflow webserver" || true

echo "Removing stale PID and lock files..."
rm -f "$AIRFLOW_HOME/airflow-webserver.pid" "$AIRFLOW_HOME/airflow-scheduler.pid"
rm -f "$AIRFLOW_HOME/airflow.db"*lock || true

echo "Starting Airflow scheduler in background..."
nohup airflow scheduler > "$AIRFLOW_HOME/scheduler.log" 2>&1 &

echo "Starting Airflow webserver on port 8080 in background..."
nohup airflow webserver --port 8080 > "$AIRFLOW_HOME/webserver.log" 2>&1 &

echo "✅ Airflow restarted successfully!"
echo "Web UI: http://localhost:8080"
echo "Logs:"
echo "  Scheduler -> $AIRFLOW_HOME/scheduler.log"
echo "  Webserver -> $AIRFLOW_HOME/webserver.log"

