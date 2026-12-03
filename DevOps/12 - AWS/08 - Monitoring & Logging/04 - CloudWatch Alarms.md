# CloudWatch Alarms

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudwatch-alarms

Saanvi was the only SRE at an edtech company in Hyderabad whose app served about 9 lakh students preparing for entrance exams. Over two years the team had created 230 CloudWatch alarms, most of them copied from a blog post: CPU above 70%, memory above 80%, disk above 75%, on every instance. All of them sent email and SMS to the same SNS topic. On a normal night the on call phone buzzed around 90 times, and almost every alert cleared itself within ten minutes.

So people stopped looking. On mock test result day, the results API began returning HTTP 500 errors at 6:04 PM. An alarm on 5xx errors did fire, but it landed between 41 CPU warnings in the same inbox. Nobody noticed for 38 minutes, and about 1.2 lakh students saw an error page instead of their score. Social media did the rest. The next morning the CTO asked Saanvi a fair question: we have 230 alarms, so why did nobody know?

![Map of this topic. A black header node labelled CloudWatch Alarms points to six parts. Alarm states: OK, ALARM and INSUFFICIENT_DATA. How evaluation works: period and M out of N. Missing data: four ways to treat it. Alarm actions: SNS, EC2, scaling and Lambda. Composite and anomaly: fewer, smarter pages. Interview questions: what they really ask.](../images/aws-cloudwatch-alarms/1796033946322-231463535.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CloudWatch Alarm Is

> 💡 **In one line**
> 
> A CloudWatch alarm watches one metric or metric math expression, compares it with a threshold over a number of periods, and changes state between OK, ALARM and INSUFFICIENT_DATA, running actions such as an SNS notification when the state changes.

An alarm is not a notification. It is a small state machine. It only does something when its **state changes**, for example from OK to ALARM, and then again when it goes back to OK. If the metric stays bad for six hours, you get one ALARM notification, not 360.

- **OK:** the metric is within the threshold you defined.
- **ALARM:** the metric crossed the threshold for enough data points.
- **INSUFFICIENT_DATA:** the alarm has just been created, or not enough data has arrived to decide. What happens with missing data is something you choose, as section 4 explains.

---

## 2. How an Alarm Decides

Three numbers control every metric alarm, and most noisy alarms come from setting them carelessly.

| Setting | What it means | Saanvi's choice for the results API |
|---|---|---|
| Period | Length of time for each data point, such as 60 seconds | 60 seconds |
| Evaluation periods (N) | How many recent periods the alarm looks at | 5 |
| Datapoints to alarm (M) | How many of those N must breach to go to ALARM | 3 |
| Statistic | How data in a period is summarised: Sum, Average, Maximum, p99 | Sum for counts, p99 for latency |
| Threshold and operator | The line and direction, such as GreaterThanThreshold 2 | Error rate above 2% |

![How an alarm evaluates, in two rows. First row: data points arrive from ALB metrics every 60 seconds, a statistic is taken per period such as Sum or p99 per minute, then the value is compared to the threshold, highlighted in yellow, here an error rate above 2%. Second row: the M out of N check, highlighted in yellow, asks whether 3 of the last 5 periods are breaching, then the state changes from OK to ALARM, then the action runs, shown in black, and SNS pages the on call engineer.](../images/aws-cloudwatch-alarms/1796033947681-986122123.png)

*A single spike does not page anyone. Three bad minutes out of five does.*

With **3 out of 5**, one bad minute caused by a slow deploy is ignored, but a real problem pages within three to five minutes. That one change removed most of Saanvi's self clearing CPU alerts. For standard metrics the period is a multiple of 60 seconds. High resolution alarms can use 10 or 30 second periods, at a higher price.

---

## 3. Creating an Alarm From the CLI

Here is the first alarm Saanvi rebuilt, on 5xx responses from the results API's Application Load Balancer. The command runs anywhere the AWS CLI has CloudWatch permissions.

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name results-api-5xx-count \
  --alarm-description "Results API returning many 5xx errors" \
  --namespace AWS/ApplicationELB \
  --metric-name HTTPCode_Target_5XX_Count \
  --dimensions Name=LoadBalancer,Value=app/results-alb/50dc6c495c0c9188 \
  --statistic Sum --period 60 \
  --evaluation-periods 5 --datapoints-to-alarm 3 \
  --threshold 50 --comparison-operator GreaterThanThreshold \
  --treat-missing-data notBreaching \
  --alarm-actions arn:aws:sns:ap-south-1:123456789012:oncall-page \
  --ok-actions arn:aws:sns:ap-south-1:123456789012:oncall-page \
  --region ap-south-1
```

*`put-metric-alarm` creates the alarm, or replaces it if the name already exists. `--ok-actions` also tells on call when things recover.*

To check it, read the state and the reason CloudWatch gives. During the incident replay the output looked like this; your values will differ.

```bash
aws cloudwatch describe-alarms \
  --alarm-names results-api-5xx-count \
  --query 'MetricAlarms[0].{state:StateValue,reason:StateReason}'
```

```plaintext
{
    "state": "ALARM",
    "reason": "Threshold Crossed: 3 out of the last 5 datapoints [412.0 (30/11/26 12:37:00), 388.0 (30/11/26 12:36:00), 251.0 (30/11/26 12:35:00)] were greater than the threshold (50.0) (minimum 3 datapoints for OK -> ALARM transition)."
}
```

#### Test the action without breaking anything

```bash
aws cloudwatch set-alarm-state \
  --alarm-name results-api-5xx-count \
  --state-value ALARM \
  --state-reason "Testing the on call page"

aws cloudwatch describe-alarm-history \
  --alarm-name results-api-5xx-count \
  --history-item-type StateUpdate \
  --max-items 2 \
  --query 'AlarmHistoryItems[].HistorySummary'
```

*`set-alarm-state` forces a state so you can check the page reaches the phone. The next evaluation puts the alarm back to its real state.*

```plaintext
[
    "Alarm updated from ALARM to OK",
    "Alarm updated from OK to ALARM"
]
```

---

## 4. Treating Missing Data Correctly

Many metrics only publish when something happens. An ALB sends no `HTTPCode_Target_5XX_Count` data point in a minute with zero errors. How the alarm reads that gap is controlled by `TreatMissingData`.

| Value | Behaviour | Good for |
|---|---|---|
| missing (default) | Gaps are skipped; if all are missing the alarm goes to INSUFFICIENT_DATA | Metrics that should always report |
| notBreaching | Gaps count as good | Error counts that only appear when errors happen |
| breaching | Gaps count as bad | Heartbeats, where silence means the job died |
| ignore | Keeps the current state until real data arrives | Rare, spiky metrics where you do not want flips |

> **Note**
> 
> Use breaching for heartbeat style metrics. If a nightly backup job publishes a BackupSucceeded metric and stops sending it, a breaching alarm catches the silence that a missing setting would quietly ignore.

---

## 5. Alarm Actions

When the state changes, an alarm can run one or more actions for each state: ALARM, OK and INSUFFICIENT_DATA.

- **SNS topic:** the most common action. SNS then fans out to email, SMS, an HTTPS endpoint for your paging tool, or Amazon Q Developer in chat applications (formerly AWS Chatbot) for Slack and Teams.
- **EC2 actions:** stop, terminate, reboot or recover the instance the metric belongs to, for example recover on a failed system status check.
- **Auto Scaling policy:** step scaling policies use alarms to add or remove instances. Target tracking creates and manages its own alarms, so do not edit those by hand.
- **Lambda function:** an alarm can invoke a Lambda function directly, useful for custom remediation such as clearing a stuck queue.
- **Systems Manager:** create an OpsItem, or start an incident in AWS Systems Manager Incident Manager.

Saanvi split actions by urgency. Alarms that mean students are affected go to `oncall-page`, which rings a phone. Alarms that need attention tomorrow, such as disk at 75%, go to `ops-tickets`, which posts to a Slack channel and never pages.

---

## 6. Alarms on Metric Math

A raw count of 50 errors means a lot at 1,000 requests a minute and very little at 50,000. An **error rate** is a better signal, and CloudWatch can alarm on a metric math expression. This Terraform creates the rate alarm with the AWS provider.

```hcl
resource "aws_cloudwatch_metric_alarm" "results_5xx_rate" {
  alarm_name          = "results-api-5xx-rate"
  alarm_description   = "More than 2% of results API requests failing"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 2
  evaluation_periods  = 5
  datapoints_to_alarm = 3
  treat_missing_data  = "notBreaching"

  metric_query {
    id          = "rate"
    expression  = "100 * FILL(errors, 0) / requests"
    label       = "5xx error rate (%)"
    return_data = true
  }

  metric_query {
    id = "errors"
    metric {
      namespace   = "AWS/ApplicationELB"
      metric_name = "HTTPCode_Target_5XX_Count"
      period      = 60
      stat        = "Sum"
      dimensions = {
        LoadBalancer = "app/results-alb/50dc6c495c0c9188"
      }
    }
  }

  metric_query {
    id = "requests"
    metric {
      namespace   = "AWS/ApplicationELB"
      metric_name = "RequestCount"
      period      = 60
      stat        = "Sum"
      dimensions = {
        LoadBalancer = "app/results-alb/50dc6c495c0c9188"
      }
    }
  }
}
```

*Two ALB metrics feed one expression. Only the expression has `return_data = true`, so the alarm watches the percentage. `FILL(errors, 0)` turns missing error data into zeros.*

CloudWatch also supports **anomaly detection** alarms. CloudWatch trains a model on up to two weeks of history and draws an expected band, and the alarm fires when the metric leaves it. That suits traffic with a strong daily pattern, like an edtech app that is quiet at 3 AM and busy at 8 PM, where one fixed threshold is always wrong for half the day.

---

## 7. Composite Alarms: One Page, Not Forty

A **composite alarm** watches other alarms instead of metrics. Its rule uses `ALARM()`, `OK()` and `INSUFFICIENT_DATA()` with `AND`, `OR` and `NOT`. The child alarms keep no actions of their own, and only the composite pages.

![Composite alarm flow from top to bottom. Three inputs feed a composite alarm: an error rate alarm for 5xx above 2%, a latency alarm for p99 above 1.5 seconds, and a grey deploy alarm with a dashed line that acts as a suppressor during releases. The composite alarm, highlighted in yellow, fires on error OR latency. It sends one page, shown in black, through SNS to the on call phone.](../images/aws-cloudwatch-alarms/1796033948684-758054378.png)

*Child alarms detect. The composite decides whether a human needs to wake up.*

```hcl
resource "aws_cloudwatch_composite_alarm" "results_user_impact" {
  alarm_name        = "results-user-impact"
  alarm_description = "Students are seeing errors or slow pages"
  alarm_rule        = "ALARM(\"results-api-5xx-rate\") OR ALARM(\"results-api-p99-latency\")"
  alarm_actions     = ["arn:aws:sns:ap-south-1:123456789012:oncall-page"]
  ok_actions        = ["arn:aws:sns:ap-south-1:123456789012:oncall-page"]

  actions_suppressor {
    alarm            = "results-deploy-in-progress"
    wait_period      = 120
    extension_period = 300
  }
}
```

*The suppressor stops actions while the deploy alarm is in ALARM, plus a grace period after it ends, so a planned release does not page anyone.*

> 💡 **A useful test for every alarm**
> 
> Before creating an alarm, ask: if this fires at 3 AM, what will the on call person do? If the honest answer is nothing until morning, it should go to a ticket channel, not a phone.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: a few alarms on user facing symptoms catch more incidents than hundreds on resources.
- Reality: an alarm notifies on state changes, not on every bad data point.
- Reality: missing data must be set deliberately, or silent failures look healthy.
- Reality: alarm cost is small, but noise costs sleep, trust and real incidents.

**❌ Cons**

- Myth: more alarms always mean better monitoring.
- Myth: an alarm sends an alert every minute while the metric is bad.
- Myth: the default missing data setting is safe for every metric.
- Myth: alarms are free to add, so add one for every metric.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alarming on CPU for every instance | Constant self clearing alerts that teach people to ignore pages | Alarm on user impact like error rate and p99 latency |
| Using 1 out of 1 data points | Every short spike pages someone | Use M out of N such as 3 out of 5 |
| Average statistic for latency | Slow requests hide behind fast ones | Use p99 or p95 for latency alarms |
| Leaving 5xx counts on missing | Quiet periods show INSUFFICIENT_DATA and confuse everyone | Use notBreaching for error counts |
| One SNS topic for everything | Critical pages drown in warnings | Separate page and ticket topics by urgency |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the three alarm states? | OK, ALARM, INSUFFICIENT_DATA, and actions run on state changes |
| What does 3 out of 5 datapoints mean? | DatapointsToAlarm 3 over EvaluationPeriods 5, ignores short spikes |
| How do you handle missing data? | missing, notBreaching, breaching, ignore, with an example of each |
| How do you reduce alert fatigue? | Symptom based alarms, M out of N, composite alarms, page vs ticket routing |
| How would you alarm on error rate? | Metric math over 5xx and RequestCount, FILL for gaps, percentage threshold |

#### A weak answer and a strong one

> I create CloudWatch alarms on CPU and memory for all servers and send them to email.

> I alarm on symptoms users feel: error rate through metric math and p99 latency, with 3 out of 5 datapoints so spikes do not page. Error counts use notBreaching and heartbeats use breaching. A composite alarm pages on error or latency, with a deploy alarm as suppressor, and resource alarms go to a ticket channel. That took our nightly pages from about 90 to two or three.

---

## 10. Saanvi's Alarm Cleanup

1. Exported all 230 alarms with `aws cloudwatch describe-alarms` and counted how often each fired in the last 30 days.
2. Deleted 160 alarms that had never led to any action, mostly per instance CPU and memory.
3. Built error rate and p99 latency alarms for the four student facing APIs, with 3 out of 5 datapoints.
4. Added one composite alarm per API with a deploy suppressor, routed to the paging topic.
5. Moved disk and capacity alarms to the ticket topic, and moved everything into Terraform.

Three weeks later the final exam results went live. At 7:12 PM a bad database index made the results API slow, and the composite alarm paged Saanvi within four minutes. The fix was out by 7:31 PM, and fewer than 6,000 students noticed. The on call phone now buzzes about twice a week, and every buzz means something real.

---

## 11. Try This Today

This exercise stays within the CloudWatch free tier of 10 standard alarm metrics.

- **Create a topic:** make an SNS topic, subscribe your email and confirm the subscription.
- **Create an alarm:** on a free tier EC2 instance, alarm on `CPUUtilization` above 50% for 2 out of 3 one minute periods, sending to the topic.
- **Trigger it:** SSH in and run `yes > /dev/null &` to load one CPU, watch the state change, then stop it with `kill %1` and wait for the OK email.
- **Test without load:** use `set-alarm-state` to force ALARM and read `describe-alarm-history`.
- **Clean up:** delete the alarm and topic, and stop the instance.

---

## 12. Key Takeaways

- An alarm is a state machine with OK, ALARM and INSUFFICIENT_DATA, and actions run on state changes.
- Period, evaluation periods and datapoints to alarm decide how noisy an alarm is; 3 out of 5 is a good start.
- Set TreatMissingData on purpose: notBreaching for error counts, breaching for heartbeats.
- Alarm on user facing symptoms with metric math and percentiles, then let composite alarms decide when to page.
- Route by urgency: pages for user impact, tickets for everything else.
- Next up is **CloudTrail**, which records every API call in your AWS accounts so you can answer who changed what, and when.
