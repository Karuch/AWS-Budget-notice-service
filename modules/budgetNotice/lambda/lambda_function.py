import boto3
import os
from datetime import date, timedelta

SNS_TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]
THRESHOLD_USD = float(os.environ["THRESHOLD_USD"])

def lambda_handler(event, context):
    ce = boto3.client("ce")
    sns = boto3.client("sns")

    today = date.today()
    yesterday = today - timedelta(days=1)

    # 1️⃣ Yesterday's cost
    daily_cost = ce.get_cost_and_usage(
        TimePeriod={
            "Start": yesterday.isoformat(),
            "End": today.isoformat()
        },
        Granularity="DAILY",
        Metrics=["UnblendedCost"]
    )

    yesterday_amount = float(
        daily_cost["ResultsByTime"][0]["Total"]["UnblendedCost"]["Amount"]
    )

    # 2️⃣ Month-to-date cost
    month_start = today.replace(day=1)

    mtd_cost = ce.get_cost_and_usage(
        TimePeriod={
            "Start": month_start.isoformat(),
            "End": today.isoformat()
        },
        Granularity="MONTHLY",
        Metrics=["UnblendedCost"]
    )

    total_amount = float(
        mtd_cost["ResultsByTime"][0]["Total"]["UnblendedCost"]["Amount"]
    )

    # 3️⃣ Estimated month total
    next_month_start = (month_start.replace(day=28) + timedelta(days=4)).replace(day=1)

    forecast = ce.get_cost_forecast(
        TimePeriod={
            "Start": today.isoformat(),
            "End": next_month_start.isoformat()
        },
        Metric="UNBLENDED_COST",
        Granularity="MONTHLY"
    )

    estimated_amount = float(forecast["Total"]["Amount"])

    message = (
        f"Current: ${total_amount:.2f}\n"
        f"Estimated end of month: ${estimated_amount:.2f}\n"
    )

    if yesterday_amount > THRESHOLD_USD:
        sns.publish(
            TopicArn=SNS_TOPIC_ARN,
            Subject=f"Yesterday: ${yesterday_amount:.2f}",
            Message=message
        )

    return {
        "statusCode": 200,
        "body": {
            "yesterday_cost_usd": round(yesterday_amount, 2),
            "month_to_date_cost_usd": round(total_amount, 2),
            "estimated_month_cost_usd": round(estimated_amount, 2)
        }
    }
