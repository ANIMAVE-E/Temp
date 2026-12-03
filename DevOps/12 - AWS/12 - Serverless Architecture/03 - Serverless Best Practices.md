# Serverless Best Practices

*AWS › Serverless Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-serverless-best-practices

Rohan was the only SRE at an edtech company in Hyderabad that ran a results portal for coaching institutes. Everything was serverless: API Gateway in front, Lambda behind, DynamoDB for data. It cost about ₹9,000 a month and nobody thought about it much. Then came results day for a big entrance test series, with 3 lakh students refreshing the portal at 10 AM.

The `get-result` Lambda called a `build-report-pdf` Lambda and waited for it. That one called `send-sms` and waited again, and `send-sms` talked to an SMS vendor that slowed to 20 seconds per call under load. Every student request now held three Lambda executions at once. In four minutes the account hit its limit of 1,000 concurrent executions, and for 42 minutes most students saw errors. The SMS function had a 15 minute timeout, so stuck calls kept running and billing. That single day cost ₹1.8 lakh.

Nothing in the code was technically wrong. The design was. This lesson is the list of habits Rohan put in place afterwards, and what happened on the next results day.

![Map of this topic. A black header node, Serverless Best Practices, points to six parts. Design for events, with small functions and no chains. Size it right, with timeout, memory and arm64. Concurrency, the limit nobody watches. Failures and retries, with idempotency and destinations. See and ship safely, with JSON logs and canaries. And interview questions, what they really ask.](../images/aws-serverless-best-practices/1796023803626-288347820.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Best Practice Means in Serverless

> 💡 **In one line**
> 
> Serverless best practices are the design, sizing, failure handling, security and observability habits that keep Lambda based systems fast, cheap and reliable when real traffic arrives, because AWS manages the servers but not your architecture.

Serverless removes patching, capacity planning and idle servers. It does not remove limits, failures or bills. Most serverless incidents come from the same few causes: functions waiting on each other, timeouts that are too long, concurrency nobody planned for, retries that do the same work twice, and logs nobody can search. Each section below fixes one of them.

---

## 2. Design: Small Functions, Events Between Them

The first rule is simple: **a Lambda should not synchronously call another Lambda and wait**. While it waits, you pay for both, and both use concurrency. Rohan's chain multiplied every request by three.

![Redesigned results flow in two rows. First row: the student app checks the result through API Gateway, which has a 29 second limit, and the get-result Lambda does a DynamoDB read in about 200 ms, highlighted in yellow. Second row: get-result drops a message on the SQS queue sms-requests, highlighted in yellow, the send-result-sms Lambda reads from it and is capped at 50 concurrent executions, and the SMS vendor is shown in black, where slowness now stays.](../images/aws-serverless-best-practices/1796023810080-569642660.png)

*The user request returns in milliseconds. Slow work moves behind a queue where it cannot block anyone.*

- **One job per function:** `get-result` reads and returns. Sending SMS is someone else's job.
- **Queues between steps:** SQS, SNS or EventBridge decouple the fast path from the slow path.
- **Step Functions for workflows:** when steps must run in order with retries and branches, let a state machine do the waiting instead of a Lambda.
- **Clients outside the handler:** create SDK clients and database connections at module level so warm invocations reuse them.

---

## 3. Timeouts, Memory and Architecture

The default Lambda timeout is 3 seconds and the maximum is 15 minutes. Set it just above what the function really needs. A function behind API Gateway gains nothing from a timeout above 29 seconds, because the client is already gone. For functions reading SQS, AWS recommends a queue visibility timeout of at least six times the function timeout.

Memory also sets CPU. Lambda gives CPU in proportion to memory, and at 1,769 MB a function gets the equivalent of one full vCPU. More memory often means a shorter run and the same or lower cost. Rohan measured instead of guessing, using the open source **AWS Lambda Power Tuning** tool, which runs your function at several memory sizes through a Step Functions state machine.

```json
{
  "lambdaARN": "arn:aws:lambda:ap-south-1:123456789012:function:build-report-pdf",
  "powerValues": [256, 512, 1024, 1769],
  "num": 50,
  "payload": {"rollNo": "HYD2026-04417"},
  "parallelInvocation": true,
  "strategy": "balanced"
}
```

*Input to the Power Tuning state machine: test four memory sizes, 50 runs each.*

| Memory | Average duration | Compute cost per million runs (arm64, us-east-1) |
|---|---|---|
| 256 MB | 5,100 ms | about 17.0 dollars |
| 512 MB | 2,400 ms | about 16.0 dollars |
| 1,024 MB | 1,150 ms | about 15.3 dollars |
| 1,769 MB | 720 ms | about 16.6 dollars |

At 1,024 MB the PDF function was four times faster than at 256 MB and slightly cheaper. Rohan also moved every function to `arm64` (Graviton), which costs about 20% less per GB second than x86. Pure Python and Node.js code usually moves without changes; check native dependencies first.

---

## 4. Concurrency: The Limit Nobody Watches

Every function in an account and Region shares one concurrency pool. Check it before a big day.

```bash
aws lambda get-account-settings --query 'AccountLimit'
```

On an established account in ap-south-1 with some reserved concurrency already set, the output looks like this. New accounts can start lower.

```plaintext
{
    "TotalCodeSize": 80530636800,
    "CodeSizeUnzipped": 262144000,
    "CodeSizeZipped": 52428800,
    "ConcurrentExecutions": 1000,
    "UnreservedConcurrentExecutions": 900
}
```

- **Reserved concurrency:** both a guarantee and a cap for one function. Capping `send-result-sms` at 50 means a slow vendor can never eat the whole pool.
- **Provisioned concurrency:** keeps a number of execution environments warm for low latency. It costs money even when idle, and the next topic covers when it is worth it.
- **Quota increase:** request a higher account limit through Service Quotas well before a known peak, not on the morning of it.

```bash
aws lambda put-function-concurrency \
  --function-name build-report-pdf \
  --reserved-concurrent-executions 100
```

*Prints {"ReservedConcurrentExecutions": 100} on success.*

---

## 5. Failures, Retries and Idempotency

Retries are good until they repeat work. When S3, SNS or EventBridge invoke Lambda asynchronously, Lambda keeps the event in its own queue and retries a failed run up to two more times. Without a plan, a failure that happens after the SMS was sent means the student gets the same SMS three times.

![Asynchronous failure path in two rows. First row: an async event from S3 or EventBridge goes into the Lambda event queue held by the service, and the function runs with an idempotent handler, highlighted in yellow. Second row: an error, an exception or a timeout, leads to a retry up to 2 more times, highlighted in yellow, and if it still fails the event lands in an SQS queue as the on failure destination, shown in black.](../images/aws-serverless-best-practices/1796023811673-791443356.png)

*Retries plus idempotency give you at least once processing without doing the work twice.*

Rohan used **Powertools for AWS Lambda**, an open source library from AWS, for structured logs, metrics, tracing and idempotency in a few lines.

```python
import os

import boto3
from aws_lambda_powertools import Logger, Metrics, Tracer
from aws_lambda_powertools.metrics import MetricUnit
from aws_lambda_powertools.utilities.idempotency import (
    DynamoDBPersistenceLayer,
    idempotent,
)

logger = Logger()
tracer = Tracer()
metrics = Metrics(namespace="ResultsPortal")
persistence = DynamoDBPersistenceLayer(table_name=os.environ["IDEMPOTENCY_TABLE"])
sns = boto3.client("sns")


@logger.inject_lambda_context
@tracer.capture_lambda_handler
@metrics.log_metrics
@idempotent(persistence_store=persistence)
def handler(event, context):
    roll_no = event["rollNo"]
    sns.publish(PhoneNumber=event["phone"], Message=f"Your result for {roll_no} is ready")
    metrics.add_metric(name="ResultSmsSent", unit=MetricUnit.Count, value=1)
    logger.info("sms sent", extra={"roll_no": roll_no})
    return {"rollNo": roll_no, "sent": True}
```

*app.py: the idempotent decorator stores a hash of the event in DynamoDB, so a repeated event returns the saved result instead of sending again.*

A log line from this function in CloudWatch Logs looks like this, shortened; your IDs will differ.

```plaintext
{"level":"INFO","location":"handler:27","message":"sms sent","timestamp":"2026-11-30 04:31:22,481+0000",
"service":"results-notifier","cold_start":false,"function_name":"send-result-sms",
"function_memory_size":512,"roll_no":"HYD2026-04417","xray_trace_id":"1-6ae6a360-4f1c2b9d8e7a6b5c4d3e2f10"}
```

---

## 6. Observability and Security Habits

| Habit | Why | How |
|---|---|---|
| Structured JSON logs | Search by roll number or request ID in seconds | Powertools Logger or LoggingConfig LogFormat JSON |
| Log retention | Lambda log groups never expire by default and the bill grows | RetentionInDays such as 30 on every log group |
| Alarms on Errors, Throttles, Duration | Know before students tell you | CloudWatch alarms per function |
| Tracing | See which call in a request was slow | Tracing: Active for X-Ray |
| One IAM role per function | A bug in one function cannot touch other data | SAM policy templates such as DynamoDBCrudPolicy |
| Secrets outside code | Keys in plain environment variables leak in screenshots | Secrets Manager or Parameter Store, fetched and cached |

---

## 7. One Template With the Habits Built In

Habits stick when they live in the template, not in a wiki page. This AWS SAM template sets them once.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31
Description: Results portal notifier with the habits built in

Globals:
  Function:
    Runtime: python3.13
    Architectures:
      - arm64
    MemorySize: 512
    Timeout: 10
    Tracing: Active
    Environment:
      Variables:
        POWERTOOLS_SERVICE_NAME: results-notifier

Resources:
  SendResultSms:
    Type: AWS::Serverless::Function
    Properties:
      FunctionName: send-result-sms
      Handler: app.handler
      CodeUri: src/
      ReservedConcurrentExecutions: 50
      LoggingConfig:
        LogFormat: JSON
      AutoPublishAlias: live
      DeploymentPreference:
        Type: Canary10Percent5Minutes
        Alarms:
          - !Ref SendResultSmsErrors
      Environment:
        Variables:
          IDEMPOTENCY_TABLE: !Ref IdempotencyTable
      Policies:
        - DynamoDBCrudPolicy:
            TableName: !Ref IdempotencyTable
        - Statement:
            - Effect: Allow
              Action: sns:Publish
              Resource: "*"
      EventInvokeConfig:
        MaximumRetryAttempts: 1
        MaximumEventAgeInSeconds: 3600
        DestinationConfig:
          OnFailure:
            Type: SQS
            Destination: !GetAtt FailedSmsQueue.Arn

  SendResultSmsLogs:
    Type: AWS::Logs::LogGroup
    Properties:
      LogGroupName: /aws/lambda/send-result-sms
      RetentionInDays: 30

  SendResultSmsErrors:
    Type: AWS::CloudWatch::Alarm
    Properties:
      Namespace: AWS/Lambda
      MetricName: Errors
      Dimensions:
        - Name: FunctionName
          Value: send-result-sms
      Statistic: Sum
      Period: 60
      EvaluationPeriods: 1
      Threshold: 5
      ComparisonOperator: GreaterThanOrEqualToThreshold
      TreatMissingData: notBreaching

  FailedSmsQueue:
    Type: AWS::SQS::Queue
    Properties:
      MessageRetentionPeriod: 1209600

  IdempotencyTable:
    Type: AWS::DynamoDB::Table
    Properties:
      BillingMode: PAY_PER_REQUEST
      AttributeDefinitions:
        - AttributeName: id
          AttributeType: S
      KeySchema:
        - AttributeName: id
          KeyType: HASH
      TimeToLiveSpecification:
        AttributeName: expiration
        Enabled: true
```

*template.yaml*

- **Globals:** arm64, a 10 second timeout and active tracing for every function.
- **ReservedConcurrentExecutions:** caps the SMS function at 50 so it cannot starve the rest.
- **AutoPublishAlias and DeploymentPreference:** send 10% of traffic to a new version for 5 minutes and roll back automatically if the Errors alarm fires.
- **EventInvokeConfig:** one retry, events older than an hour are dropped, and failures land in an SQS queue kept for 14 days.

---

## 8. Rohan's Results Day, Replayed

1. **Break the chain:** `get-result` returns the result and drops an SMS request on SQS.
2. **Right size:** Power Tuning picked 1,024 MB for the PDF function; everything moved to arm64.
3. **Cap the slow part:** reserved concurrency of 50 on the SMS function and 100 on the PDF function.
4. **Make retries safe:** Powertools idempotency on every function that sends something.
5. **Load test:** two weeks before the date, a k6 test at 1.5 times the last peak, watching the ConcurrentExecutions and Throttles metrics.

The next results day had 3.4 lakh students. Peak concurrency was about 610, there were zero throttles, and the result page answered in under 300 ms. The SMS vendor slowed down again, exactly like last time, but only the SMS queue grew; it drained in 25 minutes and nobody received a duplicate. The bill for the day was about ₹14,000.

> 💡 **What changed**
> 
> Rohan did not buy more capacity. Rohan stopped functions from waiting on each other, put a ceiling on the part that could be slow, and made retries harmless. Serverless scales well only when the design lets each part fail on its own.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: serverless still has limits, such as account concurrency and integration timeouts, that you must plan for.
- Reality: more memory often lowers cost because the function finishes faster.
- Reality: retries are built in, so duplicate work is normal unless handlers are idempotent.
- Reality: a synchronous Lambda to Lambda call bills you twice for the same wait.

**❌ Cons**

- Myth: serverless means infinite scale with nothing to configure.
- Myth: the smallest memory setting is always the cheapest.
- Myth: each event runs a function exactly once.
- Myth: calling one Lambda from another is a clean way to split code.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| 15 minute timeout everywhere | Stuck calls run and bill for minutes | Set the timeout just above real need |
| No reserved concurrency on slow functions | One function takes the whole account pool | Cap slow or bursty functions |
| Default log retention | Log storage grows forever | Set RetentionInDays on every group |
| One shared admin IAM role | Any bug can touch any data | One least privilege role per function |
| Deploying straight to 100% | A bad version hits every user | Aliases with canary deployments and alarms |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you choose Lambda memory? | CPU scales with memory, measure with Power Tuning, cost vs duration |
| Reserved vs provisioned concurrency? | Reserved caps and guarantees; provisioned keeps environments warm and costs when idle |
| Why avoid Lambda calling Lambda? | Double billing while waiting, concurrency use, use queues or Step Functions |
| How do you handle async failures? | Retry settings, on failure destinations or DLQ, idempotent handlers |
| How do you deploy safely? | Versions and aliases, canary or linear with CodeDeploy, alarm based rollback |

#### A weak answer and a strong one

> Best practices are to keep functions small, use environment variables and monitor with CloudWatch.

> I design around events, so a request path never waits on slow work; that goes behind SQS. I size memory with Power Tuning, cap slow functions with reserved concurrency and make every side effect idempotent because retries are built in. On a results day with 3.4 lakh users that design held peak concurrency near 610 with zero throttles.

---

## 11. Try This Today

See a concurrency cap in action in about 15 minutes, inside the free tier.

- **Create a function:** a Python Lambda named `bp-lab` that sleeps for 10 seconds and returns. Set its timeout to 15 seconds.
- **Cap it:** set reserved concurrency to 1 and invoke it twice at the same time with the script below.
- **Watch:** one call returns status 200 and the other fails with a TooManyRequestsException. Check the Throttles metric in CloudWatch.
- **Clean up:** set a 7 day retention on its log group, then delete the function.

```bash
aws lambda put-function-concurrency \
  --function-name bp-lab \
  --reserved-concurrent-executions 1

for n in 1 2; do
  aws lambda invoke --function-name bp-lab "out-$n.json" &
done
wait
```

With AWS CLI v2 the output looks something like this; the order and retry count may differ.

```plaintext
{
    "ReservedConcurrentExecutions": 1
}

An error occurred (TooManyRequestsException) when calling the Invoke operation (reached max retries: 2): Rate Exceeded.
{
    "StatusCode": 200,
    "ExecutedVersion": "$LATEST"
}
```

---

## 12. Key Takeaways

- Keep request paths short and put slow work behind SQS, SNS, EventBridge or Step Functions, never a waiting Lambda.
- Set tight timeouts, measure memory with Power Tuning and prefer arm64.
- Concurrency is shared per account and Region, so cap slow functions and raise quotas before known peaks.
- Retries are built in, so make side effects idempotent and send final failures to a destination or DLQ.
- JSON logs with retention, alarms, tracing, one role per function and canary deployments belong in the template.
- Next up is **Cold Starts**, which explains why the first request to a new execution environment is slower and how to measure and reduce it.
