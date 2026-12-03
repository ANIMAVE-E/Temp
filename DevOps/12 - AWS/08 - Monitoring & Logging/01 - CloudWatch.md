# CloudWatch

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudwatch

Mira was the only DevOps engineer at an edtech startup in Pune that ran online mock tests for engineering entrance exams. The platform ran on 14 EC2 instances behind an Application Load Balancer, one RDS MySQL database and a handful of Lambda functions that graded answers. On a Sunday morning, 18,000 students logged in for a full length mock test, and around 10:20 AM pages started taking 30 seconds to load.

Nobody on the team knew until students started posting angry comments on Instagram. Mira found out 25 minutes after the slowdown began, then spent another 50 minutes connecting to instances one by one over SSH and running `top`. Two instances had run out of memory because of a leak in a new release. The company refunded ₹3.6 lakh in test fees that week. The painful part was that every number Mira needed already existed. There was just no single place to see them and nothing to raise an alert. That place is **Amazon CloudWatch**.

![Map of this topic. A black header node labelled CloudWatch points to six parts. What it is: metrics, logs and alarms. Where data comes from: services, the agent and your code. First CLI commands: listing and reading metrics. The CloudWatch agent: memory, disk and app logs. Dashboards and alarms: see it and get paged. Interview questions: what they really ask.](../images/aws-cloudwatch/1796023063593-786793720.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CloudWatch Actually Is

> 💡 **In one line**
> 
> Amazon CloudWatch is the AWS monitoring service that collects metrics and logs from your AWS resources and applications, shows them on dashboards, and fires alarms that notify people or take automatic action when something crosses a threshold.

CloudWatch is not one feature. It is a family of tools that share the same data. The four you will use every week are these.

- **Metrics:** numbers measured over time, such as `CPUUtilization` of an EC2 instance every 5 minutes or `TargetResponseTime` of a load balancer.
- **Logs:** the raw text lines your apps and services write, stored in log groups and searchable with Logs Insights.
- **Alarms:** rules that watch one metric (or a math expression) and move between the states `OK`, `ALARM` and `INSUFFICIENT_DATA`.
- **Dashboards:** custom pages of graphs and numbers so the whole system fits on one screen.

Around these sit newer features such as Container Insights for ECS and EKS, Application Signals for service level monitoring, Synthetics canaries that test your site from outside, and Contributor Insights for top talkers. The old CloudWatch Events feature grew into **Amazon EventBridge**, which is now its own service.

> Metrics tell you that something is wrong. Logs tell you why. Alarms make sure a human finds out before the customers do.

---

## 2. Where the Data Comes From

CloudWatch only shows what something sends to it. There are three sources, and knowing which one owns a number saves a lot of confusion.

![Architecture of CloudWatch from top to bottom. The top row has three sources side by side: AWS services such as EC2, RDS, ALB and Lambda; the CloudWatch agent sending memory, disk and log files; and your own code calling PutMetricData through the SDK. All three feed Amazon CloudWatch, highlighted in yellow, which stores metrics and logs per Region. CloudWatch feeds dashboards, which show graphs on one screen, and alarms, highlighted in yellow, which watch a metric against a threshold. Alarms trigger actions, shown in black: SNS, Auto Scaling and EC2 actions.](../images/aws-cloudwatch/1796023065001-828850881.png)

*Three sources feed CloudWatch. Dashboards let you look, alarms make sure you do not have to keep looking.*

| Source | Examples of what it sends | Setup needed |
|---|---|---|
| AWS services (vended metrics) | EC2 CPU, network, status checks; RDS connections; ALB 5XX counts; Lambda errors and duration | None, they arrive automatically |
| CloudWatch agent | Memory used, disk used per mount, processes, log files from /var/log | Install the agent and give the instance an IAM role |
| Your application | Orders placed, payment failures, queue lag | Call PutMetricData or write embedded metric format logs |

This is the first big surprise for most people. EC2 sends CPU, network and disk I/O, but **not memory usage and not disk space used**, because those live inside the guest operating system where AWS cannot see. Mira's memory leak was invisible for exactly this reason.

> **Note**
> 
> CloudWatch is a Regional service. Metrics from an instance in ap-south-1 (Mumbai) live in ap-south-1. If the console looks empty, check the Region picker at the top first.

---

## 3. Basic and Detailed Monitoring

For EC2, AWS offers two levels of built in monitoring.

|  | Basic monitoring | Detailed monitoring |
|---|---|---|
| Data point every | 5 minutes | 1 minute |
| Cost | Included at no extra charge | Charged per metric per month |
| Turned on | By default | With a flag or in the console |
| Good for | Dev and low traffic servers | Auto Scaling and fast alarms in production |

With 5 minute data, an alarm that needs two bad periods takes at least 10 minutes to fire. During a mock test that started at 10 AM sharp, that was too slow for Mira. You can switch an existing instance to detailed monitoring with one command.

```bash
aws ec2 monitor-instances --instance-ids i-0a1b2c3d4e5f60789
```

*Turns on 1 minute detailed monitoring for one instance. `unmonitor-instances` turns it off.*

```plaintext
{
    "InstanceMonitorings": [
        {
            "InstanceId": "i-0a1b2c3d4e5f60789",
            "Monitoring": {
                "State": "pending"
            }
        }
    ]
}
```

The state moves from `pending` to `enabled` within a minute or two. Many AWS services, such as ALB and Lambda, already publish 1 minute metrics without any extra setting.

---

## 4. Your First CloudWatch CLI Commands

The console is great for browsing, but the AWS CLI shows you exactly what CloudWatch stores. These commands only read data, so they are safe on any account.

#### Which metrics exist for an instance?

```bash
aws cloudwatch list-metrics \
  --namespace AWS/EC2 \
  --dimensions Name=InstanceId,Value=i-0a1b2c3d4e5f60789 \
  --query 'Metrics[].MetricName' --output text
```

*Every metric lives in a **namespace** such as `AWS/EC2` and is identified by **dimensions** such as `InstanceId`.*

```plaintext
CPUUtilization  NetworkIn  NetworkOut  DiskReadOps  StatusCheckFailed  StatusCheckFailed_Instance  StatusCheckFailed_System  CPUCreditBalance  NetworkPacketsIn  NetworkPacketsOut  EBSReadBytes  EBSWriteBytes
```

The exact list varies by instance type. A burstable `t3` instance shows CPU credit metrics; an `m7i` does not.

#### What was the CPU in the last hour?

```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=i-0a1b2c3d4e5f60789 \
  --start-time 2026-11-29T04:30:00Z --end-time 2026-11-29T05:30:00Z \
  --period 900 --statistics Average Maximum \
  --output json
```

*Times are in UTC. 04:30 UTC is 10:00 AM IST. `--period 900` groups the data into 15 minute buckets.*

```plaintext
{
    "Label": "CPUUtilization",
    "Datapoints": [
        {
            "Timestamp": "2026-11-29T04:45:00+00:00",
            "Average": 63.7,
            "Maximum": 92.4,
            "Unit": "Percent"
        },
        {
            "Timestamp": "2026-11-29T04:30:00+00:00",
            "Average": 41.2,
            "Maximum": 58.9,
            "Unit": "Percent"
        },
        {
            "Timestamp": "2026-11-29T05:00:00+00:00",
            "Average": 88.1,
            "Maximum": 99.6,
            "Unit": "Percent"
        },
        {
            "Timestamp": "2026-11-29T05:15:00+00:00",
            "Average": 71.5,
            "Maximum": 97.2,
            "Unit": "Percent"
        }
    ]
}
```

Datapoints come back in no particular order, as you can see here, so always read the timestamps. The jump in the 05:00 bucket lines up with the 10:30 AM IST slowdown. The next topic, CloudWatch Metrics, goes much deeper into namespaces, dimensions, periods and statistics.

---

## 5. The CloudWatch Agent: Memory, Disk and Log Files

To see inside the operating system you install the **CloudWatch agent** on each instance. It reads memory, disk and other OS counters and tails log files, then sends both to CloudWatch. The instance needs an IAM role with the AWS managed policy `CloudWatchAgentServerPolicy`.

```bash
sudo dnf install -y amazon-cloudwatch-agent
```

*On Amazon Linux 2023 the agent is in the default repositories. On Ubuntu you download the .deb package from AWS or use Systems Manager.*

The agent reads a JSON configuration file. This is the file Mira rolled out to all 14 instances.

```json
{
  "agent": {
    "metrics_collection_interval": 60
  },
  "metrics": {
    "namespace": "CWAgent",
    "append_dimensions": {
      "InstanceId": "${aws:InstanceId}",
      "AutoScalingGroupName": "${aws:AutoScalingGroupName}"
    },
    "metrics_collected": {
      "mem": {
        "measurement": ["mem_used_percent"]
      },
      "disk": {
        "measurement": ["used_percent"],
        "resources": ["/"]
      }
    }
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/mocktest/app.log",
            "log_group_name": "/mocktest/app",
            "log_stream_name": "{instance_id}",
            "retention_in_days": 30
          }
        ]
      }
    }
  }
}
```

*Saved as /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json*

- **metrics_collection_interval:** how often the agent samples, here every 60 seconds.
- **namespace:** custom metrics go to `CWAgent` unless you change it.
- **append_dimensions:** tags every data point with the instance ID and Auto Scaling group so you can filter later.
- **mem and disk:** memory used percent and root disk used percent, the two numbers EC2 cannot give you.
- **logs_collected:** tails the app log into the `/mocktest/app` log group, one stream per instance, kept for 30 days.

```bash
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
```

*`-a fetch-config` loads the file, `-m ec2` says where it runs, `-s` restarts the agent with the new config.*

```plaintext
{
  "status": "running",
  "starttime": "2026-11-29T06:12:41+00:00",
  "configstatus": "configured",
  "version": "1.300051.0b1078"
}
```

Your version string will differ. Within a couple of minutes `mem_used_percent` appears under the `CWAgent` namespace in the console.

---

## 6. Dashboards and Alarms in Practice

With the data flowing, Mira built one dashboard for test days and one alarm per instance group. A dashboard is just JSON, so it can live in Git.

```json
{
  "widgets": [
    {
      "type": "metric",
      "x": 0,
      "y": 0,
      "width": 12,
      "height": 6,
      "properties": {
        "title": "Memory used percent per instance",
        "region": "ap-south-1",
        "view": "timeSeries",
        "stat": "Maximum",
        "period": 60,
        "metrics": [
          ["CWAgent", "mem_used_percent", "AutoScalingGroupName", "mocktest-web"]
        ]
      }
    }
  ]
}
```

*Saved as dashboard.json. Real dashboards usually have 6 to 12 widgets.*

```bash
aws cloudwatch put-dashboard --dashboard-name mocktest-live \
  --dashboard-body file://dashboard.json
```

*Creates the dashboard, or replaces it if the name already exists.*

Then the alarm. This one fires when the highest memory use across the web group stays above 85% for 3 minutes in a row, and sends a message to an SNS topic that emails and pages the on call engineer.

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name mocktest-web-memory-high \
  --namespace CWAgent --metric-name mem_used_percent \
  --dimensions Name=AutoScalingGroupName,Value=mocktest-web \
  --statistic Maximum --period 60 \
  --evaluation-periods 3 --threshold 85 \
  --comparison-operator GreaterThanThreshold \
  --treat-missing-data missing \
  --alarm-actions arn:aws:sns:ap-south-1:123456789012:oncall-alerts
```

*Alarms get their own topic later in this module. For now notice the metric, the threshold, how many periods, and the action.*

![How an alarm reaches a human, in two rows. Top row: the metric breaches, memory above 85 percent. The alarm changes state from OK to ALARM, highlighted in yellow. The SNS topic sends email, SMS or a chat message. Second row: the engineer opens the dashboard and finds the bad instance. The logs explain why, and the fix takes minutes, shown in black.](../images/aws-cloudwatch/1796023070783-771227222.png)

*From a number crossing a line to a person fixing it, with no customer complaint in between.*

---

## 7. What CloudWatch Costs

CloudWatch has a permanent free tier, and most small teams stay inside it for months. As of late 2026 it includes these each month.

| Item | Free each month | What costs money after that |
|---|---|---|
| Metrics | Basic monitoring metrics, plus 10 custom or detailed metrics | Each extra custom metric, per month |
| Alarms | 10 standard resolution alarm metrics | Each extra alarm metric, high resolution alarms cost more |
| Dashboards | 3 dashboards with up to 50 metrics each | Each extra dashboard |
| Logs | 5 GB covering ingestion, archive storage and Logs Insights data scanned | Every GB ingested, stored and scanned |
| API requests | 1 million (GetMetricData is not included) | Per thousand requests |

Logs are usually the biggest line on the bill. An app that writes debug logs on 14 instances can easily send hundreds of GB a month. Set a retention period on every log group and keep debug logging off in production.

---

## 8. Mira's Next Test Day, Done Properly

Two weeks later the platform ran another mock test with 21,000 students. A new release again had a slow memory leak. This time the story was very different.

1. **10:07 AM:** `mem_used_percent` on two instances crosses 85% and stays there for 3 minutes.
2. **10:10 AM:** the alarm moves from `OK` to `ALARM` and SNS pages Mira's phone.
3. **10:11 AM:** the `mocktest-live` dashboard shows exactly which two instances are climbing.
4. **10:13 AM:** Logs Insights on `/mocktest/app` shows a cache that never evicts entries, added in the new release.
5. **10:16 AM:** Mira rolls back the release and the Auto Scaling group replaces the two instances.
6. **10:20 AM:** memory is flat at 52% and no student posts a single complaint.

> 💡 **What changed**
> 
> The servers, the bug and the traffic were almost the same. What changed was that the right numbers were collected, put on one screen and watched by an alarm. Nine minutes from first symptom to fix, against 75 minutes and ₹3.6 lakh in refunds the first time.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: EC2 sends CPU and network on its own, but memory and disk space need the CloudWatch agent.
- Reality: a few well chosen alarms beat a wall of graphs that nobody watches at 3 AM.
- Reality: CloudWatch works for on premises servers too, through the agent and an IAM user or role.
- Reality: the free tier is enough to learn and to monitor a small production app.

**❌ Cons**

- Myth: CloudWatch shows every number about an instance by default.
- Myth: more dashboards means better monitoring.
- Myth: CloudWatch only works for resources inside AWS.
- Myth: you need a paid tool like Datadog before you can monitor anything.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assuming memory is monitored | Out of memory crashes with no warning | Install the agent and collect mem_used_percent |
| Looking in the wrong Region | Console shows no metrics, you think nothing is sent | Switch to the Region where the resource runs |
| Log groups with Never expire | Log storage cost grows every month | Set retention, for example 30 or 90 days |
| Alarms with no action | Alarm goes red and nobody is told | Attach an SNS topic that reaches a real person |
| Only alarming on Average | One hot instance hides in the fleet average | Use Maximum or alarm per instance for saturation |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is CloudWatch used for? | Metrics, logs, alarms, dashboards, plus features like Container Insights and Synthetics |
| Why can't you see EC2 memory by default? | Memory lives inside the guest OS; install the CloudWatch agent with an IAM role |
| Basic vs detailed monitoring? | 5 minute free data versus 1 minute paid data, and why alarms react faster with 1 minute |
| What are the alarm states? | OK, ALARM, INSUFFICIENT_DATA, and what an alarm can trigger |
| How do you control CloudWatch cost? | Log retention, fewer debug logs, careful custom metric dimensions |

#### A weak answer and a strong one

> CloudWatch is the AWS tool for monitoring. It shows CPU graphs and you can set alerts.

> CloudWatch collects metrics and logs from AWS services, from the CloudWatch agent and from my own code, then I use dashboards to see them and alarms to act on them. EC2 does not report memory, so I install the agent with CloudWatchAgentServerPolicy and collect mem_used_percent. On my last project an alarm on Maximum memory across the Auto Scaling group with an SNS action caught a memory leak 3 minutes after it started.

The strong answer names the data sources, explains the memory gap that interviewers love to probe, and ends with a real alarm design.

---

## 11. Try This Today

Everything here fits in the AWS free tier. Budget about 30 minutes.

- **Launch:** a `t3.micro` or `t2.micro` Amazon Linux 2023 instance with an IAM role that has `CloudWatchAgentServerPolicy`.
- **Read built in metrics:** run `aws cloudwatch list-metrics --namespace AWS/EC2` and find your instance ID.
- **Install the agent:** use the JSON config from section 5, start it, and wait for `mem_used_percent` to appear under `CWAgent`.
- **Build a dashboard:** add CPU from `AWS/EC2` and memory from `CWAgent` side by side.
- **Clean up:** terminate the instance and delete the dashboard and log group so nothing keeps billing.

---

## 12. Key Takeaways

- CloudWatch is the AWS monitoring service for metrics, logs, alarms and dashboards, and it works per Region.
- Data comes from AWS services automatically, from the CloudWatch agent, and from your own code.
- EC2 does not report memory or disk space used; the CloudWatch agent fills that gap.
- Basic monitoring gives 5 minute data for free; detailed monitoring gives 1 minute data for a fee.
- An alarm without an action is just a red light; connect it to SNS or Auto Scaling.
- Next up is **CloudWatch Metrics**, which explains namespaces, dimensions, statistics, periods and custom metrics in depth.
