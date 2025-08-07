###########################
# SSM Parameter Store    #
###########################

resource "aws_ssm_parameter" "abuseipdb_api_key" {
  name        = "/vpc-monitor/abuseipdb_api_key"
  description = "AbuseIPDB API Key for Lambda"
  type        = "SecureString"
  value       = var.abuseipdb_api_key
  overwrite   = true
}

resource "aws_ssm_parameter" "log_bucket_name" {
  name        = "/vpc-monitor/log_bucket_name"
  description = "S3 bucket for VPC monitor logs"
  type        = "String"
  value       = var.log_bucket_name
  overwrite   = true
}

resource "aws_ssm_parameter" "abuse_score_threshold" {
  name        = "/vpc-monitor/abuse_score_threshold"
  description = "Abuse Score Threshold for alerting"
  type        = "String"
  value       = tostring(var.abuse_score_threshold)
  overwrite   = true
}

resource "aws_ssm_parameter" "ip_allowlist" {
  name        = "/vpc-monitor/ip_allowlist"
  description = "Comma-separated list of allowed IPs"
  type        = "String"
  value       = join(",", var.ip_allowlist)
  overwrite   = true
}

resource "aws_ssm_parameter" "ip_denylist" {
  name        = "/vpc-monitor/ip_denylist"
  description = "Comma-separated list of denylisted IPs"
  type        = "String"
  value       = join(",", var.ip_denylist)
  overwrite   = true
}
