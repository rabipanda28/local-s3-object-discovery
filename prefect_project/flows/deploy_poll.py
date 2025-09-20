from prefect_project.flows.poll_buckets_flow import poll_buckets_flow
from prefect.schedules import CronSchedule  # <- correct import

if __name__ == "__main__":
    # Create a proper schedule object
    schedule = CronSchedule(cron="0 * * * *", timezone="UTC")  # every hour

    # Deploy the flow
    poll_buckets_flow.deploy(
        name="poll-buckets-flow-deployment",
        work_pool_name="default-agent-pool",
        schedule=schedule
    )

    print("✅ Flow deployed with schedule")
