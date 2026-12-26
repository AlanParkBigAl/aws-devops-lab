# 1. Where the application writes its logs.
resource "aws_cloudwatch_log_group" "app" {
  name              = "/${var.project}/app"
  retention_in_days = 1 # short retention keeps lab cost near zero
}

# 2. Turns every log line containing ERROR into a metric data point.
resource "aws_cloudwatch_log_metric_filter" "errors" {
  name           = "${var.project}-error-lines"
  log_group_name = aws_cloudwatch_log_group.app.name
  pattern        = "ERROR"

  metric_transformation {
    name      = "ErrorCount"
    namespace = "AwsDevopsLab"
    value     = "1"
  }
}

# 3. The notification channel.
resource "aws_sns_topic" "alerts" {
  name = "${var.project}-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# 4. The alarm: one or more ERROR lines in a minute raises it.
resource "aws_cloudwatch_metric_alarm" "errors" {
  alarm_name          = "${var.project}-app-errors"
  alarm_description   = "Application logged one or more ERROR lines."
  namespace           = "AwsDevopsLab"
  metric_name         = "ErrorCount"
  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]
}
