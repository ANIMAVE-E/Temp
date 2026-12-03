# Serverless Architecture

*AWS › Architecture Patterns*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-serverless-architecture

Samar was the only DevOps engineer at an edtech startup in Pune that ran online mock tests for about 4 lakh engineering aspirants. The results portal lived on two EC2 instances behind a load balancer, with a small RDS database. Those servers cost the company around ₹42,000 a month, and for 25 days of every month they sat at 3% CPU doing almost nothing.

Then came the all India mock result, announced for 3 PM on a Sunday. At 3:00 PM about 1.8 lakh students opened the portal at the same moment. CPU hit 100%, the Auto Scaling group took six minutes to add instances, and by then the database connection pool was exhausted. Students saw 502 errors for 35 minutes. The founder's phone filled with screenshots from angry parents, and the marketing team paused a ₹3 lakh ad campaign that was pointing people at the broken page.

In the review, the CTO asked Samar a fair question: why are we paying for servers all month that still fall over on the one day that matters? Samar spent the next two weeks moving the portal to a serverless architecture. This lesson follows that rebuild.

![Map of this topic. A black header node, Serverless Architecture, points to six parts. What serverless means, no servers and pay per use. AWS building blocks, Lambda, API Gateway and DynamoDB. Sync and async flows, requests and events. Building it with SAM, the template, the handler and the deploy. Limits and costs, timeouts, concurrency and bills. And interview questions, what they really ask.](../images/aws-serverless-architecture/1796033873873-705685757.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Serverless Architecture Actually Is

> 💡 **In one line**
> 
> Serverless architecture builds an application from managed services that run your code only when an event arrives, scale automatically from zero to thousands of parallel runs, and bill per request and per millisecond instead of per running server.

There are still servers, of course. The difference is that AWS owns them. You never pick an instance type, patch an operating system, or size an Auto Scaling group. You hand over a function or a configuration, and the platform decides where and how many copies run.

Four properties make something serverless in practice:

- **No server management:** no SSH, no OS patching, no capacity planning for the host.
- **Event driven:** code runs because something happened: an HTTP request, a file upload, a queue message, a schedule.
- **Automatic scaling:** from zero to many concurrent runs and back to zero, without you touching anything.
- **Pay for use:** an idle function costs nothing. You pay for requests and compute time actually used.

---

## 2. The AWS Serverless Building Blocks

A serverless app is rarely just Lambda. It is a set of managed services wired together by events.

| Need | AWS service | What it does for you |
|---|---|---|
| Run code | AWS Lambda | Runs a function per event, up to 15 minutes per run |
| HTTP front door | Amazon API Gateway (HTTP or REST API) | Routes requests, throttles, checks JWTs |
| Database | Amazon DynamoDB on demand | Key value store that scales per request, no connection pool |
| Files | Amazon S3 | Stores objects and emits events on upload |
| Buffer work | Amazon SQS | Queues jobs so slow work happens in the background |
| Fan out and routing | Amazon SNS and Amazon EventBridge | Publish events to many subscribers or rules |
| Workflows | AWS Step Functions | Chains steps with retries, waits and branches |
| Containers without servers | AWS Fargate | Runs containers when code needs longer runs or more control |

Notice the database choice. A classic RDS database has a fixed number of connections. A thousand Lambda copies each opening their own connection can exhaust it in seconds, which is exactly what hurt Samar. DynamoDB talks over HTTPS with no persistent connections, so it fits the burst pattern. If you must keep a relational database, put **RDS Proxy** in front of it to pool connections.

---

## 3. How a Request Flows

Here is the synchronous path a student takes when checking a result.

![Request flow from top to bottom. First row: a student phone sends GET /results/2311045 to the HTTP API, a black node that throttles and matches the route, which invokes the GetResult Lambda, a yellow node that runs once per request. Below it the Lambda reads from a DynamoDB table with on demand capacity, and writes to CloudWatch Logs, one REPORT line per call.](../images/aws-serverless-architecture/1796033874674-680683030.png)

*The HTTP API invokes a Lambda function, which reads one item from DynamoDB.*

1. **API Gateway** receives the HTTPS request, applies the throttle limits and matches the route `GET /results/{roll_no}`.
2. **Lambda** gets an event object with the path parameters. If no warm copy of the function is free, Lambda starts a new execution environment first. That extra delay is the cold start.
3. **The handler** reads one item from DynamoDB by its partition key and returns a status code and JSON body.
4. **CloudWatch Logs** receives the function's print output and one REPORT line with duration, billed duration and memory used.

A useful rule of thumb: **concurrency = requests per second x average duration in seconds**. At 4,000 requests per second and 90 ms per call, you need about 360 copies running at once. The default Lambda concurrency quota is 1,000 per account per Region, shared by every function, so do this sum before a big day and request an increase through Service Quotas if needed.

---

## 4. Building It with AWS SAM

Samar used the **AWS Serverless Application Model (SAM)**. A SAM template is a CloudFormation template with a transform that turns short resource types like `AWS::Serverless::Function` into the full Lambda, IAM role and event source resources.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31
Description: Mock test results API

Globals:
  Function:
    Runtime: python3.13
    Architectures:
      - arm64
    MemorySize: 512
    Timeout: 10
    Tracing: Active

Resources:
  ResultsTable:
    Type: AWS::DynamoDB::Table
    Properties:
      BillingMode: PAY_PER_REQUEST
      AttributeDefinitions:
        - AttributeName: roll_no
          AttributeType: S
      KeySchema:
        - AttributeName: roll_no
          KeyType: HASH

  ResultsApi:
    Type: AWS::Serverless::HttpApi
    Properties:
      DefaultRouteSettings:
        ThrottlingBurstLimit: 5000
        ThrottlingRateLimit: 5000

  GetResultFunction:
    Type: AWS::Serverless::Function
    Properties:
      CodeUri: src/
      Handler: get_result.handler
      Environment:
        Variables:
          TABLE_NAME: !Ref ResultsTable
      Policies:
        - DynamoDBReadPolicy:
            TableName: !Ref ResultsTable
      Events:
        GetResult:
          Type: HttpApi
          Properties:
            ApiId: !Ref ResultsApi
            Path: /results/{roll_no}
            Method: GET

  MarksheetQueue:
    Type: AWS::SQS::Queue
    Properties:
      VisibilityTimeout: 360

  MarksheetFunction:
    Type: AWS::Serverless::Function
    Properties:
      CodeUri: src/
      Handler: marksheet.handler
      Timeout: 60
      Events:
        Jobs:
          Type: SQS
          Properties:
            Queue: !GetAtt MarksheetQueue.Arn
            BatchSize: 10

Outputs:
  ApiUrl:
    Value: !Sub "https://${ResultsApi}.execute-api.${AWS::Region}.amazonaws.com"
```

*template.yaml: a DynamoDB table, an HTTP API, a read function and a queue driven marksheet function.*

- **Globals:** settings every function inherits. arm64 (Graviton) is cheaper per GB second than x86.
- **PAY_PER_REQUEST:** DynamoDB on demand mode. No capacity to plan, you pay per read and write.
- **Throttling settings:** the API rejects traffic above these rates with 429 instead of melting the backend.
- **DynamoDBReadPolicy:** a SAM policy template that grants read only access to just this table.
- **VisibilityTimeout: 360:** AWS recommends at least six times the function timeout for an SQS source, here 6 x 60 seconds.

#### The handler

```python
import json
import os

import boto3

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    roll_no = event["pathParameters"]["roll_no"]
    item = table.get_item(Key={"roll_no": roll_no}).get("Item")
    if item is None:
        return {"statusCode": 404, "body": json.dumps({"error": "result not found"})}
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(item, default=str),
    }
