# CloudTrail

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudtrail

Advik was the only DevOps engineer at an edtech startup in Pune. Every weekday at 7 PM, about 18,000 students joined live maths classes through the company's API, which ran on AWS in the Mumbai region. One Friday at 7:01 PM the app stopped loading. Advik found the cause in four minutes: the inbound rule allowing port 443 on the load balancer's security group had simply vanished. Advik added it back, and classes resumed after 26 minutes of panic in every parent WhatsApp group.

The harder question came on Monday. The CTO asked who had removed the rule, and six engineers in a meeting room all said the same thing: not me. Nobody was lying on purpose. Nobody knew. The team had never looked at the one AWS service that writes down every API call in the account. That afternoon Advik opened CloudTrail for the first time, and within ten minutes the mystery had a name, a timestamp and an IP address.

![Map of this topic. At the top is a black header node, CloudTrail, pointing to six parts. What it records, management, data and Insights events. Event history, 90 days with zero setup. Protecting the logs, validation and a log archive. Reading an event, who, what, when and where. Trails and alerts, S3, CloudWatch and EventBridge. And interview questions, what they really ask.](../images/aws-cloudtrail/1796033182924-975400135.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CloudTrail Actually Is

> 💡 **In one line**
> 
> AWS CloudTrail records the API calls made in your AWS account, whether from the console, the CLI, an SDK or another AWS service, and stores each one as an event that says who did what, to which resource, when and from where.

Everything in AWS is an API call. Clicking *Launch instance* in the console calls `RunInstances`. Removing a firewall rule calls `RevokeSecurityGroupIngress`. Even a Lambda function writing to DynamoDB is an API call. CloudTrail sits on that layer and keeps a record, which makes it the audit log of your whole AWS account.

CloudTrail is on by default for every account. Without any setup you get **event history**: the last 90 days of management events, per region, searchable in the console or CLI. For anything longer, for data events, or for alerts, you create a **trail** that delivers events to an S3 bucket.

> CloudWatch tells you what your systems are doing. CloudTrail tells you what people and services did to your AWS account.

---

## 2. The Kinds of Events It Records

Not every call is recorded the same way. CloudTrail splits events into categories, and the category decides whether it is logged by default and what it costs.

| Event type | Examples | Logged by default? | Rough cost |
|---|---|---|---|
| Management events | CreateBucket, RunInstances, AttachRolePolicy, ConsoleLogin | Yes, in event history and the first copy in trails | First copy free |
| Data events | S3 GetObject and PutObject, Lambda Invoke, DynamoDB item calls | No, you opt in per resource | About $0.10 per 100,000 events |
| Insights events | Unusual spikes in API call or error rates | No, you enable it on a trail | Charged per events analysed |
| Network activity events | API calls passing through a VPC endpoint | No, you opt in | Charged like data events |

Management events are the control plane: creating, changing and deleting resources and settings. Data events are the high volume data plane, so a busy S3 bucket can produce millions a day. That is why they are off by default. Prices change, so check the CloudTrail pricing page before you switch on data events for a big bucket.

---

## 3. How Events Flow Through CloudTrail

Every call lands in CloudTrail first. From there it can go to three places, and a mature setup uses all three.

![How CloudTrail events flow, top to bottom. API calls from the console, CLI, SDKs and AWS services go into CloudTrail, highlighted in yellow, which turns each call into an event. From CloudTrail, events go three ways: event history with 90 days of management events, an organization trail covering all regions and all accounts highlighted in yellow, and EventBridge where rules match events live. The organization trail then delivers to an S3 log archive with gzipped JSON kept for years, shown in black, and to CloudWatch Logs for metric filters and alarms.](../images/aws-cloudtrail/1796033184071-842611318.png)

*Event history is free and automatic. Trails and EventBridge rules are what you add for real production use.*

- **Event history:** free, automatic, 90 days, management events only, one region at a time.
- **Trail:** a configuration that delivers events as gzipped JSON files to S3, usually within about 5 minutes of the call. A multi region trail covers every region, and an organization trail covers every account in AWS Organizations.
- **CloudWatch Logs:** an optional second destination for the trail, so you can build metric filters and alarms on events.
- **EventBridge:** receives management events as `AWS API Call via CloudTrail` events, so a rule can react within seconds.

---

## 4. Finding Who Did It With Event History

This is exactly what Advik ran on Monday. Event history can filter by one attribute at a time, such as event name, user name or resource name. The output below is from a laptop in India, so the CLI shows times in IST.

```bash
aws cloudtrail lookup-events \
  --region ap-south-1 \
  --lookup-attributes AttributeKey=ResourceName,AttributeValue=sg-0a1b2c3d4e5f67890 \
  --start-time 2026-11-13T12:00:00Z \
  --end-time 2026-11-13T14:00:00Z \
  --query 'Events[].[EventTime,EventName,Username]' \
  --output text
```

*Search two hours of event history for every call that touched the security group.*

```plaintext
2026-11-13T19:04:52+05:30	AuthorizeSecurityGroupIngress	advik.rao
2026-11-13T19:01:07+05:30	RevokeSecurityGroupIngress	deploy-bot
```

Two lines solved it. Advik added the rule back at 7:04 PM, and three minutes earlier `deploy-bot`, the IAM user used by Jenkins, had removed it. Each event also carries a full JSON record in its `CloudTrailEvent` field. Here is a trimmed version of that record:

```json
{
  "eventVersion": "1.11",
  "userIdentity": {
    "type": "IAMUser",
    "arn": "arn:aws:iam::412398765432:user/deploy-bot",
    "accountId": "412398765432",
    "accessKeyId": "AKIA5EXAMPLEKEY12345",
    "userName": "deploy-bot"
  },
  "eventTime": "2026-11-13T13:31:07Z",
  "eventSource": "ec2.amazonaws.com",
  "eventName": "RevokeSecurityGroupIngress",
  "awsRegion": "ap-south-1",
  "sourceIPAddress": "13.233.41.87",
  "userAgent": "aws-cli/2.22.0 Python/3.12.6 Linux/6.8.0-1021-aws",
  "requestParameters": {
    "groupId": "sg-0a1b2c3d4e5f67890",
    "ipPermissions": {
      "items": [
        { "ipProtocol": "tcp", "fromPort": 443, "toPort": 443 }
      ]
    }
  },
  "readOnly": false,
  "eventType": "AwsApiCall",
  "managementEvent": true,
  "eventCategory": "Management"
}
```

*The fields you read first: userIdentity, eventName, eventTime, sourceIPAddress and requestParameters. Event times inside the record are always UTC.*

The `sourceIPAddress` matched the Elastic IP of the Jenkins server. The user agent showed the AWS CLI on Linux. A nightly cleanup job meant to remove stale rules from staging security groups had a wrong tag filter and matched production too.

![Investigation flow in two rows. First row, left to right: the outage, the port 443 rule is gone. Then lookup-events, filtering by the group ID. Then the event itself, the revoke ingress call RevokeSecurityGroupIngress, highlighted in yellow. Second row: userIdentity and IP show deploy-bot calling from the Jenkins server, highlighted in yellow, which leads to the root cause in black, a buggy cleanup script.](../images/aws-cloudtrail/1796033185735-994349815.png)

*From symptom to root cause using nothing but CloudTrail fields.*

---

## 5. Creating a Proper Trail

Event history saved Advik once, but it has limits: 90 days, management events only, and nothing you can alert on. The fix is a multi region organization trail that writes to a dedicated bucket. This Terraform is trimmed: the bucket, KMS key, log group and IAM role are defined in the same module.

```hcl
resource "aws_cloudtrail" "org" {
  name                          = "org-audit-trail"
  s3_bucket_name                = aws_s3_bucket.trail.id
  is_multi_region_trail         = true
  is_organization_trail         = true
  include_global_service_events = true
  enable_log_file_validation    = true
  kms_key_id                    = aws_kms_key.trail.arn
  cloud_watch_logs_group_arn    = "${aws_cloudwatch_log_group.trail.arn}:*"
  cloud_watch_logs_role_arn     = aws_iam_role.trail_to_cwl.arn

  event_selector {
    read_write_type           = "All"
    include_management_events = true

    data_resource {
      type   = "AWS::S3::Object"
      values = ["${aws_s3_bucket.certificates.arn}/"]
    }
  }
}
```

*One trail for all regions and accounts, with log file validation, KMS encryption, a copy in CloudWatch Logs and S3 data events for one sensitive bucket only.*

CloudTrail can only write to the bucket if the bucket policy allows it. For an organization trail, files land under both the account ID and the organization ID prefix.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AWSCloudTrailAclCheck",
      "Effect": "Allow",
      "Principal": { "Service": "cloudtrail.amazonaws.com" },
      "Action": "s3:GetBucketAcl",
      "Resource": "arn:aws:s3:::shiksha-cloudtrail-logs",
      "Condition": {
        "StringEquals": { "aws:SourceArn": "arn:aws:cloudtrail:ap-south-1:412398765432:trail/org-audit-trail" }
      }
    },
    {
      "Sid": "AWSCloudTrailWrite",
      "Effect": "Allow",
      "Principal": { "Service": "cloudtrail.amazonaws.com" },
      "Action": "s3:PutObject",
      "Resource": [
        "arn:aws:s3:::shiksha-cloudtrail-logs/AWSLogs/412398765432/*",
        "arn:aws:s3:::shiksha-cloudtrail-logs/AWSLogs/o-a1b2c3d4e5/*"
      ],
      "Condition": {
        "StringEquals": {
          "s3:x-amz-acl": "bucket-owner-full-control",
          "aws:SourceArn": "arn:aws:cloudtrail:ap-south-1:412398765432:trail/org-audit-trail"
        }
      }
    }
  ]
}
```

*The aws:SourceArn condition makes sure only this trail, not any CloudTrail trail anywhere, can write here.*

After `terraform apply`, confirm the trail is really logging:

```bash
aws cloudtrail get-trail-status --name org-audit-trail \
  --query '{Logging:IsLogging,LastDelivery:LatestDeliveryTime,LastError:LatestDeliveryError}'
