import os, time, boto3

_table = None
def _t():
    global _table
    if _table is None and os.environ.get("TABLE_NAME"):
        _table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])
    return _table

def handler(event, context):
    now = int(time.time())
    t = _t()
    if t:
        t.put_item(Item={"pk": f"visit#{now}", "ts": now})
    return {
        "statusCode": 200,
        "headers": {"content-type": "text/html"},
        "body": "<h1>Hello from AWS Lambda</h1><p>Visit recorded in DynamoDB.</p>",
    }
