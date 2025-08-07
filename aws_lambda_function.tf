resource "aws_lambda_function" "vpc_monitor" {
  function_name    = "vpc-traffic-monitor"
  role             = aws_iam_role.lambda_exec.arn
  handler          = "vpc_traffic_monitor.lambda_handler"
  runtime          = "python3.11"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = filebase64sha256(data.archive_file.lambda_zip.output_path)
  timeout          = 10
  memory_size      = 128

  environment {
    variables = {
      ABUSEIPDB_API_KEY_PARAM = var.abuseipdb_api_key_param  # SSM parameter name
      ABUSE_SCORE_THRESHOLD   = var.abuse_score_threshold
      LOG_TO_S3               = "true"
      LOG_BUCKET_NAME         = var.log_bucket_name
      IP_ALLOWLIST            = join(",", var.ip_allowlist)
      IP_DENYLIST             = join(",", var.ip_denylist)
    }
  }

  dead_letter_config {
    target_arn = aws_sqs_queue.lambda_dlq.arn
  }

  depends_on = [
    aws_iam_role.lambda_exec,
    aws_sqs_queue.lambda_dlq
  ]
}
