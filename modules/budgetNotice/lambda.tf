data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/lambda_function.py"
  output_path = "${path.module}/lambda/lambda_function.zip"
}

resource "aws_lambda_function" "query_cost" {

  # checkov:skip=CKV_AWS_173: Env vars contain no secrets; AWS-managed encryption is sufficient
  # checkov:skip=CKV_AWS_272 "Code signing not required for this Lambda"
  # checkov:skip=CKV_AWS_116 "DLQ not required"
  # checkov:skip=CKV_AWS_117 "Lambda does not need VPC"
  # checkov:skip=CKV_AWS_50  "X-Ray not required"

  function_name = local.base_name
  role          = aws_iam_role.lambda_exec_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.12"

  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  reserved_concurrent_executions = var.concurrency_limit
  timeout                        = var.lambda_timeout

  environment {
    variables = {
      SNS_TOPIC_ARN = aws_sns_topic.costs.arn
      THRESHOLD_USD = tostring(var.threshold_usd)
    }
  }
}

resource "aws_lambda_permission" "allow_eventbridge_scheduler" {
  statement_id  = "AllowEventBridgeSchedulerInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.query_cost.function_name
  principal     = "scheduler.amazonaws.com"
  source_arn    = aws_scheduler_schedule.query_cost_daily.arn
}

