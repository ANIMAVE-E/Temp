# Cold Starts

*AWS › Serverless Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cold-starts

Esha was a backend engineer at a bus ticketing startup in Jaipur. The checkout API ran on AWS Lambda behind Amazon API Gateway: a Java 21 Spring Boot app packaged as a 48 MB JAR, with 1024 MB of memory. Most requests finished in about 120 ms, and the dashboards looked green almost all day.

The trouble came at 6 AM, when bookings for popular weekend routes opened and traffic jumped from a few requests a second to a few hundred. Lambda scaled out quickly, but every new execution environment had to start the JVM and Spring before it could answer. Those requests took close to 7 seconds, and the mobile app gave up after 6. In one week, about 1,100 checkouts were abandoned during the morning rush, roughly ₹4.4 lakh in lost bookings. The product manager called it "Lambda being slow". Esha suspected something more specific: cold starts.

![Map of this topic. A black header node reads Cold Starts and points to six parts. The idea, a new environment and its init. Measure it, with the Init Duration field. When they happen, on scale out and after idle. SnapStart, which restores a snapshot. Shrink the init, through package size and memory. And provisioned concurrency, warm before the rush.](../images/aws-cold-starts/1796033694488-71146076.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Cold Start Is

> 💡 **In one line**
> 
> A cold start is the extra time Lambda spends creating a new execution environment, downloading your code and running its init phase before it can handle a request; a warm start reuses an environment that already did all of that.

Lambda runs each function in an **execution environment**, a small isolated micro VM with your runtime and code. One environment handles one request at a time. After a request, Lambda freezes the environment and keeps it for a while, so the next request can skip setup completely. That reuse is a warm start.

A cold start has three parts: creating the environment and fetching your code or container image, starting the runtime such as the JVM or Python interpreter, and running your *init code*, everything outside the handler. For Esha's Spring Boot app, the last part was the expensive one.

![Lambda execution environment lifecycle in two rows. Row one: a request arrives and there is no free environment. Lambda creates an environment and downloads the code or image. Then the init phase runs the runtime and static code, highlighted in yellow. Row two: the invoke phase runs the handler. Finally, shown in black, the environment is frozen and kept, so the next call is warm.](../images/aws-cold-starts/1796033696795-630070058.png)

*Only the first request into a new environment pays for creation and init.*

---

## 2. When Cold Starts Happen

- **The first request:** after you create or update a function, or publish a new version.
- **Scaling out:** when concurrent requests exceed the warm environments, each extra one needs a new environment. This was Esha's 6 AM problem.
- **After idle time:** Lambda reclaims unused environments. There is no fixed timeout you can count on.
- **Routine recycling:** Lambda also replaces environments now and then, even busy ones, for maintenance.

For a function with steady traffic, cold starts are usually a small share of invocations. The pain shows up in the tail: p99 latency, sudden bursts, and quiet functions that get one request every few minutes.

> Average latency hides cold starts. Always look at p99, and at the minutes right after a traffic jump.

---

## 3. Measuring Cold Starts

Every invocation writes a `REPORT` line to CloudWatch Logs. On a cold start it carries an extra field, `Init Duration`. This is a real line shape from Esha's function on a cold start; your IDs and numbers will differ.

```plaintext
REPORT RequestId: 8c2f7d4a-61b9-4e0c-9a3f-2d5e7b1c4f86	Duration: 412.37 ms	Billed Duration: 6338 ms	Memory Size: 1024 MB	Max Memory Used: 231 MB	Init Duration: 5925.11 ms
```

The handler took 412 ms, but the init took 5.9 seconds. Since August 2025, AWS bills the init phase for on demand functions too, so the billed duration includes it. A cold start costs money as well as time.

To see the pattern over a day, Esha ran this query in CloudWatch Logs Insights against `/aws/lambda/checkout-api`. Lambda REPORT lines get discovered fields like `@duration` and `@initDuration`.

```plaintext
filter @type = "REPORT"
| stats count(*) as invocations,
        count(@initDuration) as coldStarts,
        avg(@initDuration) as avgInitMs,
        max(@initDuration) as maxInitMs
  by bin(1h)
```

*CloudWatch Logs Insights query. count(@initDuration) only counts lines that have the field, which means cold starts.*

```plaintext
bin(1h)               invocations  coldStarts  avgInitMs  maxInitMs
2026-11-24 06:00:00   18342        417         5871.4     6912.8
2026-11-24 07:00:00   21907        238         5802.9     6640.2
2026-11-24 14:00:00   4113         96          5910.6     6587.5
```

About 2.3% of requests in the 6 AM hour were cold, and each one cost almost 6 seconds. That was enough to break checkout for hundreds of people every morning. The fix had to target the init time and the burst, not the handler.

---

## 4. Shrink the Init First

Before paying for any feature, make the init itself cheaper. These levers work on every runtime.

| Lever | Why it helps | Typical example |
|---|---|---|
| Smaller package | Less code to download and load | Drop unused libraries, bundle Node.js with esbuild |
| More memory | Lambda gives CPU in proportion to memory | Raise 1024 MB to 2048 MB and measure |
| Lighter framework | Less classpath scanning and wiring at start | Fewer Spring auto configurations, or a lighter framework |
| Lazy work | Only load what the first request needs | Load rarely used clients on first use |
| Reuse clients | Create SDK clients once, outside the handler | Module level boto3 or AWS SDK clients |
| arm64 (Graviton) | Often cheaper per GB second, similar or better speed | Set Architectures to arm64 and test |

The seat search function in Python shows the right shape. The DynamoDB table object is created once during init and reused by every warm request.

```python
import json
import os

import boto3

TABLE = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def handler(event, context):
    route_id = event["pathParameters"]["routeId"]
    item = TABLE.get_item(Key={"routeId": route_id}).get("Item", {})
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"routeId": route_id, "seatsLeft": int(item.get("seatsLeft", 0))}),
    }
```

*app.py for seat-search. Init work at module level runs once per environment, not once per request.*

> **Note**
> 
> Do not move everything into init blindly. Work done at init speeds up warm requests but lengthens every cold start. Put shared, always needed setup there, and load rare things lazily.

---

## 5. SnapStart: Restore Instead of Start

For Java, the init was still about 4 seconds after trimming. **Lambda SnapStart** changes the problem. When you publish a version, Lambda runs the init once, takes a snapshot of the initialised memory and disk state, and caches it. New environments then restore from that snapshot instead of starting from scratch. SnapStart supports Java 11 and later, Python 3.12 and later, and .NET 8 and later.

```bash
aws lambda update-function-configuration \
  --function-name checkout-api \
  --snap-start ApplyOn=PublishedVersions

aws lambda publish-version --function-name checkout-api

aws lambda get-function-configuration \
  --function-name checkout-api --qualifier 57 \
  --query SnapStart
```

*SnapStart applies only to published versions, so the API Gateway integration must call an alias or version, not $LATEST.*

```plaintext
{
    "ApplyOn": "PublishedVersions",
    "OptimizationStatus": "On"
}
```

On a restored environment, the REPORT line shows `Restore Duration` instead of `Init Duration`. Two cautions come with snapshots. Anything unique created during init, such as random seeds, temporary credentials or open network connections, is shared by every restored copy, so recreate those after restore with runtime hooks. And SnapStart cannot be combined with provisioned concurrency on the same version.

---

## 6. Provisioned Concurrency: Warm Before the Rush

**Provisioned concurrency** keeps a set number of environments initialised on a version or alias at all times. Requests up to that number never see a cold start. You pay for the configured concurrency for as long as it is on, so it fits predictable peaks best. Esha used it for the Python seat search function, which got hammered at 6 AM.

```bash
aws lambda put-provisioned-concurrency-config \
  --function-name seat-search \
  --qualifier live \
  --provisioned-concurrent-executions 10
```

```plaintext
{
    "RequestedProvisionedConcurrentExecutions": 10,
    "AllocatedProvisionedConcurrentExecutions": 0,
    "Status": "IN_PROGRESS",
    "LastModified": "2026-11-24T10:12:41+0000"
}
```

Ten warm environments all day is wasteful when the rush lasts three hours. Application Auto Scaling can raise the number just before 6 AM IST.

```bash
aws application-autoscaling register-scalable-target \
  --service-namespace lambda \
  --resource-id function:seat-search:live \
  --scalable-dimension lambda:function:ProvisionedConcurrency \
  --min-capacity 10 --max-capacity 80

aws application-autoscaling put-scheduled-action \
  --service-namespace lambda \
  --resource-id function:seat-search:live \
  --scalable-dimension lambda:function:ProvisionedConcurrency \
  --scheduled-action-name morning-rush \
  --schedule "cron(45 5 * * ? *)" \
  --timezone "Asia/Kolkata" \
  --scalable-target-action MinCapacity=60,MaxCapacity=80
```

*A second scheduled action at 9:30 AM sets MinCapacity back to 10.*

Both functions live in one SAM template, so the setup is in code rather than in console clicks.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31
Resources:
  CheckoutApi:
    Type: AWS::Serverless::Function
    Properties:
      FunctionName: checkout-api
      Runtime: java21
      Handler: com.example.checkout.StreamLambdaHandler::handleRequest
      CodeUri: checkout/
      MemorySize: 2048
      Architectures:
        - arm64
      AutoPublishAlias: live
      SnapStart:
        ApplyOn: PublishedVersions
  SeatSearch:
    Type: AWS::Serverless::Function
    Properties:
      FunctionName: seat-search
      Runtime: python3.13
      Handler: app.handler
      CodeUri: search/
      MemorySize: 512
      Architectures:
        - arm64
      AutoPublishAlias: live
      ProvisionedConcurrencyConfig:
        ProvisionedConcurrentExecutions: 10
      Environment:
        Variables:
          TABLE_NAME: seat-inventory
```

*template.yaml: SnapStart for the Java checkout, provisioned concurrency for the Python search.*

![Decision flow for handling cold starts, top to bottom. The first yellow question asks whether a person is waiting on this response. If no, accept cold starts for queues and batch jobs, shown in grey. If yes, shrink the init first through package size, memory and lazy work. Then the second yellow question asks whether it is still too slow after trimming. For Java, Python and .NET, use SnapStart to restore from a snapshot. For known peaks, use provisioned concurrency to be warm before the rush, shown in black.](../images/aws-cold-starts/1796033705099-390443779.png)

*Fix the init first, then pick SnapStart or provisioned concurrency for what remains.*

---

## 7. Esha's Mornings, Fixed

1. **Measured:** the Logs Insights query showed 2.3% cold requests at 6 AM with 5.9 second inits.
2. **Trimmed:** removed unused Spring starters, cut the JAR from 48 MB to 29 MB and raised memory to 2048 MB, bringing init near 4 seconds.
3. **Snapshotted:** turned on SnapStart for `checkout-api` and pointed API Gateway at the `live` alias.
4. **Pre-warmed:** gave `seat-search` scheduled provisioned concurrency for the morning rush.
5. **Verified:** watched p99 latency in CloudWatch for a week.

Checkout p99 at 6 AM dropped from about 6.9 seconds to under 900 ms, and abandoned checkouts in the rush fell from 1,100 a week to about 40. The extra cost of the morning provisioned concurrency was a small fraction of the bookings it saved.

> 💡 **Cold starts are a tail latency problem**
> 
> Esha never made the average faster; it was already fine. The work was all about the slowest few percent of requests, which is exactly where users quit. Measure the tail, fix the init, then pay for warmth only where a person is waiting.

---

## 8. Common Myths

**✅ Pros**

- Reality: for steady traffic, cold starts are usually a small share of requests; bursts and quiet functions feel them most.
- Reality: a scheduled ping keeps roughly one environment warm, not the 50 you need in a burst.
- Reality: since 2019, Lambda sets up VPC network interfaces ahead of time, so VPC access no longer adds seconds to each cold start.
- Reality: Java can start fast with SnapStart and a trimmed init.

**❌ Cons**

- Myth: every Lambda request is slow because of cold starts.
- Myth: pinging the function every 5 minutes solves cold starts.
- Myth: putting a function in a VPC adds 10 seconds to every cold start.
- Myth: Java on Lambda is always too slow for APIs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Watching only average latency | Cold starts stay invisible | Track p99 and count Init Duration lines |
| Creating SDK clients inside the handler | Every request pays setup cost | Create them once at module level |
| Provisioned concurrency on $LATEST | Not allowed; it needs a version or alias | Use an alias such as live |
| Leaving provisioned concurrency on all day | You pay for idle warm environments | Schedule it around real peaks |
| Opening connections during SnapStart init | Restored copies share stale state | Reconnect in an after restore hook |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What causes a Lambda cold start? | New environment, code download, runtime start, init code; first call, scale out, idle |
| How do you measure cold starts? | Init Duration in REPORT lines, Logs Insights, p99 latency |
| SnapStart vs provisioned concurrency? | Snapshot restore on published versions vs always warm environments you pay for |
| Why does more memory help? | CPU scales with memory, so init runs faster |
| When should you ignore cold starts? | Asynchronous work such as queues and batch jobs where nobody waits |

#### A weak answer and a strong one

> Cold starts happen when Lambda is not used for a while. You can fix them with provisioned concurrency.

> A cold start is the time to create a new execution environment and run init before the handler. It happens on first calls, on scale out and after idle. I measure it with Init Duration in the REPORT lines and look at p99. I trim the init first, then use SnapStart for Java or Python, or scheduled provisioned concurrency for known peaks, since the two cannot be combined on one version.

The strong answer covers cause, measurement and a layered fix, and shows awareness of cost and limits.

---

## 11. Try This Today

See cold starts yourself within the Lambda free tier in about 20 minutes.

- **Create:** a Python function in the Lambda console with the default hello world code.
- **Invoke:** it twice with the Test button and open its log group in CloudWatch. The first REPORT line has Init Duration; the second does not.
- **Force a cold start:** change an environment variable, which creates fresh environments, and invoke again.
- **Compare:** add `import boto3` and a client at module level, then check how Init Duration changes.
- **Clean up:** delete the function and its log group.

---

## 12. Key Takeaways

- A cold start is environment creation plus init, paid by the first request into a new environment.
- They happen on first calls, scale out, idle time and routine recycling.
- Measure them with Init Duration in REPORT lines and watch p99, not the average.
- Shrink the init first, then use SnapStart or provisioned concurrency where a person is waiting.
- SnapStart and provisioned concurrency cannot be used on the same function version.
- Next up is **Multi-Region**, which looks at running workloads across more than one AWS Region for lower latency and better resilience.
