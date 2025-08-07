resource "aws_cloudwatch_dashboard" "vpc_monitor" {
  dashboard_name = "VPC-Monitor-Dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        "type": "metric",
        "x": 0,
        "y": 0,
        "width": 12,
        "height": 6,
        "properties": {
          "metrics": [
            [ "AWS/Lambda", "Invocations", "FunctionName", aws_lambda_function.vpc_monitor.function_name ],
            [ ".", "Errors", ".", "." ]
          ],
          "view": "timeSeries",
          "stacked": false,
          "region": var.aws_region,
          "title": "Lambda Invocations and Errors"
        }
      },
      {
        "type": "log",
        "x": 12,
        "y": 0,
        "width": 12,
        "height": 6,
        "properties": {
          "query": "SOURCE '/aws/lambda/${aws_lambda_function.vpc_monitor.function_name}' | fields @timestamp, @message | filter @message like /Suspicious IP Detected/",
          "region": var.aws_region,
          "title": "Suspicious IP Alerts"
        }
      }
    ]
  })
}
