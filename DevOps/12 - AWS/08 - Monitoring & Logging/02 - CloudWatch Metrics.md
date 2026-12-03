# CloudWatch Metrics

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudwatch-metrics

Yuvan worked on the platform team of a quick commerce startup in Bengaluru that promised groceries in 10 minutes. During a Diwali weekend sale the checkout service handled about 1,400 requests per second across 20 containers. The CloudWatch dashboard looked calm all evening: average response time of the load balancer sat at 180 milliseconds, well under the 500 millisecond target.

The next morning the business team shared a different picture. Around 3% of checkouts had taken more than 8 seconds, and many of those customers had simply closed the app. Finance estimated ₹11 lakh of abandoned carts in one evening. Yuvan went back to the same graph, changed one dropdown from *Average* to *p99*, and saw a red line hovering near 9 seconds. The data had been there the whole time. Yuvan had just been asking it the wrong question.

![Map of this topic. A black header node labelled CloudWatch Metrics points to six parts. What a metric is: a name plus dimensions. Statistics: Average hides, p99 shows. Retention: 1 second to 15 months. Custom metrics: PutMetricData and EMF. Metric math: an error rate from counts. Interview questions: what they really ask.](../images/aws-cloudwatch-metrics/1796023301433-147592294.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CloudWatch Metric Is

> 💡 **In one line**
> 
> A CloudWatch metric is a time ordered series of data points, each with a timestamp, a value and a unit, uniquely identified by its namespace, metric name and set of dimensions.

The key word is **uniquely**. CloudWatch does not store "CPU". It stores "CPUUtilization in the AWS/EC2 namespace for InstanceId i-0a1b2c" as one metric, and the same name for another instance as a completely separate metric. Once you see metrics this way, both the console and the bill start to make sense.

![Anatomy of one metric from top to bottom. The namespace AWS/ApplicationELB contains the metric name TargetResponseTime. The dimension LoadBalancer equals app/checkout-alb/ and an ID, highlighted in yellow, picks out one load balancer. That metric is a stream of data points, each with a timestamp, a value and the unit Seconds. At the bottom, in black, a statistic over a period turns the data points into one number: p99 per 60 seconds.](../images/aws-cloudwatch-metrics/1796023302177-906210990.png)

*Namespace plus name plus dimensions identify a metric. A statistic over a period is what you actually see on a graph.*

---

## 2. Namespaces, Names, Dimensions and Units

| Part | What it is | Example |
|---|---|---|
| Namespace | A container that keeps metrics from different sources apart | AWS/EC2, AWS/RDS, AWS/ApplicationELB, CWAgent, Checkout |
| Metric name | What is measured | CPUUtilization, DatabaseConnections, TargetResponseTime |
| Dimension | A name and value pair that says which thing was measured; up to 30 per metric | InstanceId=i-0a1b2c, DBInstanceIdentifier=orders-db |
| Unit | What the value means | Percent, Count, Seconds, Bytes, Milliseconds |
| Data point | One timestamped value | 2026-11-14T14:01:00Z, 0.21 Seconds |

AWS namespaces always start with `AWS/`. Your own namespaces can be any name that does not start with `AWS/`. Dimensions are part of the identity, so a metric published with `Service=checkout` cannot be found by searching with `Service=checkout,Env=prod`. You must query with the exact set you published.

> **Note**
> 
> You cannot delete a metric. A metric that receives no new data simply ages out after 15 months. So a typo in a namespace stays visible in the console for a long time; choose names carefully.

---

## 3. Statistics and Periods: Where Averages Lie

A graph never shows raw data points. It shows a **statistic** computed over a **period**, such as the average of all values in each 60 second window. Picking the wrong statistic was exactly Yuvan's mistake.

| Statistic | What it answers | Use it for |
|---|---|---|
| Average | Typical value in the period | CPU across a fleet, rough trends |
| Maximum / Minimum | The worst or best single value | Memory or disk saturation, free storage |
| Sum | Total in the period | Request counts, errors, bytes |
| SampleCount | How many data points arrived | Checking that data is flowing at all |
| p50, p90, p99 | The value below which that percent of samples fall | Latency, the experience of your slowest users |
| tm99 (trimmed mean) | Average after dropping the top 1% of samples | Latency without one freak outlier |

If 97 requests take 0.1 seconds and 3 take 9 seconds, the average is about 0.37 seconds, which looks healthy. The p99 is 9 seconds, which is the truth for those 3 customers. Latency should almost always be watched as a percentile, and counts should almost always be summed.

> Average tells you about your servers. Percentiles tell you about your customers.

---

## 4. Resolution and Retention

AWS services publish most metrics at 1 minute (and EC2 basic monitoring at 5 minutes). Custom metrics can be **standard resolution** (1 minute) or **high resolution** (down to 1 second), which costs more for alarms. CloudWatch keeps fine data for a short time and rolls it up as it ages.

| Data point interval | Kept for | After that |
|---|---|---|
| Under 60 seconds (high resolution) | 3 hours | Available as 1 minute data |
| 60 seconds | 15 days | Available as 5 minute data |
| 300 seconds | 63 days | Available as 1 hour data |
| 3600 seconds | 455 days (15 months) | Expires |

This explains a common confusion. If you look at a graph from last month and try to set the period to 1 minute, the console quietly shows 5 minute data, because the 1 minute points are gone.

---

## 5. Reading Metrics With get-metric-data

`get-metric-statistics` from the previous topic reads one metric at a time. `get-metric-data` is the modern call: it reads up to 500 metrics and math expressions in one request and supports percentiles cleanly. You describe what you want in a JSON file.

```json
[
  {
    "Id": "p99",
    "MetricStat": {
      "Metric": {
        "Namespace": "AWS/ApplicationELB",
        "MetricName": "TargetResponseTime",
        "Dimensions": [
          {
            "Name": "LoadBalancer",
            "Value": "app/checkout-alb/50dc6c495c0c9188"
          }
        ]
      },
      "Period": 300,
      "Stat": "p99"
    }
  },
  {
    "Id": "avg",
    "MetricStat": {
      "Metric": {
        "Namespace": "AWS/ApplicationELB",
        "MetricName": "TargetResponseTime",
        "Dimensions": [
          {
            "Name": "LoadBalancer",
            "Value": "app/checkout-alb/50dc6c495c0c9188"
          }
        ]
      },
      "Period": 300,
      "Stat": "Average"
    }
  }
]
```

*Saved as latency.json. The ALB dimension value is the part of its ARN after loadbalancer/.*

```bash
aws cloudwatch get-metric-data \
  --metric-data-queries file://latency.json \
  --start-time 2026-11-14T14:00:00Z --end-time 2026-11-14T14:15:00Z
```

*14:00 UTC is 7:30 PM IST, the peak of the sale.*

Output from Yuvan's account; your values will differ. Results come newest first by default.

```plaintext
{
    "MetricDataResults": [
        {
            "Id": "p99",
            "Label": "TargetResponseTime",
            "Timestamps": [
                "2026-11-14T14:10:00+00:00",
                "2026-11-14T14:05:00+00:00",
                "2026-11-14T14:00:00+00:00"
            ],
            "Values": [
                8.91,
                9.12,
                7.46
            ],
            "StatusCode": "Complete"
        },
        {
            "Id": "avg",
            "Label": "TargetResponseTime",
            "Timestamps": [
                "2026-11-14T14:10:00+00:00",
                "2026-11-14T14:05:00+00:00",
                "2026-11-14T14:00:00+00:00"
            ],
            "Values": [
                0.18,
                0.19,
                0.17
            ],
            "StatusCode": "Complete"
        }
    ],
    "Messages": []
}
```

Same metric, same period, two statistics. An average of 0.18 seconds next to a p99 of almost 9 seconds is the whole Diwali incident in one output.

---

## 6. Publishing Custom Metrics

AWS metrics describe infrastructure. To see the business, such as orders placed or payment failures, your application publishes **custom metrics**. The quickest way to try one is the CLI.

```bash
aws cloudwatch put-metric-data \
  --namespace Checkout \
  --metric-name OrdersPlaced \
  --dimensions Service=checkout,Env=prod \
  --value 1 --unit Count
```

*Add `--storage-resolution 1` to make it a high resolution metric.*

In real code you batch values instead of calling the API once per order. Here is the same idea in Python with boto3.

```python
import boto3

cloudwatch = boto3.client("cloudwatch", region_name="ap-south-1")


def publish_orders(count, payment_failures):
    cloudwatch.put_metric_data(
        Namespace="Checkout",
        MetricData=[
            {
                "MetricName": "OrdersPlaced",
                "Dimensions": [{"Name": "Service", "Value": "checkout"}],
                "Value": count,
                "Unit": "Count",
            },
            {
                "MetricName": "PaymentFailures",
                "Dimensions": [{"Name": "Service", "Value": "checkout"}],
                "Value": payment_failures,
                "Unit": "Count",
            },
        ],
    )
```

*Called once every 60 seconds by a background thread with the counts from that minute.*

For Lambda and containers, the **embedded metric format** (EMF) is often better. You print one structured JSON line to the log, and CloudWatch Logs extracts the metric for you with no extra API call.

```json
{
  "_aws": {
    "Timestamp": 1794664860000,
    "CloudWatchMetrics": [
      {
        "Namespace": "Checkout",
        "Dimensions": [["Service"]],
        "Metrics": [
          {
            "Name": "CheckoutLatency",
            "Unit": "Milliseconds"
          }
        ]
      }
    ]
  },
  "Service": "checkout",
  "CheckoutLatency": 182,
  "orderId": "ORD-88213"
}
```

*orderId is not a dimension, so it stays searchable in the log without creating a new metric.*

> 💡 **Watch the dimensions**
> 
> Every unique combination of dimension values is a separate custom metric, and each one is billed. Putting a user ID or order ID into a dimension can turn 3 metrics into 3 lakh metrics overnight. Keep IDs in logs, not in dimensions.

---

## 7. Metric Math: Error Rate From Two Counts

The ALB publishes `HTTPCode_Target_5XX_Count` and `RequestCount` but no error rate. **Metric math** builds one from them, and you can graph it or put an alarm on it.

![Flow from raw counts to an alert, in two rows. Top row: the ALB publishes counts, RequestCount and the 5XX count. Two inputs read them as Sum per 60 seconds. An expression, highlighted in yellow, computes 100 times errors divided by requests. Second row: the error rate graph appears on the dashboard, and an alarm above 1 percent, shown in black, pages the on call engineer.](../images/aws-cloudwatch-metrics/1796023302917-209453340.png)

*Two raw counts from the ALB become one number people can act on.*

```json
[
  {
    "Id": "errors",
    "MetricStat": {
      "Metric": {
        "Namespace": "AWS/ApplicationELB",
        "MetricName": "HTTPCode_Target_5XX_Count",
        "Dimensions": [{"Name": "LoadBalancer", "Value": "app/checkout-alb/50dc6c495c0c9188"}]
      },
      "Period": 60,
      "Stat": "Sum"
    },
    "ReturnData": false
  },
  {
    "Id": "requests",
    "MetricStat": {
      "Metric": {
        "Namespace": "AWS/ApplicationELB",
        "MetricName": "RequestCount",
        "Dimensions": [{"Name": "LoadBalancer", "Value": "app/checkout-alb/50dc6c495c0c9188"}]
      },
      "Period": 60,
      "Stat": "Sum"
    },
    "ReturnData": false
  },
  {
    "Id": "errorRate",
    "Expression": "100 * FILL(errors, 0) / requests",
    "Label": "Checkout 5XX error rate (%)"
  }
]
```

*Both counts use Sum. FILL(errors, 0) treats minutes with no 5XX data point as zero errors.*

- **ReturnData: false:** the raw counts are inputs only; just the error rate comes back.
- **FILL:** the ALB sends no 5XX data point in a minute with zero errors, so without FILL the rate would show gaps instead of 0%.
- **Other functions:** `SEARCH()` to match many metrics by pattern, `ANOMALY_DETECTION_BAND()` for a learned normal range, and Metrics Insights for SQL style queries across a fleet.

---

## 8. Yuvan's Next Sale, Measured Properly

Before the next sale, Yuvan rebuilt the checkout dashboard around questions instead of default graphs.

1. **Latency:** switch `TargetResponseTime` from Average to p50, p90 and p99 on the same graph.
2. **Errors:** add the metric math error rate instead of raw 5XX counts.
3. **Business:** publish `OrdersPlaced` and `PaymentFailures` every minute from the service.
4. **Dimensions:** keep only `Service` and `Env`; move order IDs into EMF log fields.
5. **Alarms:** alarm when p99 stays above 2 seconds for 3 minutes or the error rate passes 1%.

At 8:05 PM on sale night the p99 alarm fired at 2.4 seconds. The orders graph was still climbing, so it was not a total outage. The dashboard showed the slow requests came from one container talking to a payment gateway that had started timing out. Yuvan cut that gateway's timeout and switched to the backup gateway. p99 dropped to 600 milliseconds within 6 minutes, and abandoned carts that night were a tenth of Diwali's.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Average is fine for CPU but hides slow users; use percentiles for latency.
- Reality: every unique dimension combination is a separate, billed metric.
- Reality: old data is rolled up, so last month's graph cannot show 1 minute detail.
- Reality: metric math gives ratios like error rate without publishing anything new.

**❌ Cons**

- Myth: the Average statistic is good enough for every metric.
- Myth: dimensions are free labels you can add as many of as you like.
- Myth: CloudWatch keeps every data point forever at full detail.
- Myth: you must publish an error rate metric yourself to alarm on it.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Average on latency | Slow customers vanish into the mean | Graph and alarm on p90 or p99 |
| User or order ID as a dimension | Thousands of metrics and a big bill | Keep IDs in logs or EMF fields |
| Querying with a subset of dimensions | Metric "not found" though it exists | Query with the exact dimension set published |
| Average on count metrics | Error counts look tiny and meaningless | Use Sum for counts |
| One API call per event | Throttling and high API cost | Batch values, or use EMF in logs |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What identifies a CloudWatch metric? | Namespace, metric name and the full set of dimensions |
| Why use p99 instead of Average? | Averages hide the tail; p99 shows the slowest 1% of real users |
| How long are metrics kept? | 3 hours, 15 days, 63 days, 15 months by resolution; no manual delete |
| How do you publish a custom metric? | PutMetricData or EMF log lines, sensible dimensions, batching |
| How do you alarm on an error rate? | Metric math over 5XX Sum and RequestCount Sum, with FILL for gaps |

#### A weak answer and a strong one

> I use CloudWatch metrics to check CPU and response time, and I look at the average to see if things are fine.

> A metric is identified by namespace, name and dimensions, and I pick the statistic by the question: Sum for counts, Maximum for saturation and p99 for latency. I publish business metrics like orders per minute with EMF so IDs stay in logs, not dimensions. For errors I use metric math, 100 times 5XX Sum over RequestCount, and alarm on that ratio.

The strong answer shows that the candidate chooses statistics on purpose and knows where cost and accuracy go wrong.

---

## 11. Try This Today

This fits easily in the free tier, which includes 10 custom metrics. Budget 20 minutes.

- **Publish:** run the `put-metric-data` command from section 6 five times with values 1 to 5, a few seconds apart.
- **Find it:** run `aws cloudwatch list-metrics --namespace Checkout` and note the exact dimensions.
- **Compare statistics:** in the console graph `OrdersPlaced` with Sum, Average and SampleCount and explain each number.
- **Try math:** add an expression such as `m1 * 100` and see how the console names it.
- **Remember:** the test metric cannot be deleted; it simply expires, and it stays free inside the 10 metric allowance.

---

## 12. Key Takeaways

- A metric is namespace plus name plus the full set of dimensions; change any one and it is a different metric.
- Graphs show a statistic over a period: Sum for counts, Maximum for saturation, percentiles for latency.
- Fine data is rolled up with age: 3 hours, 15 days, 63 days, then 15 months in total.
- Custom metrics come from PutMetricData or EMF log lines; keep IDs out of dimensions.
- Metric math turns raw counts into ratios like error rate without publishing anything new.
- Next up is **CloudWatch Logs**, which covers log groups, streams, retention, Logs Insights queries and metric filters.
