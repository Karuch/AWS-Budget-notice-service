# AWS-Budget-notice-service

## Intro

**AWS-budget-notice** is a small service module to notify you using **eventbridge** which triggers **lambda** which publish **sns** notification to subscribers only if you reached `threshold_usd` yesterday.  

the data including the current costs, estimated monthly cost, and the additional cost from yesterday.

## Usage

the module expect these variables:

```
  project                      = string
  environment                  = string
  component                    = string
  lambda_timeout               = int
  concurrency_limit            = int
  threshold_usd                = int
  schedule_expression          = string
  schedule_expression_timezone = string
  ```
**you've got a solid example in `examples/basic`.**

```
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
```