resource "aws_sns_topic" "alerts" {
  name = "${var.project_prefix}-alerts"

  tags = {
    Component = "Monitoring-SNS"
  }
}

resource "aws_sns_topic_subscription" "email" {
  count = var.alert_email != "" ? 1 : 0

  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_log_group" "cicd" {
  name              = "/${var.project_prefix}/cicd"
  retention_in_days = 14

  tags = {
    Component = "Monitoring-Logs"
  }
}

resource "aws_cloudwatch_metric_alarm" "deploy_failures" {
  alarm_name          = "${var.project_prefix}-deploy-failure-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "DeploymentFailures"
  namespace           = "CloudForgeNext/CICD"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  alarm_description   = "Triggers when a CloudForge Next CI/CD deployment or verification fails."
  treat_missing_data  = "notBreaching"

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]

  tags = {
    Component = "Monitoring-Alarm"
  }
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project_prefix}-observability"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "CI/CD Deployment Outcomes (Custom Metrics)"
          region = var.aws_region
          stat   = "Sum"
          period = 300
          metrics = [
            ["CloudForgeNext/CICD", "DeploymentSuccesses", "Environment", "staging"],
            ["CloudForgeNext/CICD", "DeploymentSuccesses", "Environment", "production"],
            ["CloudForgeNext/CICD", "DeploymentFailures", "Environment", "staging"],
            ["CloudForgeNext/CICD", "DeploymentFailures", "Environment", "production"]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "S3 Bucket Object Count (Daily Storage Metrics)"
          region = var.aws_region
          stat   = "Average"
          period = 86400
          metrics = [
            ["AWS/S3", "NumberOfObjects", "BucketName", var.staging_bucket_name, "StorageType", "AllStorageTypes"],
            ["AWS/S3", "NumberOfObjects", "BucketName", var.production_bucket_name, "StorageType", "AllStorageTypes"]
          ]
        }
      }
    ]
  })
}
