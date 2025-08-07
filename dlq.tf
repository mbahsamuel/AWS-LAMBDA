resource "aws_sqs_queue" "lambda_dlq" {
  name = "vpc-monitor-dlq"

  tags = {
    Environment = var.environment
    Service     = "vpc-traffic-monitor"
  }
}