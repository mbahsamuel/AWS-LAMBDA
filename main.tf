##############################
# Archive Lambda Source Code #
##############################
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/vpc_traffic_monitor.py"
  output_path = "${path.module}/lambda/vpc_traffic_monitor.zip"
}

#######################################
# CloudWatch Log Group & Subscription #
#######################################
resource "aws_cloudwatch_log_group" "vpc_logs" {
  name              = "/aws/vpc/flowlogs"
  retention_in_days = 7
}

data "aws_caller_identity" "current" {}

resource "aws_lambda_permission" "allow_logs" {
  statement_id  = "AllowExecutionFromCloudWatch"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.vpc_monitor.function_name
  principal     = "logs.amazonaws.com"
  source_arn    = "${aws_cloudwatch_log_group.vpc_logs.arn}:*"
}

resource "aws_cloudwatch_log_subscription_filter" "subscription" {
  name            = "vpc-monitor-filter"
  log_group_name  = aws_cloudwatch_log_group.vpc_logs.name
  filter_pattern  = ""
  destination_arn = aws_lambda_function.vpc_monitor.arn

  depends_on = [
    aws_lambda_permission.allow_logs
  ]
}

##############################
# DynamoDB Table for Alerts
##############################
resource "aws_dynamodb_table" "alert_log" {
  name         = "vpc_monitor_alerts"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "ip"
  range_key    = "timestamp"

  attribute {
    name = "ip"
    type = "S"
  }

  attribute {
    name = "timestamp"
    type = "S"
  }

  tags = {
    Name = "VPC Monitor Alerts"
  }
}
