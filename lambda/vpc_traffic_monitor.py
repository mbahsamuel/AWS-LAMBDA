import json
import gzip
import base64
import os
import urllib.request
import boto3
from datetime import datetime

# Initialize AWS clients
ssm = boto3.client('ssm')
s3 = boto3.client('s3')
dynamodb = boto3.resource('dynamodb')

# Fetch secrets from SSM Parameter Store
ABUSEIPDB_API_KEY = ssm.get_parameter(
    Name=os.environ['ABUSEIPDB_API_KEY_PARAM'],
    WithDecryption=True
)['Parameter']['Value']

# Static ENV values
THRESHOLD_SCORE = int(os.environ.get('ABUSE_SCORE_THRESHOLD', 50))
LOG_TO_S3 = os.environ.get('LOG_TO_S3', 'false').lower() == 'true'
LOG_BUCKET_NAME = os.environ.get('LOG_BUCKET_NAME')
ALLOWLIST = set(os.environ.get("IP_ALLOWLIST", "").split(","))
DENYLIST = set(os.environ.get("IP_DENYLIST", "").split(","))

# Constants
DYNAMODB_TABLE_NAME = "vpc_monitor_alerts"

def lambda_handler(event, context):
    compressed_payload = base64.b64decode(event['awslogs']['data'])
    uncompressed_payload = gzip.decompress(compressed_payload)
    payload = json.loads(uncompressed_payload)

    for log_event in payload['logEvents']:
        message = log_event['message']
        fields = message.split(' ')

        if len(fields) < 14 or fields[3] == '-' or fields[4] == '-':
            continue

        src_addr = fields[3]
        dst_port = fields[7]
        action = fields[13].upper()

        if action != 'ACCEPT':
            continue

        if src_addr in ALLOWLIST:
            print(f"Skipping allowlisted IP: {src_addr}")
            continue

        if src_addr in DENYLIST:
            print(f"Flagging denylisted IP: {src_addr}")
            abuse_score = 999
        else:
            abuse_score = check_ip_reputation(src_addr)

        if abuse_score and abuse_score >= THRESHOLD_SCORE:
            log_to_s3(src_addr, dst_port, abuse_score, message, context)
            log_to_dynamodb(src_addr, dst_port, abuse_score, message, context)

    return {'statusCode': 200, 'body': 'Processed'}

def check_ip_reputation(ip):
    url = f"https://api.abuseipdb.com/api/v2/check?ipAddress={ip}&maxAgeInDays=90"
    headers = {
        'Key': ABUSEIPDB_API_KEY,
        'Accept': 'application/json'
    }

    try:
        req = urllib.request.Request(url, headers=headers)
        with urllib.request.urlopen(req) as response:
            data = json.loads(response.read())
            return data['data']['abuseConfidenceScore']
    except Exception as e:
        print(f"Error checking IP reputation: {e}")
        return None

def log_to_s3(ip, port, score, raw_message, context):
    if not LOG_TO_S3 or not LOG_BUCKET_NAME:
        return

    timestamp = datetime.utcnow().strftime('%Y-%m-%dT%H-%M-%S')
    object_key = f"alerts/{timestamp}_{ip}_{context.aws_request_id}.json"

    log_entry = {
        "timestamp": timestamp,
        "ip": ip,
        "port": port,
        "abuse_score": score,
        "flow_log": raw_message,
        "request_id": context.aws_request_id
    }

    try:
        s3.put_object(
            Bucket=LOG_BUCKET_NAME,
            Key=object_key,
            Body=json.dumps(log_entry),
            ContentType='application/json'
        )
        print(f"Logged alert to S3: {object_key}")
    except Exception as e:
        print(f"Failed to write to S3: {e}")

def log_to_dynamodb(ip, port, score, raw_message, context):
    table = dynamodb.Table(DYNAMODB_TABLE_NAME)
    try:
        table.put_item(
            Item={
                "ip": ip,
                "timestamp": datetime.utcnow().strftime('%Y-%m-%dT%H:%M:%S.%fZ'),
                "port": port,
                "abuse_score": score,
                "flow_log": raw_message,
                "request_id": context.aws_request_id
            }
        )
        print(f"Logged alert to DynamoDB: {ip}")
    except Exception as e:
        print(f"Failed to log to DynamoDB: {e}")
