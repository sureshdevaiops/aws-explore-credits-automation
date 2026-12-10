"""TTL safety net: deletes the billable resources if you forget to clean up."""
import os, boto3
from botocore.exceptions import ClientError

def _try(label, fn):
    try:
        fn(); print(f"deleted {label}")
    except ClientError as e:
        print(f"skip {label}: {e.response['Error']['Code']}")

def handler(event, context):
    if os.environ.get("RDS_ID"):
        _try("rds", lambda: boto3.client("rds").delete_db_instance(
            DBInstanceIdentifier=os.environ["RDS_ID"],
            SkipFinalSnapshot=True, DeleteAutomatedBackups=True))
    if os.environ.get("TABLE_NAME"):
        _try("dynamodb", lambda: boto3.client("dynamodb").delete_table(TableName=os.environ["TABLE_NAME"]))
    if os.environ.get("AMPLIFY_APP_ID"):
        _try("amplify", lambda: boto3.client("amplify").delete_app(appId=os.environ["AMPLIFY_APP_ID"]))
    return {"done": True}
