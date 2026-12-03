# Metrics & Dashboards

*Google Cloud › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-metrics-dashboards

Mira was a site reliability engineer at a digital lending startup in Hyderabad. The main service, `loan-api`, ran on Cloud Run and handled about 1.2 lakh loan applications on a busy day. The team had 23 dashboards in Cloud Monitoring. Most were made in a hurry during old incidents, and nobody was sure which ones still meant anything.

On the first evening of a festive cashback campaign, support tickets started arriving: the app was stuck on the loan offer screen. Mira opened the main dashboard. Average latency: 210 ms. Request count: normal. Everything was green. It took 35 minutes to discover that 3% of requests were taking over 4 seconds because a credit bureau call was timing out. The average had hidden it completely. The dashboard was not lying; it was answering the wrong question.

![Map of this topic. A black header node reads Metrics and Dashboards and points to six parts in a dashed box, laid out in two rows. Top row: anatomy of a metric, type, resource and labels, in yellow; aligners and reducers, how lines are made, in yellow; and PromQL queries in Metrics Explorer. Bottom row: custom metrics, your own numbers; dashboards as code with JSON, Git and Terraform; and interview questions, what they ask, in grey.](../images/gcp-metrics-dashboards/1796027051077-799920311.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Metrics and Dashboards Are

> 💡 **In one line**
> 
> A metric is a named stream of numbers about one resource over time, and a dashboard is a saved set of charts that turns chosen metrics into answers your team can read in seconds.

In Cloud Monitoring, every chart starts from **time series**. Cloud Run alone writes a separate series for each revision, region and response code. A chart never shows raw series directly. It first combines them in a way you choose, and that choice decides whether the chart tells the truth.

That is why this topic is really about two skills: reading what a metric actually measures, and building charts that show the right view of it. Dashboards are only the final step.

---

## 2. The Anatomy of a Metric

Every time series in Cloud Monitoring has the same parts. Open any metric in Metrics Explorer and you will see them.

| Part | Example for Cloud Run requests | What it tells you |
|---|---|---|
| Metric type | run.googleapis.com/request_count | What is being measured |
| Monitored resource | cloud_run_revision with service_name, revision_name, location | Which thing it belongs to |
| Metric labels | response_code, response_code_class | Extra dimensions you can split by |
| Metric kind | DELTA | GAUGE is a reading now, DELTA is change in an interval, CUMULATIVE keeps growing |
| Value type | INT64 | Also BOOL, DOUBLE, STRING or DISTRIBUTION |

The metric kind matters more than beginners expect. CPU utilisation is a **GAUGE**: each point is a reading at that moment. Request count is a **DELTA**: each point is how many requests arrived in that interval. A Prometheus counter is **CUMULATIVE**: it only goes up, so you need a rate to make sense of it.

Latency metrics such as `run.googleapis.com/request_latencies` are **DISTRIBUTION** values. Each point is a histogram of many requests, not one number. That is what lets you ask for p50, p95 or p99 instead of a misleading average.

---

## 3. Aligners and Reducers: How a Line Is Made

Every chart goes through two steps. First each series is aligned into regular time buckets. Then many series are reduced into fewer lines.

![Aggregation pipeline from top to bottom. Raw points from 40 instances and many series go into align each series, ALIGN_DELTA per 60 seconds, in yellow. Then reduce across series with REDUCE_PERCENTILE_99, in yellow. Then group by service_name. The result, shown in black, is one line per service, the p99 latency on the chart.](../images/gcp-metrics-dashboards/1796027052319-765197492.png)

*Aligning works on each series alone. Reducing combines series. Group by decides what survives as separate lines.*

- **Alignment period:** the bucket size, such as 60 seconds. Shorter shows more detail and more noise.
- **Per series aligner:** how points inside a bucket become one value: `ALIGN_MEAN` for gauges, `ALIGN_RATE` for per second rates, `ALIGN_DELTA` to keep a distribution, `ALIGN_PERCENTILE_99` for a percentile per series.
- **Cross series reducer:** how series combine: `REDUCE_SUM` for totals, `REDUCE_MEAN`, `REDUCE_MAX`, `REDUCE_PERCENTILE_99`.
- **Group by:** which labels stay separate, for example one line per `response_code_class`.

Mira's old chart used `ALIGN_MEAN` then `REDUCE_MEAN` on latency. An average of averages smooths away the slow 3%. The fix keeps the full distribution with `ALIGN_DELTA` and then takes the 99th percentile across all instances with `REDUCE_PERCENTILE_99`.

> 💡 **Pick the aggregation from the question**
> 
> Ask what decision the chart supports. "Are users waiting?" needs a high percentile. "How much traffic?" needs a sum of rates. "Is any VM about to fill its disk?" needs a max, never a mean. The same metric can answer all three if you choose the reducer on purpose.

---

## 4. Querying With Metrics Explorer and PromQL

Metrics Explorer is the scratchpad for building charts. You can use the point and click builder, or write **PromQL**, which Google now recommends for code based queries in Cloud Monitoring. Google Cloud metric names map into PromQL by replacing the first slash with a colon and the dots and other slashes with underscores.

```plaintext
histogram_quantile(0.99,
  sum by (le) (
    rate(run_googleapis_com:request_latencies_bucket{monitored_resource="cloud_run_revision", service_name="loan-api"}[5m])
  )
)
```

*p99 latency of loan-api in milliseconds. A distribution metric shows up in PromQL as _bucket, _sum and _count series.*

```plaintext
sum(rate(run_googleapis_com:request_count{monitored_resource="cloud_run_revision", service_name="loan-api", response_code_class="5xx"}[5m]))
/
sum(rate(run_googleapis_com:request_count{monitored_resource="cloud_run_revision", service_name="loan-api"}[5m]))
```

*Share of requests failing with a 5xx code. Multiply by 100 for a percentage.*

> **Note**
> 
> Metrics from Google Cloud Managed Service for Prometheus and from the Ops Agent appear in the same place, so one PromQL chart can mix Cloud Run, GKE and VM data.

---

## 5. Custom Metrics: Your Own Numbers

Some of the most useful numbers are business ones that no Google service knows about, like how many loan applications are waiting for video KYC. You can write them as custom metrics under `custom.googleapis.com/`. This Python example uses the `google-cloud-monitoring` library.

```python
import time

from google.cloud import monitoring_v3

PROJECT_ID = "loans-prod"

client = monitoring_v3.MetricServiceClient()

series = monitoring_v3.TimeSeries()
series.metric.type = "custom.googleapis.com/loans/pending_kyc"
series.metric.labels["queue"] = "video_kyc"
series.resource.type = "global"
series.resource.labels["project_id"] = PROJECT_ID

now = time.time()
seconds = int(now)
nanos = int((now - seconds) * 10**9)
interval = monitoring_v3.TimeInterval({"end_time": {"seconds": seconds, "nanos": nanos}})
point = monitoring_v3.Point({"interval": interval, "value": {"int64_value": 42}})
series.points = [point]

client.create_time_series(name=f"projects/{PROJECT_ID}", time_series=[series])
print("wrote 1 point")
```

*write_metric.py writes one GAUGE point. The metric descriptor is created automatically on the first write.*

Two rules keep custom metrics cheap and useful. Write to the same series at most about once every 5 seconds, and keep label values to a small fixed set. A label like `queue` with 4 values is fine. A label like `user_id` creates a new series per user, and you pay for every one of them.

---

## 6. Dashboards as Code

Cloud Monitoring ships ready made dashboards for most services, such as Cloud Run, Cloud SQL and Compute Engine. They are a good starting point. For your own service, build a custom dashboard and keep its JSON in Git. Here is the golden signals dashboard Mira wrote for `loan-api`.

```json
{
  "displayName": "loan-api golden signals",
  "mosaicLayout": {
    "columns": 48,
    "tiles": [
      {
        "xPos": 0, "yPos": 0, "width": 24, "height": 16,
        "widget": {
          "title": "p99 latency (ms)",
          "xyChart": {
            "dataSets": [{
              "plotType": "LINE",
              "timeSeriesQuery": {
                "timeSeriesFilter": {
                  "filter": "metric.type=\"run.googleapis.com/request_latencies\" resource.type=\"cloud_run_revision\" resource.label.\"service_name\"=\"loan-api\"",
                  "aggregation": {
                    "alignmentPeriod": "60s",
                    "perSeriesAligner": "ALIGN_DELTA",
                    "crossSeriesReducer": "REDUCE_PERCENTILE_99",
                    "groupByFields": ["resource.label.\"service_name\""]
                  }
                }
              }
            }]
          }
        }
      },
      {
        "xPos": 24, "yPos": 0, "width": 24, "height": 16,
        "widget": {
          "title": "Requests per second by response class",
          "xyChart": {
            "dataSets": [{
              "plotType": "STACKED_AREA",
              "timeSeriesQuery": {
                "timeSeriesFilter": {
                  "filter": "metric.type=\"run.googleapis.com/request_count\" resource.type=\"cloud_run_revision\" resource.label.\"service_name\"=\"loan-api\"",
                  "aggregation": {
                    "alignmentPeriod": "60s",
                    "perSeriesAligner": "ALIGN_RATE",
                    "crossSeriesReducer": "REDUCE_SUM",
                    "groupByFields": ["metric.label.\"response_code_class\""]
                  }
                }
              }
            }]
          }
        }
      }
    ]
  }
}
```

*dashboards/loan-api.json. The mosaic grid is 48 columns wide, so two tiles of width 24 sit side by side.*

```bash
gcloud monitoring dashboards create --config-from-file=dashboards/loan-api.json
gcloud monitoring dashboards list --format="table(displayName,name)"
```

In a real project the list looks something like this; your project number and IDs will differ.

```plaintext
DISPLAY_NAME              NAME
loan-api golden signals   projects/482915736104/dashboards/3f1c9a7e-52d4-4b8e-9f0a-6c2d81e4b7a9
```

To bring an existing console dashboard into Git, run `gcloud monitoring dashboards describe DASHBOARD_ID --format=json` and save the output. Teams on Terraform apply the same file with the `google_monitoring_dashboard` resource.

```hcl
resource "google_monitoring_dashboard" "loan_api" {
  project        = "loans-prod"
  dashboard_json = file("${path.module}/dashboards/loan-api.json")
}
```

![Dashboards as code in two rows. Top row: build in the console and try charts by hand, export JSON with dashboards describe, then commit to Git in a dashboards folder, in yellow. Bottom row: review in a pull request where a teammate checks the queries, apply with gcloud or Terraform, in yellow, and get the same dashboard in every project, in black.](../images/gcp-metrics-dashboards/1796027052903-716783728.png)

*Click to explore, then export and keep the dashboard in Git so it is reviewed and repeatable.*

---

## 7. Mira's Campaign, Replayed Properly

After the campaign, Mira deleted 17 of the 23 dashboards and rebuilt the important one around the four golden signals.

| Golden signal | Cloud Run metric | Aggregation that tells the truth |
|---|---|---|
| Latency | run.googleapis.com/request_latencies | ALIGN_DELTA then REDUCE_PERCENTILE_99 |
| Traffic | run.googleapis.com/request_count | ALIGN_RATE then REDUCE_SUM |
| Errors | request_count where response_code_class is 5xx | Rate of 5xx divided by rate of all requests |
| Saturation | run.googleapis.com/container/instance_count | REDUCE_SUM, compared with max instances |

1. **Agree the questions:** are users waiting, how much traffic, how many errors, how close to the limit.
2. **Build in Metrics Explorer:** one chart per question, checking each aggregation against a known slow period.
3. **Save and export:** create the dashboard, then export the JSON with `describe`.
4. **Commit and review:** put the JSON in the service repo so a teammate reviews every change.
5. **Link it:** add the dashboard URL to each alerting policy's documentation.

At the next campaign, a new revision made one database query slow. The p99 tile jumped from 380 ms to 2.9 s within two minutes while the average barely moved. Mira saw the jump line up with the deploy time, rolled back the revision and had p99 normal again in 6 minutes, before a single support ticket arrived.

---

## 8. Common Myths

**✅ Pros**

- Reality: averages hide the slow tail; use p95 or p99 for latency.
- Reality: five focused dashboards beat 23 that nobody trusts.
- Reality: dashboard JSON belongs in Git like any other config.
- Reality: high cardinality labels multiply series and cost.

**❌ Cons**

- Myth: average latency is good enough to judge user experience.
- Myth: more dashboards means better visibility.
- Myth: dashboards are clicked together once and never reviewed.
- Myth: adding more labels to a custom metric is free.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mean of latency | Slow requests vanish into the average | Keep the distribution and reduce to p99 |
| Summing a CUMULATIVE metric raw | Line climbs forever and means nothing | Use ALIGN_RATE or rate() first |
| Mean across VMs for disk | One full disk hides behind healthy ones | Use REDUCE_MAX or group by instance |
| user_id as a metric label | Millions of series and a big bill | Keep labels to a few fixed values |
| Dashboards only in the console | Edits are lost and nobody reviews them | Export JSON and keep it in Git |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| GAUGE vs DELTA vs CUMULATIVE? | Reading now, change per interval, ever growing total |
| Aligner vs reducer? | Aligner works per series in time buckets; reducer combines series |
| How do you chart p99 latency? | Distribution metric, ALIGN_DELTA, REDUCE_PERCENTILE_99 or histogram_quantile |
| What is metric cardinality? | Number of unique label combinations; drives cost and query speed |
| How do you manage dashboards? | JSON in Git, gcloud dashboards create or Terraform, reviewed in PRs |

#### A weak answer and a strong one

> I make dashboards in Cloud Monitoring with charts for CPU and latency so we can see if something is wrong.

> I build one dashboard per service around the golden signals. Latency comes from the distribution metric reduced to p99, because averages hid a 4 second tail for us once. Errors are 5xx rate divided by total rate. The dashboard JSON lives in the service repo and is applied with Terraform, and every alert links to it.

The strong answer explains why the aggregation matters, shows a real lesson learned and treats dashboards as reviewed code.

---

## 11. Try This Today

This fits in the Google Cloud free tier.

- **Deploy:** the sample `us-docker.pkg.dev/cloudrun/container/hello` image to Cloud Run and send it some traffic with a loop of `curl` calls.
- **Explore:** open Metrics Explorer, pick `request_latencies`, and compare the mean with the 99th percentile.
- **Query:** switch to PromQL and run the p99 query from section 4 with your service name.
- **Save:** create the dashboard JSON from section 6 with `gcloud monitoring dashboards create`, then export it with `describe` and compare.

---

## 12. Key Takeaways

- Every metric has a type, a monitored resource, labels, a kind and a value type.
- Charts align each series in time buckets, then reduce series into fewer lines.
- Use percentiles from distribution metrics for latency; averages hide the slow tail.
- Custom metrics are powerful, but keep label values few and writes no faster than every 5 seconds.
- Keep dashboard JSON in Git and apply it with gcloud or Terraform.
- Next up is **Cloud Logging**, which covers how logs are collected, routed, stored and searched in Google Cloud.
