import time
import schedule
from prefect_project.flows.poll_buckets_flow import poll_buckets_flow

def job():
    poll_buckets_flow()

# Run every 5 minutes
schedule.every(5).seconds.do(job)

print("Scheduler started. Polling MinIO every 5 minutes...")
while True:
    schedule.run_pending()
    time.sleep(1)

