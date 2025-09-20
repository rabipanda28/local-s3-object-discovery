from prefect import flow, task
from minio import Minio
import os

# --------------------------
# Config
# --------------------------
MINIO_ENDPOINT = "localhost:9000"  # adjust if needed
MINIO_ACCESS_KEY = "minioadmin"
MINIO_SECRET_KEY = "minioadmin"
BUCKET_NAME = "test-helloworld"  # change to your bucket

# --------------------------
# Tasks
# --------------------------
@task
def list_bucket_objects():
    client = Minio(
        MINIO_ENDPOINT,
        access_key=MINIO_ACCESS_KEY,
        secret_key=MINIO_SECRET_KEY,
        secure=False
    )
    
    if not client.bucket_exists(BUCKET_NAME):
        print(f"Bucket '{BUCKET_NAME}' does not exist!")
        return []

    objects = client.list_objects(BUCKET_NAME)
    object_list = [obj.object_name for obj in objects]
    
    print(f"Found {len(object_list)} objects in bucket '{BUCKET_NAME}':")
    for obj_name in object_list:
        print(" -", obj_name)
    
    return object_list

# --------------------------
# Flow
# --------------------------
@flow(name="poll-buckets-flow")
def poll_buckets_flow():
    object_list = list_bucket_objects()
    return object_list

# --------------------------
# Run locally
# --------------------------
if __name__ == "__main__":
    poll_buckets_flow()
