# Lambda

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-lambda

Harsh ran the cloud setup for an ethnic wear D2C brand in Jaipur. Every product photo the studio uploaded to S3 needed three thumbnails for the website and the app. The job lived in a Python script on a t3.large EC2 instance that checked the bucket every minute. It cost about ₹5,500 a month, sat idle for 22 hours a day and had to be patched like any other server.

Then came the week before the Diwali sale. The studio dropped 38,000 new photos in one evening. The script could manage about four images a second, so the backlog took more than two and a half hours to clear. For that whole time new products showed grey boxes instead of pictures, and the marketing team had already sent the sale emails. Harsh watched one CPU core pinned at 100% and thought: this work arrives in bursts, so why is a single server waiting for it all day?

![Map of this topic. Lambda points to six parts: functions, not servers, code that runs on events. How events arrive, sync, async and polling. Cold and warm starts in the execution environment. Deploy and test with the CLI, logs and a SAM template. Concurrency and cost, limits and GB seconds. And interview questions, what they really ask.](../images/aws-lambda/1796033176446-335064048.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Lambda Actually Is

> 💡 **In one line**
> 
> AWS Lambda is a serverless compute service that runs your function code when an event arrives, scales the number of copies up and down for you, and bills only for the requests and the milliseconds your code runs.

You give Lambda three things: your code, a **handler** (the function to call), and settings like memory and timeout. AWS keeps the servers, the operating system, the language runtime and the scaling. There is nothing to SSH into and nothing to patch.

Lambda supports managed runtimes such as Python, Node.js, Java, .NET and Ruby, and you can bring any language through a custom runtime or a container image. Each function runs on x86_64 or arm64 (Graviton). Arm is usually cheaper per GB second, so it is a good default for new functions.

> A server waits for work. A Lambda function only exists while there is work.

---

## 2. How Events Reach a Function

Lambda never runs on its own. Something has to invoke it, and the way it is invoked decides how errors and retries behave.

![Three event sources feed the Lambda service. API Gateway invokes synchronously and waits for the reply. S3 or EventBridge invoke asynchronously through an internal queue. An SQS queue is read by an event source mapping that polls it. The Lambda service, highlighted in yellow, finds or creates an execution environment, which runs your handler. The environment writes START, your logs and a REPORT line to CloudWatch Logs.](../images/aws-lambda/1796033182205-570794853.png)

*Three invocation models, one service in the middle.*

| Invocation type | Typical sources | Who retries on error |
|---|---|---|
| Synchronous | API Gateway, Application Load Balancer, aws lambda invoke | The caller. Lambda returns the error straight back |
| Asynchronous | S3 events, EventBridge, SNS | Lambda retries twice by default, then sends to a destination or DLQ if you set one |
| Event source mapping | SQS, Kinesis, DynamoDB Streams, Kafka | The message stays in the queue or stream until processed or expired |

Harsh's thumbnails fit the asynchronous model perfectly. S3 drops an event into Lambda's internal queue and moves on. If a photo fails because of a temporary error, Lambda tries again on its own.

---

## 3. Inside the Execution Environment: Cold and Warm Starts

Each copy of your function runs in an **execution environment**, a small isolated micro VM built on Firecracker. One environment handles one event at a time. If 50 events arrive together, Lambda runs 50 environments.

![Lifecycle of an execution environment. An event arrives and no idle environment exists. The init phase loads the code and runs the imports, highlighted in yellow. The invoke phase runs the handler for the event. The environment is then frozen and kept, so the next event is a warm start. Finally it is shut down after it sits idle.](../images/aws-lambda/1796033183706-13555618.png)

*Init runs once per environment. Invoke runs once per event.*

- **Cold start:** a new environment has to download your code, start the runtime and run everything outside the handler, such as imports and client creation. This adds from about a hundred milliseconds to a few seconds depending on runtime and package size.
- **Warm start:** an existing environment is reused. Only the handler runs, so it is fast. Anything you created outside the handler, like a boto3 client, is reused too.
- **Freeze and shutdown:** between events the environment is frozen. AWS shuts it down after some idle time, and you should never rely on how long that is.

> 💡 **Why this matters**
> 
> Put slow setup work, like creating SDK clients or loading a model, outside the handler. It then runs once per environment instead of once per event. Keep the handler itself small and stateless, because the next event may land on a brand new environment.

---

## 4. Writing, Deploying and Testing a Function

#### The handler

This is the function Harsh wrote. S3 sends a list of records; the code reads each image and writes three sizes to a separate thumbnail bucket.

```python
import os
import urllib.parse
from io import BytesIO

import boto3
from PIL import Image

s3 = boto3.client("s3")
THUMB_BUCKET = os.environ["THUMB_BUCKET"]
SIZES = [200, 600, 1200]


def lambda_handler(event, context):
    done = []
    for record in event["Records"]:
        bucket = record["s3"]["bucket"]["name"]
        key = urllib.parse.unquote_plus(record["s3"]["object"]["key"])
        body = s3.get_object(Bucket=bucket, Key=key)["Body"].read()
        for size in SIZES:
            img = Image.open(BytesIO(body))
            img.thumbnail((size, size))
            out = BytesIO()
            img.convert("RGB").save(out, format="JPEG", quality=85)
            out.seek(0)
            thumb_key = f"{size}/{key}"
            s3.put_object(Bucket=THUMB_BUCKET, Key=thumb_key, Body=out, ContentType="image/jpeg")
            done.append(thumb_key)
    return {"thumbnails": done}
```

*The boto3 client is created outside the handler so warm starts reuse it. Object keys arrive URL encoded, so unquote_plus turns + back into spaces.*

#### Package and create it

The Python runtime includes boto3 but not Pillow, so Pillow goes into the zip. The `--platform` flag downloads the Linux arm64 build even when you package on a Mac.

```bash
pip install --platform manylinux2014_aarch64 --implementation cp --python-version 3.13 --only-binary=:all: --target package pillow
(cd package && zip -qr ../function.zip .)
zip -q function.zip lambda_function.py

aws lambda create-function \
  --function-name thumbnail-maker \
  --runtime python3.13 \
  --architectures arm64 \
  --handler lambda_function.lambda_handler \
  --role arn:aws:iam::123456789012:role/thumbnail-maker-role \
  --zip-file fileb://function.zip \
  --memory-size 1024 \
  --timeout 30 \
  --environment "Variables={THUMB_BUCKET=studio-thumbs-prod}" \
  --region ap-south-1
```

*The role is the execution role: what the function itself may do, here read the upload bucket, write the thumbnail bucket and write logs.*

The CLI prints the new function's configuration. This is a trimmed version; your ARN and sizes will differ.

```plaintext
{
    "FunctionName": "thumbnail-maker",
    "FunctionArn": "arn:aws:lambda:ap-south-1:123456789012:function:thumbnail-maker",
    "Runtime": "python3.13",
    "Handler": "lambda_function.lambda_handler",
    "CodeSize": 4718233,
    "Timeout": 30,
    "MemorySize": 1024,
    "State": "Pending",
    "StateReason": "The function is being created.",
    "Architectures": [
        "arm64"
    ]
}
```

#### Invoke it and read the logs

```bash
aws lambda invoke \
  --function-name thumbnail-maker \
  --cli-binary-format raw-in-base64-out \
  --payload file://s3-event.json \
  response.json

aws logs tail /aws/lambda/thumbnail-maker --since 10m
```

*With AWS CLI v2, `--cli-binary-format raw-in-base64-out` lets you pass plain JSON as the payload.*

The first command prints the status of the call. The second shows the function's log stream. On Harsh's function the output looked like this; request IDs and timings will differ for you.

```plaintext
{
    "StatusCode": 200,
    "ExecutedVersion": "$LATEST"
}

2026-11-28T10:14:01.903000+00:00 2026/11/28/[$LATEST]5c1f0e9a START RequestId: 8f2c41d7-6b0e-4c55-9a1e-2d7b9c3f1a60 Version: $LATEST
2026-11-28T10:14:02.512000+00:00 2026/11/28/[$LATEST]5c1f0e9a END RequestId: 8f2c41d7-6b0e-4c55-9a1e-2d7b9c3f1a60
2026-11-28T10:14:02.512000+00:00 2026/11/28/[$LATEST]5c1f0e9a REPORT RequestId: 8f2c41d7-6b0e-4c55-9a1e-2d7b9c3f1a60 Duration: 412.37 ms Billed Duration: 1025 ms Memory Size: 1024 MB Max Memory Used: 187 MB Init Duration: 612.45 ms
```

The **REPORT** line is the most useful line in Lambda. *Init Duration* appears only on cold starts. Lambda now bills the init phase for functions on managed runtimes, which is why Billed Duration here is init plus invoke rounded up to the next millisecond. *Max Memory Used* tells you if the memory setting is too high or too low.

> **Note**
> 
> Memory is the only performance dial. CPU is allocated in proportion to memory, and at 1,769 MB a function gets the equivalent of one full vCPU. Doubling memory often halves duration for CPU heavy work, so the cost can stay almost the same while the function gets faster.

---

## 5. Infrastructure as Code with AWS SAM

Clicking in the console is fine for learning. For production Harsh moved to an **AWS SAM** template, which is CloudFormation with shortcuts for serverless resources. SAM also creates the S3 permission and the bucket notification for you.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31
Description: Product photo thumbnails

Resources:
  UploadBucket:
    Type: AWS::S3::Bucket
    Properties:
      BucketName: !Sub "${AWS::StackName}-uploads-${AWS::AccountId}"

  ThumbBucket:
    Type: AWS::S3::Bucket

  ThumbnailFunction:
    Type: AWS::Serverless::Function
    Properties:
      CodeUri: src/
      Handler: lambda_function.lambda_handler
      Runtime: python3.13
      Architectures:
        - arm64
      MemorySize: 1024
      Timeout: 30
      ReservedConcurrentExecutions: 100
      Environment:
        Variables:
          THUMB_BUCKET: !Ref ThumbBucket
      Policies:
        - S3ReadPolicy:
            BucketName: !Sub "${AWS::StackName}-uploads-${AWS::AccountId}"
        - S3CrudPolicy:
            BucketName: !Ref ThumbBucket
      Events:
        PhotoUploaded:
          Type: S3
          Properties:
            Bucket: !Ref UploadBucket
            Events: s3:ObjectCreated:*
```

*The read policy uses the bucket name string, not !Ref UploadBucket, to avoid a circular dependency between the bucket notification and the function role.*

```bash
sam build --use-container
sam deploy --guided --region ap-south-1
```

*`sam build --use-container` builds Pillow inside a Lambda like container. `--guided` asks for the stack name once and saves the answers in samconfig.toml.*

---

## 6. Concurrency, Limits and Cost

**Concurrency** is the number of environments running at the same moment. A rough rule: concurrency equals requests per second multiplied by average duration in seconds. 300 photos a second at 0.4 seconds each needs about 120 environments.

| Setting or limit | Value | What it means in practice |
|---|---|---|
| Memory | 128 MB to 10,240 MB | Also sets CPU and network share |
| Timeout | Up to 900 seconds (15 minutes) | Longer jobs belong on Fargate, ECS or Step Functions |
| Ephemeral storage /tmp | 512 MB default, up to 10,240 MB | Scratch space, wiped when the environment goes away |
| Zip package | 50 MB zipped upload, 250 MB unzipped with layers | Use a container image for bigger code |
| Container image | Up to 10 GB | Image stored in Amazon ECR |
| Account concurrency | Default quota of 1,000 per Region | Shared by all functions; raise it through Service Quotas |

- **Reserved concurrency:** guarantees a function a slice of the account pool and also caps it. Harsh set 100 so a photo flood could not starve the checkout functions or overwhelm the image bucket.
- **Provisioned concurrency:** keeps a number of environments initialised ahead of time on a published version or alias, removing cold starts for a price.
- **SnapStart:** takes a snapshot after init and resumes from it, cutting cold starts for Java, Python and .NET functions.

```bash
aws lambda put-function-concurrency --function-name thumbnail-maker --reserved-concurrent-executions 100
aws lambda get-account-settings --query 'AccountLimit.ConcurrentExecutions'
```

*Set reserved concurrency, then check the account wide limit.*

```plaintext
{
    "ReservedConcurrentExecutions": 100
}
1000
```

You pay per request and per **GB second** (memory in GB multiplied by billed seconds). The always free tier covers 1 million requests and 400,000 GB seconds each month. Harsh's 38,000 photos at 1 GB and about one second each come to roughly 38,000 GB seconds, well inside the free tier. The t3.large was retired the following week.

---

## 7. Harsh's Sale Night, Replayed Properly

Before the New Year sale the studio uploaded 41,000 photos. This time the run went like this.

1. **Upload:** each photo landing in the uploads bucket sends an `s3:ObjectCreated` event to Lambda's async queue.
2. **Scale out:** Lambda starts environments until it hits the reserved limit of 100, then keeps the rest queued.
3. **Process:** every environment reads one photo and writes three thumbnails to the separate thumbnail bucket.
4. **Retry:** 23 photos hit a temporary S3 error and succeed on Lambda's automatic retry.
5. **Catch failures:** 2 corrupted files land in an on failure destination, an SQS queue the studio checks the next morning.
6. **Watch:** a CloudWatch alarm on the Errors metric stays green, and the whole backlog clears in about 7 minutes.

No grey boxes, no idle server and no patch day. The only thing Harsh still owns is the code and its settings.

---

## 8. Common Myths

**✅ Pros**

- Reality: servers still exist; AWS runs, patches and scales them so you do not.
- Reality: cold starts are often a few hundred milliseconds, and SnapStart or provisioned concurrency can hide them.
- Reality: a function busy all day can cost more than a small container, so do the maths for steady traffic.
- Reality: functions run up to 15 minutes; longer work fits Fargate or Step Functions.

**❌ Cons**

- Myth: serverless means there are no servers at all.
- Myth: cold starts make Lambda useless for any API.
- Myth: Lambda is always the cheapest option.
- Myth: Lambda can run any job, however long it takes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing output to the bucket that triggers the function | Each write fires a new event, creating a costly loop | Use a separate bucket or a prefix filter on the trigger |
| Creating SDK clients inside the handler | Every event pays the setup cost again | Create clients once, outside the handler |
| Leaving memory at 128 MB for heavy work | Slow runs and timeouts, sometimes a higher bill | Test a few memory sizes and read Max Memory Used |
| No reserved concurrency on a bursty function | It eats the account pool and throttles other functions | Set a sensible cap for that function |
| Ignoring async failures | Events fail silently after the retries | Add an on failure destination or DLQ and alarm on it |

---

## 10. Interview Questions on This Topic

Lambda questions come up in almost every AWS or DevOps interview, often with a follow up about cost or cold starts.

| Question | What a strong answer includes |
|---|---|
| What is a cold start and how do you reduce it? | Init phase on a new environment; smaller packages, init outside handler, SnapStart, provisioned concurrency |
| Sync vs async invocation? | Caller waits vs internal queue; who retries; destinations and DLQs |
| How does Lambda scale and what can stop it? | One event per environment, account concurrency quota, reserved concurrency, throttling |
| When would you not use Lambda? | Jobs over 15 minutes, steady high traffic, GPUs, long lived connections |
| How is Lambda billed? | Requests plus GB seconds, memory sets CPU, free tier, init phase billed too |

#### A weak answer and a strong one

> Lambda is serverless, so it scales automatically and is cheaper than EC2.

> Lambda runs a handler per event inside isolated environments, one event per environment at a time, so concurrency is roughly requests per second times duration. I size memory by testing, since CPU follows memory, and I cap bursty functions with reserved concurrency. Last year I replaced an always on EC2 thumbnail server with an S3 triggered function; it cleared 38,000 images in minutes and the compute bill dropped to almost nothing.

The strong answer explains how scaling actually works, names the controls an engineer touches and ends with a real result and numbers.

---

## 11. Try This Today

Build a tiny event driven function in about 30 minutes, inside the free tier.

- **Create:** in the Lambda console, create a Python 3.13 function on arm64 that logs the incoming event and returns the object key.
- **Trigger:** add an S3 trigger on a new test bucket for `s3:ObjectCreated:*` events.
- **Watch:** upload three files, then run `aws logs tail /aws/lambda/<your-function> --follow` and find the REPORT lines.
- **Compare:** note the Init Duration on the first upload and its absence on the next ones. Then change memory from 128 MB to 1024 MB and compare Duration.
- **Clean up:** delete the function, the bucket and the log group when you are done.

---

## 12. Key Takeaways

- Lambda runs your handler on events and bills for requests and GB seconds, not for idle time.
- Sync, async and event source mapping invocations differ in who retries and how failures surface.
- Init runs once per environment; keep heavy setup outside the handler and watch Init Duration in the REPORT line.
- Memory sets CPU, so tune it by testing; cap bursty functions with reserved concurrency.
- Functions stop at 15 minutes, so long or steady workloads usually belong on containers.
- Next up is **ECS**, which shows how to run long lived containers on AWS when a function is not the right fit.
