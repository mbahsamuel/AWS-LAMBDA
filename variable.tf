variable "abuseipdb_api_key" {
  description = "API key for AbuseIPDB"
  type        = string
}

# variable "slack_webhook_url" {
#   description = "Slack Incoming Webhook URL"
#   type        = string
# }

variable "abuse_score_threshold" {
  description = "Score above which IPs will be alerted"
  type        = string
  default     = "50"
}

variable "log_bucket_name" {
  description = "Name of the existing S3 bucket to store Lambda alert logs"
  type        = string
}
variable "aws_region" {
  type        = string
  default     = "us-east-1"
}
variable "dynamodb_table_name" {
  type        = string
  default     = "vpc_monitor_alerts"
  description = "Name of the DynamoDB table used to store flagged alerts"
}
variable "ip_allowlist" {
  type        = list(string)
  default     = []
  description = "List of source IPs to ignore (allowlist)"
}

variable "ip_denylist" {
  type        = list(string)
  default     = []
  description = "List of IPs to always alert on (denylist)"
}
variable "vpc_id" {
  description = "The ID of the VPC to enable flow logs for"
  type        = string
  default = "vpc-070c3c4ddf310be5d"
}
variable "abuseipdb_api_key_param" {
  description = "The name of the SSM parameter that stores the AbuseIPDB API key"
  type        = string
}

variable "environment" {
  description = "Environment tag (e.g. dev, staging, prod)"
  type        = string
}



