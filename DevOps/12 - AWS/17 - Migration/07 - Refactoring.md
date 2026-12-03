# Refactoring

*AWS › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-refactoring

Aadhya ran the platform team at an edtech company in Hyderabad that conducts online mock exams for engineering entrance aspirants. The whole product was one Django monolith. A year earlier it had been rehosted from a data centre to AWS, and it now ran on 6 EC2 instances behind an Application Load Balancer, with an Amazon RDS for PostgreSQL database.

Result day was the problem. When the All India mock results went live at 10 AM, about 2.3 lakh students logged in within an hour, and most of them clicked "Download certificate". Each click made a web worker spend around 3 seconds of CPU drawing a PDF. Workers filled up, the ALB started returning 502 errors, and for 40 minutes about 38% of all requests failed, including students simply trying to see their scores. The team scaled the group to 24 instances by hand. It cost money and barely helped, because every instance was busy drawing PDFs.

Moving to bigger servers would not fix it, and nor would swapping the database for another managed service. The design itself was wrong for this load: slow work was happening inside a web request. Changing the design is what **refactoring** means in a cloud migration.

![Map of this topic. A black header node, Refactoring, points to six parts in a dashed box. What refactoring means: change the architecture. Build the new piece: SQS, Lambda and SAM. When it is worth it: signals and costs. Aadhya's result day: certificates carved out. Strangler fig: route, carve, repeat. And interview questions: what they really ask.](../images/aws-refactoring/1796034233809-495542491.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Refactoring Actually Is

> 💡 **In one line**
> 
> Refactoring, also called re architecting, is changing how an application is built so it can use cloud native services, for example moving slow work onto queues and serverless functions or splitting a monolith into separately deployed services, usually to scale better, cost less at peaks or ship faster.

In the 6 Rs it is the most expensive option and the one with the biggest long term payoff. Rehost moves servers. Replatform swaps plumbing. Refactor changes the shape of the app: how parts talk to each other, where state lives and what runs when.

A note on words. In everyday coding, "refactoring" means tidying code without changing behaviour. In migration talk, AWS uses *refactor or re architect* to mean a real architectural change. Same word, much bigger job.

Refactoring is rarely a big bang rewrite. Rewrites of a whole product tend to run late, because the old system keeps changing while the new one is built. The safe way is to carve out one piece at a time while the monolith keeps running.

---

## 2. When Refactoring Is Worth It

Aadhya had to justify the work to the founders. Refactoring takes weeks or months of engineering time, so it needs a business reason, not just a wish for nicer architecture.

| Signal | Refactor? | Why |
|---|---|---|
| Peaks 20x to 50x above normal traffic | Yes | Queues and serverless absorb spikes; fixed servers do not |
| Slow work inside web requests | Yes | Move it out of the request path |
| Every release needs the whole app redeployed and teams block each other | Often | Separate services let teams ship on their own |
| App works fine and changes twice a year | No | Rehost or replatform is enough |
| Vendor product you cannot change | No | Consider repurchase instead |
| Team has no time to run more moving parts | Not yet | Build skills first, start with one small piece |

Then pick the target for the new piece. These three cover most refactors on AWS.

| Target | Good for | You still manage | Watch out for |
|---|---|---|---|
| AWS Lambda | Event driven or bursty work, jobs under 15 minutes | Code, memory size, concurrency limits | Cold starts, the 15 minute timeout |
| Amazon ECS on Fargate | Long running services in containers | Container images, task size, scaling rules | Paying for idle tasks |
| Amazon EKS | Many services, teams already on Kubernetes | Cluster add ons, upgrades, manifests | Most operational effort of the three |

---

## 3. The Strangler Fig Pattern

The strangler fig is a tree that grows around an old tree until the old one is no longer needed. Martin Fowler borrowed the name for a migration pattern: put a routing layer in front of the old system, send one slice of traffic to a new component, and repeat until little or nothing of the old system is left.

![Strangler fig steps in two rows. Top row: today, the monolith serves everything. Then add a routing layer with ALB listener rules. Then carve one module, certificates first, highlighted in yellow. Bottom row: shift traffic while watching errors and keeping rollback. Then carve the next modules, notifications and reports, highlighted in yellow. Finally the black outcome box: the monolith shrinks or retires.](../images/aws-refactoring/1796034234966-688039955.png)

*Each slice is small enough to roll back with one routing change.*

On AWS the routing layer is often something you already have. Aadhya's monolith sat behind an Application Load Balancer, and ALB listener rules can send requests to different target groups by path, host or header. A target group can hold EC2 instances, IP addresses, or a Lambda function. So the first slice needed no new proxy at all.

Here is the routing change. A new target group of type `lambda` holds the request function, the load balancer gets permission to invoke it, and a rule sends one path to it.

```bash
aws elbv2 create-target-group --name certificates-tg --target-type lambda

aws lambda add-permission \
  --function-name certificates-request \
  --statement-id alb-invoke \
  --action lambda:InvokeFunction \
  --principal elasticloadbalancing.amazonaws.com \
  --source-arn arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/certificates-tg/6d0ecf831eec9f09

aws elbv2 register-targets \
  --target-group-arn arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/certificates-tg/6d0ecf831eec9f09 \
  --targets Id=arn:aws:lambda:ap-south-1:111122223333:function:certificates-request

aws elbv2 create-rule \
  --listener-arn arn:aws:elasticloadbalancing:ap-south-1:111122223333:listener/app/exam-alb/50dc6c495c0c9188/f2f7dc8efc522ab2 \
  --priority 10 \
  --conditions Field=path-pattern,Values='/api/certificates/*' \
  --actions Type=forward,TargetGroupArn=arn:aws:elasticloadbalancing:ap-south-1:111122223333:targetgroup/certificates-tg/6d0ecf831eec9f09
```

*Create the target group, allow the ALB to invoke the function, register it, then add a path rule at priority 10.*

```bash
aws elbv2 describe-rules \
  --listener-arn arn:aws:elasticloadbalancing:ap-south-1:111122223333:listener/app/exam-alb/50dc6c495c0c9188/f2f7dc8efc522ab2 \
  --query "Rules[].[Priority,Conditions[0].Values[0]]" --output text
```

```plaintext
10	/api/certificates/*
default	None
```

*Rule 10 catches certificate requests. Everything else falls through to the default rule and reaches the monolith as before.*

> **Note**
> 
> Rollback is one command: delete rule 10, and every request goes back to the monolith. Keep the old code path alive until the new one has survived a real peak.

---

## 4. Building the New Piece With SQS and Lambda

The new design splits one slow request into two fast steps. The request function only records the job on an Amazon SQS queue and answers straight away. A worker function drains the queue at a pace the team controls.

![Asynchronous certificate flow in two rows. Top row: the student clicks Download certificate, the ALB rule for /api/certificates/* matches, and the request Lambda, highlighted in yellow, returns 202 in about 40 milliseconds. Bottom row: the SQS queue, highlighted in yellow, with a dead letter queue after 3 tries. Then the worker Lambda, running at most 50 at once. Finally the black outcome box: the PDF is stored in S3 and the link is shown to the student.](../images/aws-refactoring/1796034240884-31416628.png)

*The web request no longer waits for the PDF. The queue soaks up the spike.*

Aadhya described it all in one AWS SAM template, so the whole service deploys as one CloudFormation stack.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31

Globals:
  Function:
    Runtime: python3.13
    MemorySize: 1024
    CodeUri: src/

Resources:
  CertificateJobsDLQ:
    Type: AWS::SQS::Queue
    Properties:
      MessageRetentionPeriod: 1209600

  CertificateJobs:
    Type: AWS::SQS::Queue
    Properties:
      VisibilityTimeout: 360
      RedrivePolicy:
        deadLetterTargetArn: !GetAtt CertificateJobsDLQ.Arn
        maxReceiveCount: 3

  CertificateBucket:
    Type: AWS::S3::Bucket

  RequestFunction:
    Type: AWS::Serverless::Function
    Properties:
      FunctionName: certificates-request
      Handler: request.handler
      Timeout: 10
      Environment:
        Variables:
          QUEUE_URL: !Ref CertificateJobs
      Policies:
        - SQSSendMessagePolicy:
            QueueName: !GetAtt CertificateJobs.QueueName

  WorkerFunction:
    Type: AWS::Serverless::Function
    Properties:
      Handler: worker.handler
      Timeout: 60
      Environment:
        Variables:
          BUCKET: !Ref CertificateBucket
      Policies:
        - S3WritePolicy:
            BucketName: !Ref CertificateBucket
      Events:
        Jobs:
          Type: SQS
          Properties:
            Queue: !GetAtt CertificateJobs.Arn
            BatchSize: 5
            FunctionResponseTypes:
              - ReportBatchItemFailures
            ScalingConfig:
              MaximumConcurrency: 50
```

*`template.yaml`*

- **VisibilityTimeout: 360:** six times the worker's 60 second timeout, as AWS recommends, so a message being worked on is not handed to a second worker.
- **RedrivePolicy:** after 3 failed attempts a message moves to the dead letter queue instead of retrying forever.
- **ReportBatchItemFailures:** the worker reports only the failed messages in a batch, so the 4 good ones are not processed again.
- **MaximumConcurrency: 50:** caps how many workers run at once, which protects the PostgreSQL database the PDF code reads from.

The request function is tiny. ALB sends it the HTTP request as an event and expects a response object back.

```python
import base64
import json
import os
import uuid

import boto3

sqs = boto3.client("sqs")
QUEUE_URL = os.environ["QUEUE_URL"]


def handler(event, context):
    raw = event.get("body") or "{}"
    if event.get("isBase64Encoded"):
        raw = base64.b64decode(raw).decode()
    body = json.loads(raw)
    job_id = str(uuid.uuid4())
    sqs.send_message(
        QueueUrl=QUEUE_URL,
        MessageBody=json.dumps({"job_id": job_id, "student_id": body["student_id"], "exam_id": body["exam_id"]}),
    )
    return {
        "statusCode": 202,
        "statusDescription": "202 Accepted",
        "isBase64Encoded": False,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"job_id": job_id, "status": "queued"}),
    }
```

*`src/request.py`*

The worker reuses the PDF drawing code lifted straight out of the Django app, now in its own module. Refactoring changes the architecture; it does not mean throwing away working business logic.

```python
import json
import os

import boto3

from certificate import render_pdf

s3 = boto3.client("s3")
BUCKET = os.environ["BUCKET"]


def handler(event, context):
    failures = []
    for record in event["Records"]:
        try:
            job = json.loads(record["body"])
            pdf = render_pdf(job["student_id"], job["exam_id"])
            key = f"certificates/{job['exam_id']}/{job['student_id']}.pdf"
            s3.put_object(Bucket=BUCKET, Key=key, Body=pdf, ContentType="application/pdf")
        except Exception:
            failures.append({"itemIdentifier": record["messageId"]})
    return {"batchItemFailures": failures}
```

*`src/worker.py`*

---

## 5. Deploying and Watching the New Service

```bash
sam validate --lint
sam build
sam deploy --stack-name certificates-svc --capabilities CAPABILITY_IAM --resolve-s3 --region ap-south-1
```

*Validate, package and deploy the stack. `--resolve-s3` lets SAM create its own bucket for build artifacts.*

```plaintext
Build Succeeded

Built Artifacts  : .aws-sam/build
Built Template   : .aws-sam/build/template.yaml

...

CloudFormation events from stack operations (refresh every 5.0 seconds)
...
CREATE_COMPLETE  AWS::Lambda::EventSourceMapping  WorkerFunctionJobs
CREATE_COMPLETE  AWS::CloudFormation::Stack      certificates-svc

Successfully created/updated stack - certificates-svc in ap-south-1
```

*Trimmed output of sam build and sam deploy. Resource names and timings will differ.*

Two CloudWatch metrics told Aadhya whether the new piece was healthy.

- **ApproximateAgeOfOldestMessage on the main queue:** how long the oldest waiting job has been there. If it keeps climbing, workers cannot keep up.
- **ApproximateNumberOfMessagesVisible on the dead letter queue:** anything above zero means some certificates failed three times and need a look. An alarm on this is a must.

---

## 6. Aadhya's Result Day, Done Properly

The team shipped the refactor in four weeks and tested it with a load test of 3 lakh fake certificate requests before the next result day.

1. **Week 1:** move the PDF code into its own module inside the monolith, with tests, so it can run anywhere.
2. **Week 2:** build the SAM stack and run it in a staging account against a copy of the database.
3. **Week 3:** add ALB rule 10 in production, first for internal staff accounts only using an extra header condition.
4. **Week 4:** drop the header condition so all students use the new path, then load test at 3 lakh requests.
5. **Result day:** watch queue age and the dead letter queue; the monolith keeps its old code path for rollback.
6. **Two weeks later:** delete the old PDF endpoint from Django once nobody calls it.

On the next result day, 2.4 lakh certificate requests arrived in 90 minutes. The web tier stayed at 6 instances and served zero 502 errors. The oldest queued job never waited more than 4 minutes, and the Lambda bill for the day was about ₹1,000.

> 💡 **What changed**
> 
> The servers did not get bigger. The slow work left the web request. Once the work sat on a queue, the spike became a backlog that 50 workers cleared steadily, and the students checking scores never noticed.

---

## 7. Common Myths

**✅ Pros**

- Reality: good refactors carve one slice at a time while the old system keeps running.
- Reality: refactor only the apps where scale, cost or speed of change justifies months of work.
- Reality: existing business logic is usually moved, not rewritten.
- Reality: serverless is one target; containers on ECS or EKS are equally valid.

**❌ Cons**

- Myth: refactoring means rewriting the whole app from scratch.
- Myth: every migrated app should eventually be refactored.
- Myth: you have to throw away the old code to go cloud native.
- Myth: refactoring always means moving to Lambda.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Big bang rewrite of the whole product | Months late, two systems to maintain | Strangler fig: one slice, then the next |
| No dead letter queue | Poison messages retry forever and block workers | RedrivePolicy with maxReceiveCount and an alarm |
| Unlimited Lambda concurrency | Hundreds of workers exhaust database connections | Set MaximumConcurrency or reserved concurrency |
| Visibility timeout shorter than the function timeout | Same job runs twice, duplicate PDFs | Set it to about six times the timeout |
| Deleting the old code path on launch day | No quick rollback | Keep it until the new path survives a real peak |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is refactoring in a migration? | Changing the architecture for cloud native benefits, unlike rehost or replatform |
| How do you refactor a monolith safely? | Strangler fig, routing layer, one slice at a time, rollback by routing |
| How would you handle a 50x spike of slow jobs? | Queue plus workers, concurrency cap, DLQ, queue age alarm |
| When would you not refactor? | Stable apps, vendor software, no business case, team not ready |
| What is a dead letter queue for? | Holding messages that keep failing so they do not block the queue |

#### A weak answer and a strong one

> Refactoring is converting a monolith into microservices on Kubernetes so it becomes cloud native.

> Refactoring changes the architecture, so I only do it where there is a business case. On an exam platform, certificate PDFs were generated inside web requests and result day caused 38% errors. We used the strangler fig pattern: an ALB path rule sent certificate requests to a Lambda that queued jobs in SQS, and capped workers wrote PDFs to S3. Next result day had zero 502s at 2.4 lakh requests, and rollback was deleting one rule.

---

## 10. Try This Today

Build a tiny version of Aadhya's queue in the AWS Free Tier. Lambda and SQS both have always free monthly allowances that easily cover this.

- **Install:** the AWS SAM CLI, then run `sam init` and pick the Python hello world template.
- **Add a queue:** add an SQS queue, a dead letter queue with `maxReceiveCount: 3`, and a worker function with an SQS event like the template above.
- **Deploy:** `sam build` then `sam deploy --guided`.
- **Send work:** push 20 messages with `aws sqs send-message` in a loop and watch the worker logs with `sam logs --stack-name <your stack> --tail`.
- **Break it:** make the worker raise an error for one message and confirm it lands in the dead letter queue after 3 tries. Then run `sam delete`.

---

## 11. Key Takeaways

- Refactoring changes the architecture, not just where the app runs, and needs a clear business reason.
- The strangler fig pattern carves one slice at a time behind a routing layer such as ALB listener rules.
- Moving slow work out of web requests onto SQS and Lambda turns traffic spikes into a backlog.
- Dead letter queues, concurrency caps and the right visibility timeout make the new piece safe.
- Keep the old path until the new one survives a real peak, so rollback is one routing change.
- Next up is **AWS Migration Hub**, which looks at how teams track the progress of many application migrations in one place.
