# IAM policy for Lambda (query cost logic)

resource "aws_iam_policy" "lambda_exec_role" {

  # checkov:skip=CKV_AWS_355: resource-explorer-2 APIs do not support resource-level permissions

  name        = "${local.base_name}-lambda-exec"
  description = "Lambda execution policy for Resource Explorer, Cost Explorer, and SNS publishing"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [

      # Resource Explorer (read-only)
      {
        Sid    = "ResourceExplorerReadOnly"
        Effect = "Allow"
        Action = [
          "resource-explorer-2:Get*",
          "resource-explorer-2:List*",
          "resource-explorer-2:Search"
        ]
        Resource = "*"
      },

      # Cost Explorer (read-only)
      {
        Sid    = "CostExplorerReadOnly"
        Effect = "Allow"
        Action = [
          "ce:GetCostAndUsage",
          "ce:GetCostForecast",
          "ce:GetDimensionValues",
          "ce:GetCostCategories"
        ]
        Resource = "*"
      },

      # SNS publish (budget notifications)
      {
        Sid    = "AllowPublishBudgetNotifications"
        Effect = "Allow"
        Action = "sns:Publish"
        Resource = aws_sns_topic.costs.arn
      }
    ]
  })
}

# Attach the policy to the Lambda execution rolee
resource "aws_iam_role_policy_attachment" "lambda_exec_role" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = aws_iam_policy.lambda_exec_role.arn
}

# IAM role assumed by Lambda (scoped to a single Lambda function)
resource "aws_iam_role" "lambda_exec_role" {
  name = "${local.base_name}-lambda-exec"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role" "eventbridge_trigger_lambda" {
  name = "${local.base_name}-eventbridge"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "scheduler.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "eventbridge_trigger_lambda" {
  role = aws_iam_role.eventbridge_trigger_lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "lambda:InvokeFunction"
      Resource = aws_lambda_function.query_cost.arn
    }]
  })
}