```

```plaintext
{
    "Logging": true,
    "LastDelivery": "2026-11-17T11:42:18.517000+05:30",
    "LastError": null
}
```

---

## 6. Alerting the Moment Something Risky Happens

Logs nobody reads do not prevent the next outage. Advik wanted a Slack message within a minute of anyone touching a production security group. An EventBridge rule with this event pattern does it, sending matches to an SNS topic that feeds Slack through Amazon Q Developer in chat applications, the service formerly called AWS Chatbot.

```json
{
  "source": ["aws.ec2"],
  "detail-type": ["AWS API Call via CloudTrail"],
  "detail": {
    "eventSource": ["ec2.amazonaws.com"],
    "eventName": [
      "AuthorizeSecurityGroupIngress",
      "RevokeSecurityGroupIngress",
      "ModifySecurityGroupRules"
    ]
  }
}
```

*EventBridge pattern matching security group changes. Create the rule in the region where the calls happen; IAM calls arrive in us-east-1.*

Common alerts teams build the same way: any use of the root user, `ConsoleLogin` failures, `StopLogging` or `DeleteTrail` on CloudTrail itself, IAM policy changes, and KMS key deletion scheduling.

> 💡 **Protect the log itself**
> 
> An attacker with admin rights will try to stop CloudTrail first, so the audit trail must live where they cannot reach it. Send logs to a separate log archive account, enable log file validation, turn on S3 Object Lock or at least versioning on that bucket, and alert on StopLogging and DeleteTrail. Member accounts cannot modify an organization trail at all, which is one more reason to use one.

---

## 7. Proving the Logs Were Not Touched

With log file validation on, CloudTrail writes a signed digest file every hour that holds hashes of the log files it delivered. Months later, during an audit or a legal dispute, you can prove nothing was edited or deleted. The output below is from a trail in ap-south-1; your counts will differ.

```bash
aws cloudtrail validate-logs \
  --trail-arn arn:aws:cloudtrail:ap-south-1:412398765432:trail/org-audit-trail \
  --start-time 2026-11-01T00:00:00Z
