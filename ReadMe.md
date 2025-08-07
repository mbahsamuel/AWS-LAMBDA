
# AWS VPC Traffic Monitoring with AbuseIPDB Integration

## 📌 Project Overview

This project is a production-ready AWS Lambda-based system that monitors VPC traffic logs in real-time, detects potentially malicious IP traffic using AbuseIPDB, and logs alerts to S3 and DynamoDB. It uses Terraform for Infrastructure as Code.

---

## 🚀 Features

- **Real-Time VPC Flow Monitoring** via CloudWatch Logs
- **IP Reputation Check** using AbuseIPDB API
- **Environment Variable Secrets** via AWS SSM Parameter Store
- **Logging and Alerting**:
  - Alert data to **S3** (JSON)
  - Structured logs to **DynamoDB**
- **Security Enhancements**:
  - IP **Allowlist/Denylist**
  - Least-privilege **IAM roles**
  - **DLQ** integration with **SQS**
- **Fully Automated** using Terraform

---

## 🔧 Setup Steps

### 1. Enable VPC Flow Logs

Ensure your VPC has flow logs enabled and sends logs to a CloudWatch Log Group: `/aws/vpc/flowlogs`.

### 2. Deploy Terraform Modules

- `main.tf`: Log group, subscription filter, DynamoDB table
- `aws_lambda_function.tf`: Lambda deployment with DLQ and SSM integration
- `dlq.tf`: SQS DLQ setup
- `ssm.tf`: SSM parameter creation and encryption
- `policy.tf`: IAM policies with least-privilege access

### 3. Lambda Configuration

- Python-based Lambda reads from CloudWatch logs, parses traffic, and uses `urllib` to query AbuseIPDB.
- Sends alert if abuse score exceeds `ABUSE_SCORE_THRESHOLD`.
- Writes alerts to:
  - **S3 bucket** (`LOG_BUCKET_NAME`)
  - **DynamoDB table** (`vpc_monitor_alerts`)

### 4. Environment Variables (via Terraform)

```hcl
environment {
  variables = {
    ABUSEIPDB_API_KEY_PARAM = var.abuseipdb_api_key_param
    ABUSE_SCORE_THRESHOLD   = var.abuse_score_threshold
    LOG_TO_S3               = "true"
    LOG_BUCKET_NAME         = var.log_bucket_name
    IP_ALLOWLIST            = join(",", var.ip_allowlist)
    IP_DENYLIST             = join(",", var.ip_denylist)
  }
}
```

### 5. SSM Parameter Store

Store API key securely as:

```bash
aws ssm put-parameter   --name "abuseipdb_api_key"   --value "<your-key>"   --type "SecureString"
```

Lambda fetches it via `boto3.client('ssm').get_parameter(...)`.

---

## ✅ Testing

Use the included `generate_test_payload.py` to simulate a flow log event:

```bash
python generate_test_payload.py > test_event.json
```

Then test via the Lambda console or CLI:

```bash
aws lambda invoke --function-name vpc-traffic-monitor   --payload file://test_event.json response.json
```

---

## 🛡 IAM Policies

Lambda role includes scoped access to:

- CloudWatch Logs (`logs:*`)
- S3 (write to one bucket path)
- DynamoDB (PutItem)
- SSM Parameter Store (`GetParameter`)
- KMS Decrypt (optional condition)

---

## 📂 DLQ

A Dead Letter Queue (SQS) is configured to catch failed Lambda executions.

---

## 📈 Optional Next Steps

- Add CloudWatch Dashboards
- Trigger SNS or PagerDuty on alerts
- Integrate with Security Hub or GuardDuty

---

## 🧠 Benefits

- Detects inbound threats using real IP abuse intel
- Prevents unauthorized access attempts
- Auditable logs across S3 and DynamoDB
- FedRAMP-aligned IAM, logging, and secrets management

---

## Maintainers

Developed and maintained by the Cloud Security & DevOps Team.
