# X-Ray

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-x-ray

Zara was a backend engineer at a food delivery startup in Hyderabad. The checkout flow looked simple from the outside: a REST API on API Gateway, a checkout Lambda, a coupon service on ECS, a payment service and a few DynamoDB tables. Behind it sat nine services owned by four small teams. Most days checkout finished in under a second.

One Friday at 8:15 PM, right in the dinner rush, checkout started taking 6 to 7 seconds. About one order in six timed out, and in the first hour roughly 1,800 carts were abandoned. Every team opened its own CloudWatch Logs and every team said the same thing: our service looks fine. Zara spent three hours jumping between log groups, matching timestamps by hand, before someone noticed a coupon change that had gone out that morning. The bug was found by luck, not by method.

The next Monday Zara turned on AWS X-Ray across the checkout path. This lesson is what Zara learned, and how the same incident goes when every request leaves a trace.

![Map of this topic. A black header node, AWS X-Ray, points to six parts. What X-Ray does, one request across every service. Turning it on for Lambda and API Gateway. Traces and segments, the building blocks. Finding slow requests with filters and the trace map. How data travels, through the SDK, the collector and sampling. And interview questions, what they really ask.](../images/aws-x-ray/1796023091973-288772368.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What X-Ray Actually Is

> 💡 **In one line**
> 
> AWS X-Ray is a distributed tracing service that follows a single request as it moves through API Gateway, Lambda, containers, databases and other services, and shows exactly how much time each step took and where it failed.

Logs tell you what happened inside one service. Metrics tell you how a service behaves on average. Neither can easily answer the question Zara had on Friday night: *for this one slow checkout, which of the nine services ate the time?* X-Ray answers that by giving every request a **trace ID** and carrying it from service to service.

| Signal | Answers | Example from Zara's checkout |
|---|---|---|
| Metrics (CloudWatch) | How much, how often, on average | Checkout p99 latency jumped from 0.9 s to 6.9 s |
| Logs (CloudWatch Logs) | What exactly happened inside one service | coupon-service logged "coupon applied" for order ORD-88213 |
| Traces (X-Ray) | Where the time went across services for one request | 5.8 s of 6.9 s was a DynamoDB Scan inside coupon-service |

You still need all three. X-Ray does not replace logs or metrics, it connects them. In the CloudWatch console today, X-Ray traces, the trace map and CloudWatch Application Signals sit side by side, so you can jump from an alarm to the traces behind it.

---

## 2. The Building Blocks: Traces, Segments and Annotations

- **Trace:** the full journey of one request, identified by a trace ID such as `1-6ae6a360-4f1c2b9d8e7a6b5c4d3e2f10`. The middle part is the start time in hex, the last part is random.
- **Segment:** the work one service did for that request: the checkout Lambda, the coupon service, and so on. A segment records start time, end time, HTTP status and whether it was an error or fault.
- **Subsegment:** a smaller piece inside a segment, such as a call to DynamoDB, an HTTP call to a payment gateway, or a block of your own code you choose to time.
- **Annotations:** key value pairs that X-Ray **indexes**, so you can search with them. Up to 50 per trace. Use them for order IDs, customer tier or region.
- **Metadata:** extra data stored with the segment but **not indexed**. Good for debugging details such as the cart size, never for searching.
- **Errors, faults and throttles:** an error is a 4xx client problem, a fault is a 5xx server problem, and a throttle is a 429. X-Ray colours them differently on the trace map.

The trace ID travels between services in an HTTP header. AWS services add and forward it for you, and the SDKs pass it on in outgoing calls.

```plaintext
X-Amzn-Trace-Id: Root=1-6ae6a360-4f1c2b9d8e7a6b5c4d3e2f10;Parent=53995c3f42cd8ad8;Sampled=1
```

*Root is the trace ID, Parent is the calling segment, and Sampled=1 means this request is being recorded.*

---

## 3. How Trace Data Reaches X-Ray

![Flow of trace data from top to bottom. Your code, using the X-Ray SDK or OpenTelemetry. A sampling decision, record this request or not. The daemon or collector, listening on UDP port 2000 or OTLP port 4317. The X-Ray service, highlighted in yellow, which joins segments by trace ID. At the bottom, in black, the trace map and analytics in the CloudWatch console.](../images/aws-x-ray/1796023092974-882254449.png)

*Your code never calls X-Ray for every request. A local agent batches the data and sends it on.*

Your application does not send each segment straight to AWS. It hands segments to a local agent, which batches them and calls the X-Ray API. The agent depends on where your code runs.

| Where code runs | What sends the traces | What you configure |
|---|---|---|
| Lambda | Built into the Lambda service | Turn on active tracing and give the role X-Ray write access |
| API Gateway REST API | Built into API Gateway | Turn on X-Ray tracing on the stage |
| ECS or EKS | A sidecar or DaemonSet: ADOT collector, CloudWatch agent or the X-Ray daemon | Point the app at localhost, port 4317 for OTLP or UDP 2000 for the daemon |
| EC2 | The CloudWatch agent or ADOT collector on the instance | Install the agent and add an instance role with X-Ray write access |

**Sampling** keeps cost and overhead under control. The default rule records the first request each second and 5% of any further requests, per host. So a service at 200 requests per second records roughly 11 per second, not 200. You can add your own rules for important paths, which we do in section 6.

> **Note**
> 
> AWS has moved the classic X-Ray SDKs and the X-Ray daemon into maintenance mode and recommends OpenTelemetry for new instrumentation, through the AWS Distro for OpenTelemetry (ADOT) or the CloudWatch agent. Existing SDK code keeps working, and the traces land in the same place. For new services, start with OpenTelemetry.

---

## 4. Turning On Tracing for Lambda and API Gateway

For a serverless path like Zara's, most of the work is two settings and one IAM policy. The function and API names below are from Zara's account; use your own.

```bash
aws lambda update-function-configuration \
  --function-name checkout-handler \
  --tracing-config Mode=Active \
  --query 'TracingConfig'
```

*Mode=Active tells Lambda to sample and record traces for this function. The default is PassThrough.*

```plaintext
{
    "Mode": "Active"
}
```

```bash
aws iam attach-role-policy \
  --role-name checkout-handler-role \
  --policy-arn arn:aws:iam::aws:policy/AWSXRayDaemonWriteAccess
```

*The execution role needs xray:PutTraceSegments and xray:PutTelemetryRecords. The console adds this for you, the CLI does not.*

```bash
aws apigateway update-stage \
  --rest-api-id a1b2c3d4e5 \
  --stage-name prod \
  --patch-operations op=replace,path=/tracingEnabled,value=true
```

*Turns on X-Ray for the prod stage of a REST API. HTTP APIs do not support X-Ray tracing, so this only applies to REST APIs.*

After a few requests, API Gateway and Lambda segments start appearing. But they only show *that* Lambda was slow. To see what happened inside the function and inside the coupon service, you instrument your own code.

---

## 5. Instrumenting Your Own Code

#### Python with the X-Ray SDK

Zara's coupon service was Python. `patch_all()` wraps boto3, requests and other common libraries, so every DynamoDB or HTTP call becomes a subsegment automatically. The custom subsegment adds annotations you can search later.

```python
import boto3
from aws_xray_sdk.core import patch_all, xray_recorder

patch_all()
table = boto3.resource("dynamodb").Table("coupons")


def apply_coupon(order_id, code, amount):
    with xray_recorder.in_subsegment("apply_coupon") as subsegment:
        subsegment.put_annotation("order_id", order_id)
        subsegment.put_annotation("coupon_code", code)
        subsegment.put_metadata("cart_amount", amount)
        item = table.get_item(Key={"code": code}).get("Item")
        if not item:
            return amount
        return max(amount - int(item["discount"]), 0)
```

*order_id and coupon_code are annotations, so they are searchable. cart_amount is metadata, stored but not indexed.*

#### Containers with OpenTelemetry

For new services on ECS or EKS, use the OpenTelemetry SDK in the app and run the ADOT collector next to it. The app sends spans over OTLP, and the collector's `awsxray` exporter turns them into X-Ray segments.

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318
processors:
  batch:
    timeout: 5s
exporters:
  awsxray:
    region: ap-south-1
service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [awsxray]
```

*A minimal ADOT collector config: receive OTLP on 4317 and 4318, batch spans, and export them to X-Ray in Mumbai.*

The ECS task role or EKS service account needs the same `AWSXRayDaemonWriteAccess` policy, otherwise the collector logs access denied errors and no traces appear.

---

## 6. Finding the Slow Request

The **trace map** in the CloudWatch console draws every service as a node, with average latency and error rates on each edge. A node with a red or orange ring has faults or errors. Clicking it lists the traces behind it. From the CLI you search with **filter expressions**.

| Filter expression | Finds |
|---|---|
| `responsetime > 3` | Requests slower than 3 seconds |
| `service("coupon-service") AND fault = true` | 5xx faults that touched the coupon service |
| `http.status = 504` | Requests that ended in a gateway timeout |
| `annotation.order_id = "ORD-88213"` | The exact checkout a customer complained about |
| `edge("checkout-handler", "coupon-service") { responsetime > 2 }` | Slow calls on one specific link |

```bash
aws xray get-trace-summaries \
  --start-time "$(date -u -d '-15 minutes' +%s)" \
  --end-time "$(date -u +%s)" \
  --filter-expression 'service("coupon-service") AND responsetime > 3' \
  --query 'TraceSummaries[0:2].{Id:Id,Seconds:ResponseTime,Status:Http.HttpStatus}'
```

*Lists traces from the last 15 minutes where the coupon service was involved and the request took more than 3 seconds. The date flags are GNU date, as on a Linux server or CloudShell.*

```plaintext
[
    {
        "Id": "1-6ae6a360-4f1c2b9d8e7a6b5c4d3e2f10",
        "Seconds": 6.912,
        "Status": 200
    },
    {
        "Id": "1-6ae6a371-9a8b7c6d5e4f3a2b1c0d9e8f",
        "Seconds": 6.477,
        "Status": 200
    }
]
```

Open one of those trace IDs in the console, or fetch it with `aws xray batch-get-traces --trace-ids`, and the timeline shows each segment as a bar. In Zara's case one bar stood out immediately.

![One slow checkout trace. Top row from left to right: API Gateway, POST /checkout, 6.9 seconds. The checkout Lambda, 6.8 seconds. The coupon service on ECS, 6.1 seconds. Below the coupon service, highlighted in yellow, a DynamoDB Scan on the coupons table taking 5.8 seconds. It points to a black node, root cause found in one trace.](../images/aws-x-ray/1796023093777-305696952.png)

*The nested timeline makes the guilty call obvious: 5.8 of the 6.9 seconds sat in one DynamoDB Scan.*

#### Custom sampling rules and cost

For the checkout path, Zara wanted more than the default 5%. A higher priority rule just for checkout keeps the rest of the system on the cheap default.

```json
{
  "SamplingRule": {
    "RuleName": "checkout-post",
    "ResourceARN": "*",
    "Priority": 100,
    "FixedRate": 0.2,
    "ReservoirSize": 5,
    "ServiceName": "checkout-handler",
    "ServiceType": "*",
    "Host": "*",
    "HTTPMethod": "POST",
    "URLPath": "/checkout*",
    "Version": 1
  }
}
```

*Saved as checkout-rule.json and created with: aws xray create-sampling-rule --cli-input-json file://checkout-rule.json. Lower Priority numbers win.*

| Item | Free tier every month | After that |
|---|---|---|
| Traces recorded | First 100,000 | About $5 per million |
| Traces retrieved or scanned | First 1,000,000 | About $0.50 per million |
| Retention | 30 days for all traces | Export spans to logs or S3 if you need longer |

Prices can change, so check the X-Ray pricing page before a big rollout. For a startup like Zara's, sensible sampling kept the bill well under ₹1,000 a month.

---

## 7. Zara's Incident, Replayed Properly

Two months later a similar slowdown hit during a cricket final. This time Zara had traces, and the fix took 12 minutes instead of three hours.

1. **Alarm fires:** a CloudWatch alarm on checkout p99 above 2 seconds pages the on call engineer.
2. **Open the trace map:** the coupon-service node has the highest latency and its edge from checkout-handler is orange.
3. **Filter:** `service("coupon-service") AND responsetime > 3` returns 140 traces in 10 minutes.
4. **Read one timeline:** the DynamoDB subsegment shows `Scan` on the coupons table, 5.8 seconds, 2 million items read.
5. **Fix:** roll back the release, then change the code to `GetItem` on the partition key, which takes about 12 ms.
6. **Prove it:** the same filter now returns zero traces, and the trace map edge turns green again.

> 💡 **What changed**
> 
> Nothing about the services or the bug. What changed was that every request now carried a trace ID across all nine services, so the question "where did the time go?" had a direct answer instead of a three hour search through separate logs.

---

## 8. Common Myths

**✅ Pros**

- Reality: sampling records a small share of requests, so overhead and cost stay low.
- Reality: Lambda and API Gateway need only a setting and an IAM policy to start.
- Reality: X-Ray connects with logs and metrics; you still need both.
- Reality: OpenTelemetry instrumentation sends to X-Ray too, so you are not locked in.

**❌ Cons**

- Myth: tracing every request is required, so X-Ray is too expensive.
- Myth: X-Ray needs big code changes in every service.
- Myth: once you have traces you can stop writing logs.
- Myth: using X-Ray ties your code to an AWS only SDK forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Enabling tracing but not the IAM policy | No traces appear and nothing obvious fails | Attach AWSXRayDaemonWriteAccess to the role |
| Putting order IDs in metadata | You cannot search for them later | Use annotations for anything you will filter on |
| Expecting traces from an HTTP API | HTTP APIs do not support X-Ray tracing | Use a REST API stage or trace from the Lambda |
| Sampling 100% everywhere | Bills and overhead grow with traffic | Raise sampling only on critical paths |
| Instrumenting only one service | The trace stops at the first untraced hop | Propagate the trace header through every service |

---

## 10. Interview Questions on This Topic

X-Ray questions usually come up when the interviewer asks how you debug latency in microservices or serverless systems.

| Question | What a strong answer includes |
|---|---|
| What is distributed tracing? | One trace ID per request, carried across services, with timed segments |
| Segment vs subsegment? | Segment is one service's work; subsegments are downstream calls or code blocks inside it |
| Annotation vs metadata? | Annotations are indexed and searchable; metadata is stored but not indexed |
| How does sampling work? | Reservoir per second plus a fixed rate; default 1 per second plus 5%; custom rules by priority |
| How do traces reach X-Ray from ECS? | OpenTelemetry SDK, ADOT collector or CloudWatch agent sidecar, IAM write access |

#### A weak answer and a strong one

> X-Ray is an AWS monitoring tool that shows a service map of your application.

> X-Ray is AWS's distributed tracing service. Each request gets a trace ID that travels in the X-Amzn-Trace-Id header, and each service records a segment with subsegments for calls like DynamoDB. I add annotations such as order_id so I can filter traces, and I keep sampling low except on checkout. At my last job a trace showed 5.8 of 6.9 seconds in a DynamoDB Scan, and switching to GetItem fixed it.

The second answer explains the mechanism, uses the right terms correctly and ends with a real debugging story that invites good follow up questions.

---

## 11. Try This Today

This exercise fits inside the AWS free tier and takes about 30 minutes.

- **Create a function:** make a Python Lambda that calls `boto3.client("s3").list_buckets()` and returns the count.
- **Turn on tracing:** in the function's Monitoring and operations tools settings, enable active tracing, or use the CLI command from section 4.
- **Generate traffic:** invoke it 20 times with `aws lambda invoke --function-name demo out.json` in a loop.
- **Read the trace:** open the CloudWatch console, go to the trace map, click the function node and open one trace. Find the S3 subsegment and note its duration.
- **Add an annotation:** add the X-Ray SDK as a layer or package, put an annotation such as `user_type`, then search for it with `annotation.user_type = "test"`.

---

## 12. Key Takeaways

- X-Ray follows one request across many services and shows where the time and the errors are.
- A trace is made of segments and subsegments, joined by the trace ID in the X-Amzn-Trace-Id header.
- Annotations are indexed and searchable; metadata is not.
- Lambda and API Gateway REST APIs need a setting plus IAM write access; containers need an ADOT collector or CloudWatch agent.
- Sampling defaults to 1 request per second plus 5%, and custom rules raise it only where it matters.
- Next up is **EventBridge**, which shows how AWS services and your own apps send events to each other and trigger work automatically.
