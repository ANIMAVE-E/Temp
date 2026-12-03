# Handle Traffic Spikes

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-handle-traffic-spikes

Samar was the SRE at an edtech startup in Noida whose free JEE rank predictor was its biggest source of sign ups. On a normal evening the API handled about 1,000 requests per second on six EC2 instances behind an Application Load Balancer, scaling on CPU.

The night the JEE Main answer key came out, a popular YouTuber shared the predictor link at 9:40 PM. Traffic went from 1,000 to 18,000 requests per second in four minutes. Auto Scaling did start new instances, but each one took about seven minutes to install packages and pass health checks. Meanwhile the mobile app retried every failed call after one second, which nearly tripled the load. For 35 minutes around 1.8 lakh students saw "Something went wrong", and screenshots of the error were all over social media by morning.

The next session's answer key was due in eight weeks, and the marketing team wanted a bigger launch. Samar had eight weeks to make the system bend instead of break.

![Map of this topic. A black header node, Handle Traffic Spikes, points to six parts. The scaling gap, why minutes matter. Absorb at the edge, CloudFront short caching. Scale faster, warm pools and better metrics. Shed and degrade, limits, backoff and feature flags. Buffer and protect, queues and Lambda limits. And interview questions, what they really ask.](../images/aws-handle-traffic-spikes/1796033972886-590426240.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Traffic Spike Really Is

> 💡 **In one line**
> 
> A traffic spike is a sudden jump in load that arrives faster than your system can add capacity, so handling it means absorbing, slowing, buffering or shedding load during the minutes before new capacity is ready.

Normal growth is easy: traffic rises over weeks and Auto Scaling keeps up. A spike is different because the problem is **time**, not total capacity. Samar's account could easily run 40 instances. It simply could not get them ready in under a minute.

| Kind of spike | Example | Main tool |
|---|---|---|
| Known date and time | Exam results, a sale, an IPL final | Scheduled scaling and pre warming |
| Repeating daily pattern | Evening peak at 9 PM | Predictive scaling |
| Sudden and unknown | Viral post, news mention | Edge caching, warm pools, throttling, queues |
| Self inflicted | Retry storm, bad cron job | Backoff with jitter, rate limits |

---

## 2. The Scaling Gap

Every reactive scale out passes through the same steps, and each one costs time. The gap between the spike starting and new capacity taking traffic is when users see errors.

![Timeline of a reactive scale out in two rows. First row, left to right: the spike starts with 18 times the traffic in 4 minutes, CloudWatch collects 1 minute data points, and the alarm fires after about 3 minutes. Second row: the Auto Scaling group launches new instances, the instances boot and warm up, which is the slow part and is highlighted, and finally they become healthy in the target group and take traffic.](../images/aws-handle-traffic-spikes/1796033973725-456717504.png)

*Every box adds minutes. Shrink the slow boxes, and cover the rest with other techniques.*

Target tracking alarms for one minute metrics usually need three breaching data points, so about three minutes pass before anything launches. Samar's user data then ran `dnf install` and pulled a 600 MB model file, which took most of the seven minutes. Shrinking that box gives the biggest win.

---

## 3. Absorb at the Edge

The cheapest request is one your servers never see. During the spike, about 60% of calls fetched the same answer key JSON for one exam shift. Samar made that response cacheable at CloudFront for 30 seconds.

```bash
curl -sI https://rank.examprep.in/api/answer-key/jee-main-2026-s1 | grep -iE "cache|age"
```

The response headers below come from a request a few seconds after the first one; your values will differ:

```plaintext
cache-control: public, max-age=0, s-maxage=30
x-cache: Hit from cloudfront
age: 12
```

- **s-maxage=30:** lets CloudFront keep the object for 30 seconds while browsers always revalidate.
- **x-cache: Hit from cloudfront:** means the edge answered and the origin did no work.
- **Origin Shield:** an optional extra caching layer in one Region so misses from many edge locations collapse into fewer origin requests.

Even 10 to 30 seconds of caching, often called micro caching, turns 18,000 identical requests per second into a handful per edge location.

---

## 4. Scale Faster

#### Bake the image, then keep instances warm

Samar moved everything from user data into a golden AMI built by a pipeline, cutting boot time to about 90 seconds. Then a **warm pool** kept pre initialised instances stopped and ready.

```bash
aws autoscaling put-warm-pool \
  --auto-scaling-group-name rank-api \
  --pool-state Stopped \
  --min-size 10 \
  --instance-reuse-policy ReuseOnScaleIn=true

aws autoscaling update-auto-scaling-group \
  --auto-scaling-group-name rank-api \
  --default-instance-warmup 60
```

*Stopped warm pool instances cost only their EBS volumes while they wait. Default instance warmup stops a just launched instance's metrics from confusing scaling decisions.*

#### Scale on the right signal

CPU lagged behind the real problem. Requests per instance is a direct measure of load, so Samar switched the policy.

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name rank-api \
  --policy-name req-per-target-10k \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration file://req-target.json
```

```json
{
  "TargetValue": 10000.0,
  "PredefinedMetricSpecification": {
    "PredefinedMetricType": "ALBRequestCountPerTarget",
    "ResourceLabel": "app/rank-alb/50dc6c495c0c9188/targetgroup/rank-tg/943f017f100becff"
  }
}
```

*req-target.json: aim for about 10,000 requests per minute per instance, roughly 170 per second. The resource label joins the ALB and target group IDs.*

The CLI confirms the policy and the CloudWatch alarms it created:

```plaintext
{
    "PolicyARN": "arn:aws:autoscaling:ap-south-1:123456789012:scalingPolicy:7f3c2a1e-5b6d-4c8e-9a0f-1d2e3f4a5b6c:autoScalingGroupName/rank-api:policyName/req-per-target-10k",
    "Alarms": [
        {
            "AlarmName": "TargetTracking-rank-api-AlarmHigh-0b9e8c4d-2a17-4f6e-8d3c-6e5f4a3b2c1d",
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:123456789012:alarm:TargetTracking-rank-api-AlarmHigh-0b9e8c4d-2a17-4f6e-8d3c-6e5f4a3b2c1d"
        },
        {
            "AlarmName": "TargetTracking-rank-api-AlarmLow-9c1d2e3f-4a5b-4c6d-8e7f-0a1b2c3d4e5f",
            "AlarmARN": "arn:aws:cloudwatch:ap-south-1:123456789012:alarm:TargetTracking-rank-api-AlarmLow-9c1d2e3f-4a5b-4c6d-8e7f-0a1b2c3d4e5f"
        }
    ]
}
```

For the 9 PM evening peak, **predictive scaling** learns from up to 14 days of history and launches capacity ahead of the daily pattern. For the known answer key time, a scheduled action raises the minimum an hour early.

---

## 5. Shed Load and Degrade Gracefully

Even with fast scaling there are a few bad minutes. The goal is that most users get a fast answer, and the rest get a quick, polite "try again" instead of a timeout.

- **Per client limits:** an AWS WAF rate based rule per IP and API Gateway or app level throttling return 429 quickly instead of letting one client hog capacity.
- **Feature flags:** AWS AppConfig flags let Samar switch off the heavy "compare with friends" feature in seconds without a deploy.
- **Fast failure:** a 503 with a `Retry-After` header in 5 ms is better than a 30 second timeout that holds a connection.

#### Fix the retry storm

The app's fixed one second retry turned every failure into more load. Retries must back off exponentially with random jitter so clients spread out.

```python
import random
import time


def call_with_backoff(send, attempts=5, base=0.2, cap=5.0):
    response = None
    for attempt in range(attempts):
        response = send()
        if response.status_code not in (429, 502, 503, 504):
            return response
        time.sleep(random.uniform(0, min(cap, base * 2 ** attempt)))
    return response
```

*Full jitter: each wait is a random time up to a cap that doubles per attempt. AWS SDKs already do this for AWS calls; your own app clients need it too.*

---

## 6. Buffer the Work and Protect the Database

Not every request needs an answer this second. The detailed PDF rank report could arrive a minute later. Samar put those requests on an SQS standard queue, which supports a nearly unlimited number of messages per second, and let a Lambda function work through them.

![How a spike is handled, top to bottom. The spike arrives with thousands of new users. CloudFront serves cached repeats. On a cache miss, WAF and throttling cap each client. Allowed requests reach a decision, can the work wait, such as reports, emails and exports. If yes, it goes to an SQS queue and is processed at a safe pace. If no, the warm app tier serves it now. If the app tier is still overloaded, the system degrades by switching off heavy features, shown in black.](../images/aws-handle-traffic-spikes/1796033974551-442299911.png)

*Each layer removes some load, so the database only sees what truly needs it.*

Lambda scales fast: each function can add up to 1,000 concurrent executions every 10 seconds, within the account's Regional concurrency limit, which starts at 1,000 by default. That speed can flatten a database. Reserved concurrency caps it:

```bash
aws lambda put-function-concurrency \
  --function-name rank-report-worker \
  --reserved-concurrent-executions 50
```

```plaintext
{
    "ReservedConcurrentExecutions": 50
}
```

With at most 50 workers, the database sees at most 50 connections from this function, and the queue simply grows and drains. RDS Proxy in front of Aurora pools the app tier's connections the same way.

---

## 7. Quotas and Load Tests

A spike often hits a limit nobody remembered. Check them before the event:

```bash
aws service-quotas get-service-quota \
  --service-code ec2 \
  --quota-code L-1216C47A \
  --query 'Quota.[QuotaName,Value]' \
  --output text
```

```plaintext
Running On-Demand Standard (A, C, D, H, I, M, R, T, Z) instances	256.0
```

The value is in vCPUs, not instances. 40 c6i.xlarge instances need 160 vCPUs, plus the warm pool when it launches. Samar also requested a higher Lambda concurrency limit and, for the known event, reserved ALB capacity with load balancer capacity unit reservation so the load balancer did not need to scale up during the first burst.

| Limit | Where to check | Why it bites in a spike |
|---|---|---|
| EC2 On Demand vCPUs | Service Quotas, code L-1216C47A | Scale out stops silently at the cap |
| Lambda concurrent executions | Service Quotas, Lambda | Extra invocations are throttled |
| Database max_connections | DB parameter group | New connections are refused |
| API Gateway account throttle | Service Quotas, API Gateway | Clients get 429 across all APIs |

Finally, Samar ran a load test that jumped from 1,000 to 25,000 requests per second in two minutes, three weeks before the date, using the Distributed Load Testing on AWS solution. It found that the Aurora reader needed a bigger instance class, while there was still time to change it.

---

## 8. Samar's Answer Key Night, Replayed

1. **4 PM:** confirm quotas, warm pool at 10, ALB capacity reservation active.
2. **8:30 PM:** scheduled action raises the group minimum from 6 to 16.
3. **9:00 PM:** answer key published; CloudFront hit ratio climbs to 91%.
4. **9:06 PM:** traffic reaches 26,000 requests per second at the edge and about 7,000 at the origin; warm pool instances join in under a minute.
5. **9:10 PM:** report queue backlog peaks at 40,000 messages and drains by 9:32 PM.
6. **Midnight:** the group scales back in and instances return to the warm pool.

Error rate stayed under 0.3% all night, mostly polite 429s to a few aggressive scripts. Samar watched the dashboard instead of the error tracker.

> 💡 **What changed**
> 
> The system did not get infinitely fast at scaling. Samar made the scaling gap smaller with warm pools and a better metric, and covered what remained with caching, limits, backoff and a queue.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: reactive scaling takes minutes, so the first burst needs other defences.
- Reality: retries without jitter can create a spike all by themselves.
- Reality: a 429 or 503 in milliseconds protects the users who are being served.
- Reality: quotas and connection limits cap you long before your budget does.

**❌ Cons**

- Myth: Auto Scaling means spikes are handled automatically.
- Myth: more retries always make the app more reliable.
- Myth: rejecting any request is a failure.
- Myth: the cloud is unlimited, so capacity is never the problem.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Installing software in user data | Instances take many minutes to serve | Bake a golden AMI and use a warm pool |
| Scaling only on CPU | Scaling starts late for I/O bound apps | Use ALBRequestCountPerTarget or queue backlog |
| Fixed one second retries | Clients hammer the API in sync | Exponential backoff with jitter |
| Unlimited Lambda concurrency on a DB writer | Database connections run out | Reserved concurrency plus RDS Proxy |
| No load test before a known event | Users find the limits | Test a realistic ramp weeks ahead |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Your site gets 20x traffic in 5 minutes. What happens and what do you do? | Scaling gap, edge cache, throttling, warm pools, queue, degrade |
| Why can Auto Scaling not save you from a sudden spike alone? | Metric delay, alarm periods, boot and warm up time |
| What is a retry storm and how do you prevent it? | Synced retries multiply load; exponential backoff with jitter |
| How do you stop Lambda from overwhelming a database? | Reserved concurrency, SQS buffering, RDS Proxy |
| How do you prepare for a known event? | Scheduled scaling, quotas, load tests, capacity reservations |

#### A weak answer and a strong one

> I would set up Auto Scaling with a lower CPU target so more servers come up when traffic increases.

> Reactive scaling takes minutes, so I plan for that gap. Cacheable responses go through CloudFront with short s-maxage values. I scale on requests per target with a golden AMI and a warm pool, and add scheduled scaling for known events. Per client limits return fast 429s, clients use exponential backoff with jitter, and work that can wait goes to SQS with Lambda reserved concurrency protecting the database. Before a big event I check quotas and run a load test with a realistic ramp.

---

## 11. Try This Today

Feel the scaling gap yourself in about 40 minutes on free tier eligible t3.micro instances or free credits.

- **Build:** an Auto Scaling group of t3.micro instances behind an ALB with a target tracking policy on ALBRequestCountPerTarget.
- **Measure:** how long a new instance takes from launch to healthy in the target group, using the Activity tab and target group health.
- **Add a warm pool:** with `aws autoscaling put-warm-pool` and measure again.
- **Write down:** both times, then delete the group, the warm pool and the ALB so nothing keeps running.

---

## 12. Key Takeaways

- A spike is a timing problem: load arrives faster than new capacity is ready.
- Shrink the scaling gap with golden AMIs, warm pools and a direct metric like requests per target.
- Cover the remaining gap with edge caching, per client limits, fast failures and feature flags.
- Retries need exponential backoff with jitter, or they become the spike.
- Queue work that can wait and cap consumers so the database survives.
- Next up is **Disaster Recovery Planning**, which covers how to keep the business running when a whole Region or system fails, not just when traffic jumps.
