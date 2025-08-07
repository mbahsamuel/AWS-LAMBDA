# =============================
# Phase 2: CloudWatch Alarms 
# =============================

resource "aws_cloudwatch_metric_alarm" "lambda_error_alarm" {
  alarm_name          = "LambdaVpcMonitorErrors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Alarm when Lambda reports any error"
  dimensions = {
    FunctionName = aws_lambda_function.vpc_monitor.function_name
  }
  treat_missing_data = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "lambda_throttle_alarm" {
  alarm_name          = "LambdaVpcMonitorThrottles"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Throttles"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Alarm when Lambda is throttled"
  dimensions = {
    FunctionName = aws_lambda_function.vpc_monitor.function_name
  }
  treat_missing_data = "notBreaching"
}

resource "aws_cloudwatch_metric_alarm" "cloudwatch_logs_delivery_alarm" {
  alarm_name          = "VpcFlowLogsDeliveryErrors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "DeliveryErrors"
  namespace           = "AWS/Logs"
  period              = 300
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Alarm when CloudWatch Logs delivery fails (e.g., to Lambda)"
  dimensions = {
    LogGroupName = aws_cloudwatch_log_group.vpc_logs.name
  }
  treat_missing_data = "notBreaching"
}