```

*src/get_result.py. The DynamoDB client is created outside the handler so warm invocations reuse it.*

#### Build, deploy and watch

```bash
sam build
sam deploy --guided
sam logs --stack-name results-api --name GetResultFunction --tail
```

*`--guided` asks for a stack name and Region once and saves the answers in samconfig.toml.*

After a load test, the log tail shows lines like these from CloudWatch Logs; your IDs and numbers will differ.

```plaintext
START RequestId: 6f1c2a9e-3b7d-4e55-9a41-0c8d2f7b1e90 Version: $LATEST
END RequestId: 6f1c2a9e-3b7d-4e55-9a41-0c8d2f7b1e90
REPORT RequestId: 6f1c2a9e-3b7d-4e55-9a41-0c8d2f7b1e90	Duration: 41.37 ms	Billed Duration: 42 ms	Memory Size: 512 MB	Max Memory Used: 88 MB
```

Max Memory Used of 88 MB against 512 MB configured looks wasteful, but Lambda gives CPU in proportion to memory. Test a few sizes before cutting it; a lower setting can make each call slower and sometimes costlier.

---

## 5. Synchronous and Asynchronous Flows

Showing a result is synchronous: the student waits for the answer. Building 1.8 lakh PDF marksheets is not something any student should wait for. That part became an asynchronous, event driven pipeline.

![Asynchronous marksheet pipeline in two rows. First row: results published sends one message per student to an SQS queue, yellow, which holds marksheet jobs and feeds the Marksheet Lambda, yellow, which builds the PDF. Second row: the Lambda saves to an S3 bucket, one PDF per student, whose upload event triggers the Notify Lambda, which sends an SES email with the download link, shown in black as the final outcome.](../images/aws-serverless-architecture/1796033875434-726461248.png)

*Slow work goes through a queue, so a spike only makes the queue longer, never the website slower.*

- **SQS in the middle:** absorbs the burst. Lambda pulls messages in batches and scales its pollers with the backlog.
- **S3 event notification:** an upload to the bucket triggers the next function without any code polling for it.
- **Retries for free:** if the marksheet function fails, the message becomes visible again and is retried. Add a dead letter queue so poison messages stop retrying forever.

> 💡 **Think in events, not servers**
> 
> In a serverless design the question is never which machine runs this. It is: what event starts this work, which service reacts, and where does the result go next. Draw those arrows first and the services fall into place.

---

## 6. Limits and Costs You Must Know

| Limit | Value | Why it matters |
|---|---|---|
| Lambda max run time | 15 minutes | Long batch jobs need Step Functions, Fargate or batching |
| Lambda memory | 128 MB to 10,240 MB | CPU scales with memory |
| Default concurrency quota | 1,000 per Region, adjustable | Shared by every function in the account |
| Synchronous payload | 6 MB request and response | Return S3 links for big files |
| API Gateway HTTP API timeout | 30 seconds | Slow work must move to an async flow |
| Lambda free tier | 1 million requests and 400,000 GB seconds a month | Small projects often cost nothing |

Serverless is cheap when traffic is spiky or low. It can be more expensive than a well used container fleet when traffic is high and flat all day, because you pay a premium per unit of compute for never managing capacity. Teams with steady heavy load often run the API on ECS Fargate or EKS and keep Lambda for events and background jobs.

|  | EC2 with Auto Scaling | ECS on Fargate | Lambda |
|---|---|---|---|
| You manage | OS, patches, AMIs, scaling | Container image and task size | Function code and config |
| Scale up speed | Minutes | About a minute per task | Seconds, per request |
| Idle cost | Full instance price | Running task price | Zero |
| Best for | Steady load, special OS needs | Long running services | Spiky, event driven work |

---

## 7. Samar's Result Day, Replayed Properly

1. **Seed the data early:** results were loaded into DynamoDB at 2:30 PM with a batch write script, not at 2:59 PM.
2. **Do the concurrency sum:** expected peak of 4,000 requests per second x 0.09 seconds = about 360 concurrent runs, well inside the 1,000 quota.
3. **Load test:** a 10 minute test at 5,000 requests per second showed p99 latency of 180 ms and zero 5xx errors.
4. **Set alarms:** CloudWatch alarms on Lambda `Throttles`, `Errors` and the API's 5xx count, sent to the team's Slack channel.
5. **Go live:** at 3 PM, 2.1 lakh students checked results in the first hour. Not one 502.
6. **Marksheets:** 2.1 lakh PDFs were built through the queue in about 25 minutes, with 14 failures landing in the dead letter queue for a manual look.

The monthly bill for the portal dropped from about ₹42,000 to roughly ₹7,800, most of it DynamoDB storage and the result day traffic. The two EC2 instances were terminated a week later.

> **Note**
> 
> Serverless did not remove operations work for Samar. It changed it: from patching servers and tuning Auto Scaling to watching quotas, cold starts, IAM permissions and per function alarms.

---

## 8. Common Myths

**✅ Pros**

- Reality: servers exist, AWS just runs and patches them for you.
- Reality: at high steady traffic, containers can cost less than Lambda.
- Reality: Lambda has quotas, so plan concurrency and ask for increases early.
- Reality: with arm64, small packages and warm traffic, cold starts rarely matter for most APIs.

**❌ Cons**

- Myth: serverless means there are no servers at all.
- Myth: serverless is always the cheapest option.
- Myth: serverless scales infinitely with no limits.
- Myth: cold starts make Lambda useless for user facing APIs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Opening a new DB connection per call into RDS | Connections run out during bursts | Use DynamoDB, or RDS Proxy, and create clients outside the handler |
| Doing slow work inside the API call | Requests hit the 30 second API timeout | Push the job to SQS and return 202 straight away |
| One giant function for the whole app | Huge package, slow cold starts, broad IAM role | One function per job with its own least privilege role |
| No dead letter queue on async sources | Bad messages retry forever and cost money | Add a DLQ and alarm when it is not empty |
| Ignoring account level concurrency | One busy function throttles all the others | Set reserved concurrency for critical functions |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is serverless architecture? | Managed services, event driven, auto scaling, pay per use, no server management |
| When would you not use Lambda? | Runs over 15 minutes, high steady load, special OS or GPU needs |
| How do you handle cold starts? | Small packages, arm64, SnapStart for supported runtimes, provisioned concurrency for strict latency |
| Why is RDS tricky with Lambda? | Connection exhaustion during bursts, solved with RDS Proxy or DynamoDB |
| How do you size concurrency? | Requests per second x duration, compare with the Region quota |

#### A weak answer and a strong one

> Serverless means we do not need servers, so we just use Lambda for everything and it scales automatically.

> Serverless means building from managed services that run on events, scale on their own and bill per use. On AWS that is usually API Gateway, Lambda, DynamoDB, S3 and SQS. I moved a results portal to it: I sized concurrency as requests per second times duration, put PDF generation behind SQS with a dead letter queue, and the bill fell by over 80%. For steady heavy APIs I would still compare it with Fargate.

The strong answer defines the term, names real services, shows one calculation and admits where serverless is not the best fit. That balance is what interviewers look for.

---

## 11. Try This Today

Build a tiny serverless API inside the AWS free tier in about 30 minutes.

- **Install:** the AWS CLI and the SAM CLI, then configure a profile for a personal sandbox account.
- **Start:** run `sam init`, pick the Hello World example with a Python runtime, then `sam build` and `sam deploy --guided`.
- **Call it:** open the API URL from the stack outputs in a browser, then run `sam logs --stack-name <your stack> --tail` and read the REPORT lines.
- **Extend it:** add a DynamoDB table and a `DynamoDBReadPolicy` like the template above, then redeploy.
- **Clean up:** run `sam delete` so nothing keeps running or storing data.

---

## 12. Key Takeaways

- Serverless architecture uses managed services that run on events, scale automatically and bill per use.
- On AWS the core set is API Gateway, Lambda, DynamoDB, S3, SQS, SNS, EventBridge and Step Functions.
- Concurrency is requests per second times duration; check it against the 1,000 per Region default quota.
- Put slow work behind a queue and give every async source a dead letter queue.
- Serverless shines for spiky, event driven work; compare with containers for steady heavy load.
- Next up is **CQRS**, which splits the write side and the read side of an application so each can scale and change on its own.
