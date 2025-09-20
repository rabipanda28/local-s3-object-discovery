from prefect import flow, task

@task
def list_minio_buckets():
    print("Listing MinIO buckets")

@flow(name="minio_flow")
def my_flow():
    list_minio_buckets()

if __name__ == "__main__":
    my_flow()

