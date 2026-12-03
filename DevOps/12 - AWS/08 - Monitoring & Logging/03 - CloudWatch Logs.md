# CloudWatch Logs

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudwatch-logs

Tara was a backend engineer at a digital lending startup in Chennai. The payout service, which sends approved loan money to customers' bank accounts, ran as 24 tasks on ECS Fargate. On a Friday evening, 312 disbursals failed with a vague "processing error" on the app, and customers who had already been told their loan was approved started calling support.

Tara opened the ECS console to read the logs and found nothing useful. The task definition had no log configuration, and Fargate had already replaced several of the failing tasks during deployments, taking their output with them. It took three hours of reproducing requests in staging to find the cause: one partner bank's API had changed an IFSC validation rule. The fix was a one line change. Finding it was the expensive part. The team needed every log line in one durable, searchable place, and that place is **CloudWatch Logs**.

![Map of this topic. A black header node labelled CloudWatch Logs points to six parts. Groups and streams: how logs are organised. Getting logs in: Lambda, ECS and the EC2 agent. Retention and classes: control the bill. Logs Insights: query millions of lines. Metric filters: turn log lines into metrics. Interview questions: what they really ask.](../images/aws-cloudwatch-logs/1796023459452-643557463.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CloudWatch Logs Is

> 💡 **In one line**
> 
> CloudWatch Logs is the AWS service that collects log lines from your applications and AWS services, stores them durably in log groups outside the servers that wrote them, and lets you search, query, alert on and forward them.

The important part is *outside the servers*. A container, Lambda environment or EC2 instance can disappear at any time. Once a line reaches CloudWatch Logs, it stays for as long as the retention setting says, no matter what happens to the machine that wrote it.

In the previous topic, metrics told Yuvan that something was slow. Logs answer the next question: which request, which customer, which error message, at what exact time.

---

## 2. Log Groups, Log Streams and Log Events

CloudWatch Logs organises everything in three levels.

![Hierarchy of CloudWatch Logs from top to bottom. At the top, highlighted in yellow, is the log group /ecs/payout-api with retention of 30 days. It contains two log streams, ecs/payout-api/task 3f9c and ecs/payout-api/task 8b21, one per task. Each stream holds log events, shown in black, where every event is a timestamp plus a message.](../images/aws-cloudwatch-logs/1796023460261-815615449.png)

*Settings live on the group. Each source writes its own stream. Events are the actual lines.*

| Level | What it is | Example |
|---|---|---|
| Log group | A container for one app or service; retention, encryption and filters are set here | /ecs/payout-api, /aws/lambda/kyc-check |
| Log stream | The sequence of events from one source, such as one task or one instance | ecs/payout-api/3f9c1a2b8d6e4f0a9b7c5d3e1f2a4b6c |
| Log event | One line: a timestamp and a message | {"level":"error","event":"PAYOUT_FAILED"} |

You almost never think about individual streams. You search a whole group, or several groups, and filter by time and content.

---

## 3. Getting Logs Into CloudWatch

| Source | How logs arrive | Default log group |
|---|---|---|
| Lambda | Automatically, if the execution role can write logs | /aws/lambda/FUNCTION_NAME |
| ECS and Fargate | The awslogs log driver in the task definition | Whatever you set in awslogs-group |
| EC2 and on premises | The CloudWatch agent tails files | Whatever you set in the agent config |
| EKS | Fluent Bit, or the CloudWatch Observability add on | /aws/containerinsights/CLUSTER/application |
| AWS services | VPC Flow Logs, Route 53 resolver logs, API Gateway access logs and others | A group you choose when you turn them on |

Tara's fix started with the missing piece in the task definition. This is the container definition fragment that sends everything the app prints to stdout and stderr into CloudWatch.

```json
{
  "name": "payout-api",
  "image": "123456789012.dkr.ecr.ap-south-1.amazonaws.com/payout-api:2.14.0",
  "essential": true,
  "logConfiguration": {
    "logDriver": "awslogs",
    "options": {
      "awslogs-group": "/ecs/payout-api",
      "awslogs-region": "ap-south-1",
      "awslogs-stream-prefix": "ecs",
      "awslogs-create-group": "true"
    }
  }
}
```

*Part of containerDefinitions in the ECS task definition. The task execution role needs logs:CreateLogStream and logs:PutLogEvents, plus logs:CreateLogGroup for the create group option.*

- **awslogs-group:** the log group the lines go to.
- **awslogs-stream-prefix:** makes stream names like `ecs/payout-api/TASK_ID`, so every task gets its own stream.
- **awslogs-create-group:** creates the group on first start if it does not exist.

> **Note**
> 
> Log as JSON, one object per line. CloudWatch Logs Insights discovers JSON fields automatically, so `level`, `event` and `bankCode` become fields you can filter and count without writing any parsing rules.

---

## 4. Retention and Log Classes: Controlling the Bill

New log groups are created with retention set to **Never expire**. That is the single biggest reason CloudWatch bills creep up. When Tara checked, an old KYC Lambda group had been collecting debug logs for two years.

```bash
aws logs describe-log-groups \
  --query 'logGroups[].[logGroupName,retentionInDays,storedBytes]' \
  --output table
```

*Lists each group with its retention in days and stored size in bytes.*

```plaintext
-------------------------------------------------------
|                  DescribeLogGroups                  |
+--------------------------+--------+-----------------+
|  /aws/lambda/kyc-check   |  None  |  1932735283200  |
|  /ecs/payout-api         |  30    |  48318382080    |
|  /ecs/loan-api           |  90    |  21474836480    |
+--------------------------+--------+-----------------+
```

`None` means never expire, and 1932735283200 bytes is about 1.9 TB of debug lines nobody would read again. One command fixed it.

```bash
aws logs put-retention-policy \
  --log-group-name /aws/lambda/kyc-check \
  --retention-in-days 30
```

*Allowed values are fixed, such as 1, 3, 7, 14, 30, 60, 90, 180, 365 and longer. Older events are deleted automatically.*

Log groups also have a **log class**, chosen when the group is created and fixed after that.

|  | Standard | Infrequent Access |
|---|---|---|
| Ingestion price | Full price | Lower price per GB |
| Logs Insights queries | Yes | Yes |
| Metric filters, Live Tail, EMF metrics | Yes | Not supported |
| Good for | App logs you alert on and debug daily | Audit or compliance logs you rarely query |

---

## 5. Reading Logs From the Terminal

For a quick look, `aws logs tail` is the closest thing to `tail -f` on a server.

```bash
aws logs tail /ecs/payout-api --since 15m --follow \
  --filter-pattern '{ $.event = "PAYOUT_FAILED" }'
```

*`--since 15m` starts 15 minutes back, `--follow` keeps streaming, and the JSON filter pattern matches only failed payouts.*

Output from the payout account; IDs and times will differ for you.

```plaintext
2026-11-21T13:42:07.318000+00:00 ecs/payout-api/3f9c1a2b8d6e4f0a9b7c5d3e1f2a4b6c {"level":"error","event":"PAYOUT_FAILED","loanId":"LN-204871","bankCode":"HDFC","reason":"IFSC_FORMAT_REJECTED","latencyMs":412}
2026-11-21T13:42:09.951000+00:00 ecs/payout-api/8b21d7e04c9f4a1b8e6d2c0f5a3b7e91 {"level":"error","event":"PAYOUT_FAILED","loanId":"LN-204874","bankCode":"HDFC","reason":"IFSC_FORMAT_REJECTED","latencyMs":388}
```

Each line shows the timestamp, the stream it came from and the original message. The console's **Live Tail** view does the same thing in the browser, with highlighting.

---

## 6. Logs Insights: Asking Questions of Your Logs

Tailing works for a few lines. For "how many payouts failed in the last hour, grouped by bank and reason" you need **CloudWatch Logs Insights**, a query language that scans one or many log groups in seconds. It also accepts OpenSearch PPL and SQL, but the native syntax below is what most teams use.

```plaintext
fields @timestamp, loanId, bankCode, reason
| filter event = "PAYOUT_FAILED"
| stats count(*) as failures by bankCode, reason
| sort failures desc
| limit 10
```

*A Logs Insights query. Each command is joined by a pipe, just like a shell.*

- **fields:** picks the fields to show; `@timestamp` and `@message` always exist.
- **filter:** keeps only matching events, here failed payouts.
- **stats:** aggregates, here a count grouped by bank and reason. `bin(5m)` groups by time instead.
- **sort and limit:** show the worst offenders first.

Run over the Friday evening window, the result answered three hours of guessing in about four seconds.

```plaintext
bankCode   reason                  failures
HDFC       IFSC_FORMAT_REJECTED    309
ICICI      GATEWAY_TIMEOUT         2
SBI        GATEWAY_TIMEOUT         1
```

Logs Insights is billed by the amount of data scanned, so always narrow the time range and pick only the log groups you need.

---

## 7. Metric Filters and Subscription Filters

Searching logs after customers complain is still too late. A **metric filter** watches every incoming line and turns matches into a CloudWatch metric that an alarm can watch.

```bash
aws logs put-metric-filter \
  --log-group-name /ecs/payout-api \
  --filter-name payout-failed \
  --filter-pattern '{ $.event = "PAYOUT_FAILED" }' \
  --metric-transformations \
    metricName=PayoutFailures,metricNamespace=Payout,metricValue=1,defaultValue=0
```

*Each matching line adds 1 to Payout/PayoutFailures. defaultValue=0 reports zero when nothing matches, so the graph has no gaps.*

A **subscription filter** forwards matching events in near real time to another service: a Lambda function, Kinesis Data Streams or Amazon Data Firehose, which can deliver into S3, OpenSearch Service or a SIEM. A log group can have up to two of them.

![Flow of a log line, in two rows. Top row: the app writes JSON to stdout. The awslogs driver ships each line. It lands in the log group /ecs/payout-api, highlighted in yellow. An arrow leads from the log group to a second row of three things that read from it: Logs Insights to ask questions later; a metric filter, highlighted in yellow, that produces the PayoutFailures count; and a subscription filter, shown in black, that streams events to Firehose.](../images/aws-cloudwatch-logs/1796023461080-609635222.png)

*One log group, three ways to use it: query it, count it, or stream it somewhere else.*

| Need | Best tool | Why |
|---|---|---|
| Watch lines arrive right now | aws logs tail or Live Tail | Real time, no query to write |
| Answer a question across hours of logs | Logs Insights | Fields, filters and stats in seconds |
| Get paged when an error pattern appears | Metric filter plus an alarm | Turns lines into a number you can alarm on |
| Send logs to S3, a SIEM or another account | Subscription filter | Near real time streaming |

---

## 8. Tara's Next Failure, Handled Properly

Three weeks later another partner bank had a bad hour. This time the setup was in place.

1. **6:02 PM:** payouts to one bank start failing, and each failure prints a JSON line with `event`, `bankCode` and `reason`.
2. **6:05 PM:** the `payout-failed` metric filter has counted 40 failures, and an alarm on `PayoutFailures` pages Tara.
3. **6:07 PM:** the Logs Insights query groups failures by bank and reason: all from one bank, all `GATEWAY_TIMEOUT`.
4. **6:10 PM:** Tara switches that bank's payouts to the retry queue and posts the exact numbers to the partner team.
5. **6:40 PM:** the bank recovers, the queue drains, and every customer receives the money the same evening.

> 💡 **What changed**
> 
> The bug was in someone else's system both times. The difference was that every line now outlived its container, was structured as JSON, was counted by a metric filter and could be queried in seconds. Eight minutes to a clear answer instead of three hours.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Fargate keeps no logs for you; without a log driver the output is lost with the task.
- Reality: new groups never expire by default, so retention must be set on purpose.
- Reality: Logs Insights finds structured JSON fields automatically, no regex needed.
- Reality: metric filters only count lines that arrive after the filter is created.

**❌ Cons**

- Myth: ECS saves container logs somewhere automatically.
- Myth: CloudWatch cleans up old logs on its own.
- Myth: you must write complex parsing rules before you can query logs.
- Myth: a new metric filter will count last week's errors too.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No logConfiguration in the task definition | Logs vanish when the task stops | Use the awslogs driver or FireLens |
| Leaving Never expire | Storage grows forever, bill grows with it | Set retention on every group, ideally in Terraform |
| Plain text logs | Hard to filter and count | One JSON object per line |
| Querying all groups over 30 days | Slow queries and a big scanned data bill | Narrow the time range and groups |
| Logging secrets and full card or Aadhaar numbers | Sensitive data spread to everyone with log access | Mask fields in code; consider data protection policies |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Log group vs log stream? | Group holds settings for one app; each source writes its own stream |
| How do ECS Fargate logs reach CloudWatch? | awslogs driver in logConfiguration, execution role permissions |
| How do you control log cost? | Retention per group, less debug logging, Infrequent Access class, narrow queries |
| How do you alert on an error in logs? | Metric filter to a metric, then a CloudWatch alarm on it |
| How do you send logs to S3 or a SIEM? | Subscription filter to Firehose, or an export task for one off copies |

#### A weak answer and a strong one

> CloudWatch Logs stores logs, and I search them in the console when something breaks.

> Each service gets its own log group with a retention policy, and every task or instance writes its own stream. Our ECS tasks use the awslogs driver and log one JSON object per line, so Logs Insights can group failures by fields in seconds. For known failure patterns I add a metric filter with a default value of 0 and alarm on it, and a subscription filter to Firehose copies audit logs to S3.

The strong answer covers structure, ingestion, cost and alerting, and shows the candidate has run this in production.

---

## 11. Try This Today

This fits in the free tier, which covers 5 GB of log data a month. Budget 25 minutes.

- **Create a Lambda:** a hello world Python function in the console; run a test event three times.
- **Find its logs:** open the `/aws/lambda/FUNCTION_NAME` group and look at the streams.
- **Tail it:** run `aws logs tail /aws/lambda/FUNCTION_NAME --since 1h`.
- **Query it:** in Logs Insights run `fields @timestamp, @message | sort @timestamp desc | limit 20`.
- **Set retention:** use `put-retention-policy` with 7 days, then delete the function and group when done.

---

## 12. Key Takeaways

- CloudWatch Logs keeps log lines in log groups, outside the servers and containers that wrote them.
- Groups hold settings like retention; each source writes its own stream of events.
- Lambda sends logs automatically; ECS needs the awslogs driver; EC2 needs the CloudWatch agent.
- New groups never expire by default, so set retention on every group.
- Logs Insights answers questions in seconds, metric filters turn lines into numbers, and subscription filters stream logs elsewhere.
- Next up is **CloudWatch Alarms**, which shows how to turn metrics like PayoutFailures into pages that reach the right person at the right time.
