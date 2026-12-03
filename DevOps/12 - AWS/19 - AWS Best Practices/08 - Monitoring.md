# Monitoring

*AWS › AWS Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-monitoring

Prisha was the only SRE at an edtech startup in Hyderabad that ran live online classes for competitive exam students. The API ran on twelve EC2 instances behind an Application Load Balancer, with a PostgreSQL database on Amazon RDS. Monitoring meant one CloudWatch alarm per instance: email the team if CPU goes above 80%.

At 7 PM on a Sunday, during a mock test for about 12,000 students, a memory leak in a new release started crashing Node.js processes. Students saw "502 Bad Gateway" and could not submit answers. CPU never went above 40%, so no alarm fired. The team found out 35 minutes later from a flood of angry messages on Instagram and support chat. Prisha spent the night reading graphs that had shown the problem clearly the whole time. Nobody was watching the right ones. This lesson is about watching the right things and being told about them before your users tell you.

![Map of this topic. A black header node labelled Monitoring points to six parts. What to watch: the four golden signals. Default metrics and the gaps they leave. CloudWatch agent: memory and disk. Alarms that matter: error rate, p99 and composite. Outside in checks: Synthetics canaries. Interview questions: what they really ask.](../images/aws-monitoring/1796024042223-408737679.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Monitoring Means on AWS

> 💡 **In one line**
> 
> Monitoring is collecting numbers about your system over time, such as error rates, latency and memory use, and turning the important ones into alarms that tell a human when users are being hurt.

On AWS the core tool is **Amazon CloudWatch**. Most services publish metrics to it automatically, it stores them for 15 months, and it can draw dashboards and evaluate alarms on them. Logs and traces are the other two pillars of observability. Logs are the next topic, and tracing with AWS X-Ray has its own lesson. Here the focus is metrics and alarms, the part that wakes someone up.

The best practice is simple to say and easy to get wrong: *alert on symptoms users feel, and use causes to diagnose*. High CPU is a cause. Failed requests are a symptom. Prisha's team had it the other way round.

---

## 2. What to Watch: The Four Golden Signals

Google's SRE book describes four golden signals for any user facing service. They map neatly to CloudWatch metrics you already have.

| Signal | Question it answers | CloudWatch metric for an ALB backed API |
|---|---|---|
| Latency | How slow are requests? | TargetResponseTime, using p99 rather than average |
| Traffic | How much demand is there? | RequestCount |
| Errors | How many requests fail? | HTTPCode_Target_5XX_Count and HTTPCode_ELB_5XX_Count |
| Saturation | How full is the system? | Memory, disk, DB connections, SQS queue age |

Use percentiles for latency. An average of 200 ms can hide that 1 in 100 students waits 6 seconds. CloudWatch supports percentile statistics such as p90 and p99 on most metrics.

![Monitoring layers from the outside in, top to bottom. At the top, a black node: a Synthetics canary that checks whether a student can join a class. Below it, highlighted in yellow, ALB metrics: p99 latency, 5xx errors and request count. Then app metrics: queue depth and join failures. Then instance metrics: CPU, memory and disk through the agent. At the bottom, database metrics: connections, CPU and free storage.](../images/aws-monitoring/1796024043012-40162614.png)

*Page on the top layers, which show user pain. Use the lower layers to find the cause.*

---

## 3. Default Metrics and the Gaps They Leave

AWS services publish a lot for free, but not everything you need.

| Source | What you get by default | What is missing |
|---|---|---|
| EC2 | CPU, network, disk I/O, status checks every 5 minutes | Memory and disk space used; 1 minute data needs detailed monitoring |
| ALB | Requests, response time, 4xx and 5xx counts every minute | Nothing major; this is your best symptom source |
| RDS | CPU, connections, free storage, freeable memory, IOPS | Slow query details need Performance Insights or Database Insights |
| Lambda | Invocations, errors, duration, throttles | Business outcomes, such as payments completed |
| SQS | Messages visible, age of oldest message | Nothing major; alarm on age of oldest message |

> **Note**
> 
> EC2 does not report memory or disk space usage on its own, because AWS sees the instance from outside the operating system. Prisha's memory leak was invisible for exactly this reason.

---

## 4. The CloudWatch Agent for Memory and Disk

The **CloudWatch agent** runs inside the instance and publishes memory, disk and other OS metrics. The instance's IAM role needs the AWS managed policy `CloudWatchAgentServerPolicy`. This is the config Prisha baked into the launch template.

```json
{
  "agent": {
    "metrics_collection_interval": 60
  },
  "metrics": {
    "namespace": "CWAgent",
    "append_dimensions": {
      "AutoScalingGroupName": "${aws:AutoScalingGroupName}",
      "InstanceId": "${aws:InstanceId}"
    },
    "aggregation_dimensions": [["AutoScalingGroupName"]],
    "metrics_collected": {
      "mem": {
        "measurement": ["mem_used_percent"]
      },
      "disk": {
        "measurement": ["used_percent"],
        "resources": ["/"]
      }
    }
  }
}
```

*/opt/aws/amazon-cloudwatch-agent/etc/config.json. Memory and root disk usage every 60 seconds, also aggregated per Auto Scaling group.*

```bash
sudo dnf install -y amazon-cloudwatch-agent

sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/config.json

sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
```

*Install on Amazon Linux 2023, load the config and start the agent (`-s`), then check its status.*

```plaintext
{
  "status": "running",
  "starttime": "2026-11-20T09:14:07+00:00",
  "configstatus": "configured",
  "version": "1.300049.1"
}
```

The status output looks similar to this; your version and time will differ. A few minutes later, `mem_used_percent` appears under the `CWAgent` namespace. Each agent metric is a custom metric with its own monthly charge, so collect what you will alarm on or debug with, not every counter the agent offers.

---

## 5. Reading Metrics from the Command Line

During an incident, the CLI is often faster than clicking through graphs. This pulls p99 latency per minute for the five minutes when the leak started.

```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/ApplicationELB \
  --metric-name TargetResponseTime \
  --dimensions Name=LoadBalancer,Value=app/live-classes-alb/50dc6c495c0c9188 \
  --start-time 2026-11-15T13:30:00Z \
  --end-time 2026-11-15T13:35:00Z \
  --period 60 \
  --extended-statistics p99 \
  --query "Datapoints[].[Timestamp,ExtendedStatistics.p99]" \
  --output text | sort
```

*Datapoints come back unordered, so sort them by timestamp. 13:30 UTC is 7 PM IST.*

```plaintext
2026-11-15T13:30:00+00:00	0.412
2026-11-15T13:31:00+00:00	0.968
2026-11-15T13:32:00+00:00	2.731
2026-11-15T13:33:00+00:00	5.118
2026-11-15T13:34:00+00:00	9.874
```

These are Prisha's numbers from that night, in seconds. The p99 went from 0.4 seconds to almost 10 in four minutes, while CPU stayed flat.

---

## 6. Alarms That Mean Something

Prisha replaced twelve CPU alarms with three that describe user pain. The error alarm uses **metric math** to compute a percentage, because a raw count of 50 errors means very different things at 100 and 100,000 requests per minute.

```hcl
locals {
  alb = "app/live-classes-alb/50dc6c495c0c9188"
}

resource "aws_sns_topic" "oncall" {
  name = "live-classes-oncall"
}

resource "aws_cloudwatch_metric_alarm" "api_error_rate" {
  alarm_name          = "api-5xx-rate-high"
  alarm_description   = "More than 2% of API requests are failing"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 2
  evaluation_periods  = 5
  datapoints_to_alarm = 3
  treat_missing_data  = "notBreaching"

  metric_query {
    id          = "e1"
    expression  = "100 * m1 / m2"
    label       = "5xx error rate"
    return_data = true
  }

  metric_query {
    id = "m1"
    metric {
      namespace   = "AWS/ApplicationELB"
      metric_name = "HTTPCode_Target_5XX_Count"
      period      = 60
      stat        = "Sum"
      dimensions  = { LoadBalancer = local.alb }
    }
  }

  metric_query {
    id = "m2"
    metric {
      namespace   = "AWS/ApplicationELB"
      metric_name = "RequestCount"
      period      = 60
      stat        = "Sum"
      dimensions  = { LoadBalancer = local.alb }
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "api_p99_latency" {
  alarm_name          = "api-p99-latency-high"
  alarm_description   = "Slowest 1% of requests take over 1.5 seconds"
  namespace           = "AWS/ApplicationELB"
  metric_name         = "TargetResponseTime"
  extended_statistic  = "p99"
  dimensions          = { LoadBalancer = local.alb }
  period              = 60
  evaluation_periods  = 5
  datapoints_to_alarm = 3
  threshold           = 1.5
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
}

resource "aws_cloudwatch_composite_alarm" "api_user_impact" {
  alarm_name    = "api-user-impact"
  alarm_rule    = "ALARM(${aws_cloudwatch_metric_alarm.api_error_rate.alarm_name}) OR ALARM(${aws_cloudwatch_metric_alarm.api_p99_latency.alarm_name})"
  alarm_actions = [aws_sns_topic.oncall.arn]
  ok_actions    = [aws_sns_topic.oncall.arn]
}
```

*Two symptom alarms with no actions of their own, and one composite alarm that pages through SNS when either fires.*

- **datapoints_to_alarm = 3 with evaluation_periods = 5:** the alarm fires when 3 of the last 5 minutes breach. One bad minute does not page anyone; a real problem pages within about three minutes.
- **treat_missing_data = "notBreaching":** at 3 AM with no traffic there are no 5xx datapoints, which should not count as a failure. The other options are missing, breaching and ignore.
- **extended_statistic = "p99":** alarms on the slowest 1% of requests instead of the average.
- **The composite alarm:** combines child alarms with a rule using AND, OR and NOT. Only the composite has actions, so one incident sends one page, not five.

![Alarm pipeline in two rows. First row: m1, HTTPCode_Target_5XX_Count, and m2, RequestCount Sum, both feed e1 equals 100 times m1 divided by m2, the error rate in percent, highlighted in yellow. Second row, left to right: the error rate alarm fires when 3 of 5 minutes are over 2 percent. It feeds a composite alarm, in yellow, that fires on errors OR slow p99. The composite alarm notifies an SNS topic, the black final node, which pages the on call engineer.](../images/aws-monitoring/1796024043693-622563241.png)

*Metric math turns raw counts into a rate, and a composite alarm turns several alarms into one page.*

The SNS topic can deliver to email, SMS, an HTTPS endpoint for an incident tool, or Slack and Microsoft Teams through Amazon Q Developer in chat applications (formerly AWS Chatbot).

---

## 7. Outside In Checks with Synthetics

Metrics from inside can all look green while users still cannot log in, for example when DNS or a certificate breaks. **CloudWatch Synthetics** runs *canaries*, small scripts on a schedule that act like a user: load the home page, call an API, or click through login. Each run records success, duration and screenshots, and you alarm on the canary's `SuccessPercent` metric.

Prisha added a canary from the API canary blueprint that joins a test class every five minutes from the Mumbai Region. Canaries are charged per run, so pick a schedule that matches how quickly you need to know.

> 💡 **Symptoms first**
> 
> Ask one question about every alarm: if this fires at 3 AM, is a user being hurt right now? If yes, it pages. If not, it goes to a dashboard or a ticket queue. This single rule removes most alert fatigue.

---

## 8. Prisha's Next Bad Release

Six weeks later another release leaked memory, this time in the video join service. Here is how it went.

1. **Minute 0:** the new version rolls out to the Auto Scaling group.
2. **Minute 9:** `mem_used_percent` climbs past 85% on the dashboard, which is not a paging alarm.
3. **Minute 12:** processes start crashing, the 5xx rate passes 2% for three of five minutes and the composite alarm pages Prisha.
4. **Minute 14:** the dashboard shows memory and errors rising together on the new version only.
5. **Minute 17:** Prisha rolls back, and the alarm returns to OK on its own.
6. **Next day:** a warning level alarm on memory above 90% is added, routed to a ticket queue, not a phone.

Total user impact was about five minutes for a small share of students, and the team knew before the first support message arrived.

---

## 9. Common Myths

**✅ Pros**

- Reality: user facing symptoms like errors and latency make the best pages.
- Reality: EC2 memory and disk space need the CloudWatch agent.
- Reality: fewer, well tuned alarms get acted on; noisy ones get muted.
- Reality: p99 shows what your unluckiest users feel.

**❌ Cons**

- Myth: a CPU alarm on every server is good monitoring.
- Myth: CloudWatch shows every metric about EC2 out of the box.
- Myth: more alarms always means safer production.
- Myth: average latency tells you how fast the service is.

---

## 10. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only CPU alarms | Leaks, errors and slow requests go unnoticed | Alarm on error rate and p99 latency at the load balancer |
| Alarming on raw error counts | Pages at peak, silence at night | Use metric math for a percentage |
| Paging on one bad datapoint | Constant false alarms and muted phones | Use M of N, such as 3 of 5 minutes |
| Default missing data handling everywhere | Low traffic periods behave unpredictably | Choose notBreaching or breaching on purpose |
| Every alarm sends its own page | Five pages for one incident | Composite alarms with actions only on the parent |
| No check from outside | DNS or certificate failures go unseen | Add a Synthetics canary on the main user journey |

---

## 11. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What would you monitor for a web API on AWS? | Golden signals mapped to ALB, app, instance and RDS metrics |
| Why can't you see EC2 memory in CloudWatch? | Hypervisor view only; install the agent with CloudWatchAgentServerPolicy |
| How do you reduce alert fatigue? | Symptom alarms, M of N datapoints, composite alarms, warnings to tickets |
| Average or p99 latency? | p99 shows tail pain that averages hide |
| How do you catch problems metrics miss? | Synthetics canaries that act like a real user |

#### A weak answer and a strong one

> I would set up CloudWatch alarms on CPU and memory for all the servers and send emails to the team.

> I page on symptoms: ALB 5xx error rate with metric math and p99 TargetResponseTime, combined in a composite alarm with 3 of 5 datapoints, plus a Synthetics canary on login. Memory and disk come from the CloudWatch agent and go to dashboards and warning tickets. That setup caught a memory leak in twelve minutes, before any student complained.

---

## 12. Try This Today and Key Takeaways

#### Try This Today

- **Launch:** a free tier eligible t3.micro instance with Amazon Linux 2023 and an IAM role that has CloudWatchAgentServerPolicy.
- **Install:** the CloudWatch agent with the config above and find `mem_used_percent` under the CWAgent namespace.
- **Alarm:** create an SNS topic with your email, then an alarm on that metric above 70% for 3 of 5 minutes. Run `stress-ng --vm 1 --vm-bytes 80% --timeout 600s` (install it with dnf) and watch the email arrive.
- **Clean up:** delete the alarm, topic and instance. The CloudWatch free tier covers 10 alarms, but custom metrics beyond the free 10 are billed.

#### Key Takeaways

- Page on symptoms users feel; use cause metrics to diagnose.
- Map the golden signals to real metrics: TargetResponseTime p99, RequestCount, 5xx counts and saturation.
- EC2 memory and disk space need the CloudWatch agent.
- Use metric math for rates, M of N datapoints, deliberate missing data handling and composite alarms.
- Add a Synthetics canary to see what users see from outside.
- Next up is **Logging**, which covers collecting, searching and keeping the logs that explain why an alarm fired.
