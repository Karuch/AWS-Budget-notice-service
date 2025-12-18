resource "aws_scheduler_schedule" "query_cost_daily" {

  # checkov:skip=CKV_AWS_297: Using AWS-managed key is acceptable for this non-sensitive scheduler input

  name = local.base_name

  schedule_expression          = var.schedule_expression
  schedule_expression_timezone = var.schedule_expression_timezone

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = aws_lambda_function.query_cost.arn
    role_arn = aws_iam_role.eventbridge_trigger_lambda.arn

    input = jsonencode({
      source = "eventbridge"
      job    = "daily_cost_query"
    })
  }
}
