module "query_cost" {
  source = "./modules/budgetNotice"

  project                      = var.project
  environment                  = var.environment
  component                    = "budget-notice"
  lambda_timeout               = 900
  concurrency_limit            = 5
  threshold_usd                = 10
  schedule_expression          = "cron(0 14 * * ? *)"
  schedule_expression_timezone = "Asia/Jerusalem"
}
