# IAM policy for Lambda (query cost logic)

resource "aws_iam_policy" "lambda_exec_role" {

  # checkov:skip=CKV_AWS_355: resource-explorer-2 APIs do not support resource-level permissions

  name        = "${local.base_name}-lambda-exec"
  description = "Read-only access to AWS Resource Explorer v2"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ResourceExplorerReadOnly"
        Effect = "Allow"
        Action = [
          "resource-explorer-2:Get*",
          "resource-explorer-2:List*",
          "resource-explorer-2:Search"
        ]
        Resource = "*"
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
