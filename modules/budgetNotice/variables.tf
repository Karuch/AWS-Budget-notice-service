variable "project" {
  type        = string
  description = "the name of the project (e.g companyname)"
}

variable "environment" {
  type        = string
  description = "the name of the environmenet (e.g dev)"
}

variable "component" {
  type        = string
  description = "the name of the project component (e.g userfactory)"
}

variable "lambda_timeout" {
  type        = number
  description = "timeout of the lambda that create users"
}

variable "concurrency_limit" {
  type        = number
  description = "prevent lambda spamming by putting limit"
}

variable "threshold_usd" {
  type        = number
  description = "the minimum charge from yesterday to send notification"
}

variable "schedule_expression" {
  type        = string
  description = "eventbridge intervals to send notifications in cron format"
}

variable "schedule_expression_timezone" {
  type        = string
  description = "eventbridge timezone to send notifications"
}