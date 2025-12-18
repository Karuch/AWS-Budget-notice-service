resource "aws_sns_topic" "costs" {

  # checkov:skip=CKV_AWS_26: SNS topic contains no sensitive data

  name = local.base_name
}