```

```plaintext
Validating log files for trail arn:aws:cloudtrail:ap-south-1:412398765432:trail/org-audit-trail between 2026-11-01T00:00:00Z and 2026-11-30T06:12:40Z

Results requested for 2026-11-01T00:00:00Z to 2026-11-30T06:12:40Z
Results found for 2026-11-01T00:00:00Z to 2026-11-30T05:31:07Z:

702/702 digest files valid
18432/18432 log files valid
```

If someone had edited a log file, the line would read `INVALID: hash value doesn't match` for that file, and a deleted file shows up as `INVALID: not found`.

---

## 8. Common Myths

**✅ Pros**

- Reality: event history covers only 90 days of management events. A trail is needed for anything longer.
- Reality: S3 object reads and Lambda invocations are data events, and they are off until you enable them.
- Reality: CloudTrail shows who called an API. It does not show what happened inside your app or OS.
- Reality: a trail with only management events costs little beyond S3 storage for most small accounts.

**❌ Cons**

- Myth: CloudTrail keeps every event forever without any setup.
- Myth: CloudTrail already shows who downloaded each file from S3.
- Myth: CloudTrail logs SSH sessions and commands run on EC2.
- Myth: turning on a trail will blow up the AWS bill.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trail in one region only | Activity in other regions, like a crypto miner in us-east-1, goes unseen | Use a multi region trail, ideally an organization trail |
| Logs in the same account as the workload | An admin or attacker can delete them | Send them to a separate log archive account |
| Data events on every bucket | Millions of events and a surprise bill | Enable data events only on sensitive buckets |
| No validation on the trail | You cannot prove logs were not altered | Set enable_log_file_validation to true |
| Shared IAM users like deploy-bot | Events show a bot, not which job or person | Use roles with clear session names per pipeline |

