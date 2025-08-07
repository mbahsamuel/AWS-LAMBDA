output "lambda_function_name" {
  value = aws_lambda_function.vpc_monitor.function_name
}
output "log_group_name" {
  value = aws_cloudwatch_log_group.vpc_logs.name
}

output "dynamodb_table" {
  value = aws_dynamodb_table.alert_log.name
}