---

## 10. Interview Questions on This Topic

CloudTrail comes up in AWS DevOps and cloud security interviews, often as an incident scenario.

| Question | What a strong answer includes |
|---|---|
| CloudTrail vs CloudWatch? | API audit log of actions versus metrics, logs and alarms about system behaviour |
| Management vs data events? | Control plane changes logged by default versus high volume data plane calls you opt into |
| How long are events kept? | 90 days in event history; as long as you want in S3 with a trail |
| How do you stop tampering? | Log archive account, validation digests, Object Lock, org trail, alerts on StopLogging |
| A resource was deleted. How do you find who? | lookup-events by resource or event name, then userIdentity, sourceIPAddress and time |

#### A weak answer and a strong one

> CloudTrail is a logging service that logs everything that happens in AWS.

> CloudTrail records API calls as events with the identity, time, source IP and parameters. Event history gives 90 days of management events for free, and for production I use a multi region organization trail into a separate log archive bucket with validation and KMS. Data events are opt in for sensitive buckets only. I also send security group and IAM changes to EventBridge so we hear about them in Slack within a minute. That setup is how we traced a deleted security group rule to a Jenkins cleanup script.

The strong answer shows limits, cost awareness, tamper protection and a real investigation, which is what interviewers probe next.

---

## 11. Advik's Fix, Step by Step

Here is what Advik shipped over the following week. The same Friday problem would now be caught within a minute.

1. **Fix the script:** correct the tag filter in the Jenkins cleanup job and test it against staging only.
2. **Replace the shared user:** move Jenkins to an IAM role so every session name shows the job that ran.
3. **Create the trail:** one multi region organization trail with validation and KMS, written to a log archive account.
4. **Add alerts:** EventBridge rules for security group changes, root user activity and StopLogging, all going to Slack.
5. **Set retention:** an S3 lifecycle rule that moves logs to Glacier Flexible Retrieval after 90 days and keeps them for seven years.
6. **Practise:** run `validate-logs` monthly and walk the team through one lookup so everyone can do it.

Three weeks later someone deleted a staging RDS snapshot by mistake. This time the Slack alert named the role and the job within 40 seconds, and the conversation took two minutes instead of a tense Monday meeting.

#### Try This Today

- **Look at your own history:** open CloudTrail, then Event history, in your free tier account and filter by Event name `ConsoleLogin`. Read the userIdentity and sourceIPAddress of your own logins.
- **Run the CLI:** use `aws cloudtrail lookup-events --max-results 5` and pick apart one CloudTrailEvent field.
- **Create one trail:** a single multi region trail with management events only. The first copy is free; you pay only a few rupees of S3 storage.
- **Clean up:** delete the trail and empty the bucket if you do not want to keep it.

---

## 12. Key Takeaways

- CloudTrail records AWS API calls as events: who, what, which resource, when and from which IP.
- Event history is free and automatic but holds only 90 days of management events per region.
- Production accounts need a multi region organization trail into a separate, protected log archive.
- Data events are opt in and high volume; enable them only where you need them.
- EventBridge rules on CloudTrail events turn the audit log into live alerts.
- Next up is **AWS Config**, which records how each resource's configuration changes over time and checks it against your rules.
