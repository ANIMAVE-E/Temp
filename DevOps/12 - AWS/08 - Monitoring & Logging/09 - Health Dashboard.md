# Health Dashboard

*AWS › Monitoring & Logging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-health-dashboard

Esha was the only site reliability engineer at an edtech startup in Noida that ran online mock tests for JEE aspirants. The test engine ran on a single m5.xlarge EC2 instance in the Mumbai region. It was meant to move into an Auto Scaling group "next sprint" for about eight months.

One Sunday at 10:05 AM, twenty minutes into a full length mock test with 8,000 students logged in, the instance stopped. No deploy, no traffic spike, nothing in the app logs. Esha spent 25 minutes checking the code, the database and the load balancer before finding the real reason in the AWS console: an EC2 **scheduled retirement**. AWS had found a problem with the underlying hardware and had sent a notice two weeks earlier, to the root account email. That email was the founder's old personal Gmail, which nobody read. The test was down for 47 minutes, support got about 1,200 angry tickets, and the company gave every affected student a free month.

AWS had told them. They just were not listening in the right place. That place is the AWS Health Dashboard, and this lesson is about using it properly.

![Map of this topic. A black header node, AWS Health Dashboard, points to six parts. What it is, AWS telling you first. Alerts by EventBridge, Health events sent to Slack. Two views, service health and account health. Us or AWS, the incident check. Event types, issues and scheduled changes. And interview questions, what they really ask.](../images/aws-health-dashboard/1796023509979-46950518.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Health Dashboard Actually Is

> 💡 **In one line**
> 
> The AWS Health Dashboard is where AWS reports the health of its own services and, more importantly, the outages, scheduled maintenance and account notices that affect your specific resources, along with which resources are affected and what to do.

Every other tool in this module watches things *inside* your account: CloudWatch metrics, logs, X-Ray traces. AWS Health is different. It is AWS telling you about AWS: a degraded host under your EC2 instance, an RDS maintenance window, a Lambda runtime reaching end of support, an ACM certificate that cannot renew, or a regional problem with a service you use.

Older courses call these the Service Health Dashboard and the Personal Health Dashboard. AWS merged both into the single **AWS Health Dashboard**, so use that name in interviews.

---

## 2. Two Views: Service Health and Your Account Health

|  | Service health | Your account health |
|---|---|---|
| Who can see it | Anyone, no login needed | Only signed in users of your account |
| What it shows | Public status of every AWS service in every Region | Events that affect your resources, with affected resource IDs |
| Typical use | "Is S3 in Mumbai having a problem right now?" | "Which of my instances are scheduled for retirement?" |
| Tabs you see | Open and recent issues, service history | Open and recent issues, scheduled changes, other notifications, event log |
| Automation | RSS feeds per service | EventBridge events and the AWS Health API |

The public page is at `health.aws.amazon.com/health/status`. Your account view is in the console under AWS Health, and a small bell icon in the console header also shows open account events. For daily DevOps work, the account view is the one that matters: a public page saying "EC2 is fine in Mumbai" says nothing about the one host your instance sits on.

---

## 3. Event Types and What They Mean

Every Health event has a category, a status and a scope. Learning these three fields makes the dashboard, the API and the EventBridge events all easy to read.

| Field | Values | What it tells you |
|---|---|---|
| eventTypeCategory | issue, scheduledChange, accountNotification, investigation | Is AWS broken, planning work, telling you something, or still looking into a problem |
| statusCode | open, upcoming, closed | Happening now, scheduled for the future, or finished |
| eventScopeCode | PUBLIC, ACCOUNT_SPECIFIC, NONE | Affects everyone in a Region, or your specific resources |
| eventTypeCode | for example AWS_EC2_INSTANCE_RETIREMENT_SCHEDULED | The exact kind of event, useful in filters |

Some events you will see in real accounts: EC2 instance retirement and system reboot maintenance, RDS and ElastiCache maintenance, EBS volume issues, Lambda runtime deprecation notices, and expiring or failed ACM certificate renewals. Scheduled changes usually arrive days or weeks ahead, which is exactly the warning Esha missed.

![How AWS Health reaches you, from top to bottom. AWS detects or plans something, such as an outage, a retirement or maintenance. This becomes an AWS Health event, highlighted in yellow, which can be an issue, a scheduled change or a notice. The event goes three ways: the Health Dashboard in the console for every account, EventBridge with source aws.health for every account, and the Health API, which needs Business support or higher. From EventBridge an arrow leads to a black node: SNS, Slack and tickets, so the team knows in minutes.](../images/aws-health-dashboard/1796023510613-77316937.png)

*The same event shows up in three places. EventBridge is the one that pushes it to your team.*

---

## 4. Reading Health Events from the CLI

The AWS Health API lets scripts list events and the resources they affect. Two things to know before you try it. First, it needs a Business level or higher AWS Support plan; on Basic or Developer support the call fails with `SubscriptionRequiredException`. Second, it is a global service served from `us-east-1`, so you pass that Region even when your resources are in Mumbai.

```bash
aws health describe-events \
  --region us-east-1 \
  --filter '{"eventStatusCodes":["open","upcoming"],"eventTypeCategories":["scheduledChange"]}' \
  --query 'events[].{Type:eventTypeCode,Region:region,Start:startTime,Status:statusCode,Arn:arn}'
```

*Lists open and upcoming scheduled changes for the account.*

On an account with Business support, the output looks like this; your events will differ.

```plaintext
[
    {
        "Type": "AWS_EC2_INSTANCE_RETIREMENT_SCHEDULED",
        "Region": "ap-south-1",
        "Start": "2026-12-14T04:30:00+00:00",
        "Status": "upcoming",
        "Arn": "arn:aws:health:ap-south-1::event/EC2/AWS_EC2_INSTANCE_RETIREMENT_SCHEDULED/AWS_EC2_INSTANCE_RETIREMENT_SCHEDULED_8f2c1d7e-5b3a-4c9e-a1d6-3e7b9f0c2a41"
    }
]
```

```bash
aws health describe-affected-entities \
  --region us-east-1 \
  --filter 'eventArns=arn:aws:health:ap-south-1::event/EC2/AWS_EC2_INSTANCE_RETIREMENT_SCHEDULED/AWS_EC2_INSTANCE_RETIREMENT_SCHEDULED_8f2c1d7e-5b3a-4c9e-a1d6-3e7b9f0c2a41' \
  --query 'entities[].{Resource:entityValue,Status:statusCode}'
```

*Shows which resources that event touches.*

```plaintext
[
    {
        "Resource": "i-0a1b2c3d4e5f67890",
        "Status": "IMPAIRED"
    }
]
```

#### Many accounts with AWS Organizations

Most companies past a certain size run many AWS accounts. Turn on the **organizational view** from the management account, and you can see Health events for every member account in one place, or hand that job to a delegated administrator account such as the central ops account.

```bash
aws health enable-health-service-access-for-organization --region us-east-1
aws health describe-health-service-status-for-organization --region us-east-1
```

*The second command confirms the setting. After that, describe-events-for-organization lists events across all accounts.*

```plaintext
{
    "healthServiceAccessStatusForOrganization": "ENABLED"
}
```

---

## 5. Automating Alerts with EventBridge

Dashboards only help if someone looks at them. The reliable way is to push Health events to the team. AWS Health sends events to EventBridge on **every** account, with no support plan needed, so this works even for a small startup on Basic support.

```json
{
  "source": ["aws.health"],
  "detail-type": ["AWS Health Event"],
  "detail": {
    "eventTypeCategory": ["issue", "scheduledChange"]
  }
}
```

*Matches AWS issues and scheduled changes for any service. Add a service field such as ["EC2", "RDS"] to narrow it.*

This is a trimmed version of the retirement event EventBridge delivered to Esha's account. The `detail` part carries the useful fields.

```json
{
  "detail-type": "AWS Health Event",
  "source": "aws.health",
  "region": "ap-south-1",
  "resources": ["i-0a1b2c3d4e5f67890"],
  "detail": {
    "service": "EC2",
    "eventTypeCode": "AWS_EC2_INSTANCE_RETIREMENT_SCHEDULED",
    "eventTypeCategory": "scheduledChange",
    "eventScopeCode": "ACCOUNT_SPECIFIC",
    "statusCode": "upcoming",
    "startTime": "Mon, 14 Dec 2026 04:30:00 GMT",
    "affectedEntities": [{ "entityValue": "i-0a1b2c3d4e5f67890" }]
  }
}
```

Esha put the rule, an SNS topic and its permissions in one CloudFormation template, so every account gets the same setup.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Description: Send AWS Health issues and scheduled changes to the ops team
Resources:
  OpsAlertsTopic:
    Type: AWS::SNS::Topic
    Properties:
      TopicName: ops-health-alerts
  OpsAlertsEmail:
    Type: AWS::SNS::Subscription
    Properties:
      TopicArn: !Ref OpsAlertsTopic
      Protocol: email
      Endpoint: oncall@example.com
  OpsAlertsPolicy:
    Type: AWS::SNS::TopicPolicy
    Properties:
      Topics:
        - !Ref OpsAlertsTopic
      PolicyDocument:
        Version: "2012-10-17"
        Statement:
          - Effect: Allow
            Principal:
              Service: events.amazonaws.com
            Action: sns:Publish
            Resource: !Ref OpsAlertsTopic
  HealthToOpsRule:
    Type: AWS::Events::Rule
    Properties:
      Name: health-to-ops
      EventPattern:
        source:
          - aws.health
        detail-type:
          - AWS Health Event
        detail:
          eventTypeCategory:
            - issue
            - scheduledChange
      Targets:
        - Arn: !Ref OpsAlertsTopic
          Id: ops-sns
```

*For an SNS topic, !Ref returns the topic ARN. The topic policy lets EventBridge publish to it.*

> **Note**
> 
> Health events for regional resources arrive on the default event bus in that resource's Region. A rule only in us-east-1 will miss an EC2 retirement in Mumbai. Deploy the template, for example with a StackSet, to every Region you use.

To get alerts into Slack or Microsoft Teams, subscribe the SNS topic to **Amazon Q Developer in chat applications**, the service that was called AWS Chatbot. AWS User Notifications in the console is another way to set up Health alerts without writing a template.

---

## 6. Is It Us or Is It AWS?

During an incident, AWS Health answers the first question quickly. Checking it takes 30 seconds and can save half an hour of debugging the wrong thing, exactly the 25 minutes Esha lost.

![Incident decision flow from top to bottom. An alarm fires because errors or latency go up. Check account health for open issues in this Region. A yellow decision asks: is there an AWS event for our service? If yes, a black node: it is an AWS side issue, so fail over and update users. If no, it is our side issue, so debug recent deploys, configs and code, leading to a grey node, the usual runbook of logs, metrics and traces.](../images/aws-health-dashboard/1796023511496-932149761.png)

*Check AWS Health early in every incident. It decides which runbook you follow.*

Even when the answer is "AWS side", the work is not over. You still decide whether to fail over to another Availability Zone or Region, tell customers what is happening, and record the AWS event ARN in your incident notes so the postmortem links to it.

---

## 7. Esha's Exam Day, Replayed Properly

Three months later another retirement notice arrived, this time for an instance running the results service. Here is how it went.

1. **Alert arrives:** the health-to-ops rule fires the day AWS posts the event, and the Slack channel shows the retirement date, Region and instance ID.
2. **Check the impact:** Esha opens the event in the account health view, checks the affected resources tab and sees a single instance outside any Auto Scaling group.
3. **Act early:** on a quiet Tuesday night, a stop and start moves the EBS backed instance to healthy hardware, which takes about four minutes.
4. **Verify:** the event's affected entity changes status, and the event later shows as closed in the dashboard.
5. **Fix the contacts:** the root email moves to a shared team inbox and the operations alternate contact is set, so AWS emails also reach a monitored address.
6. **Fix the design:** the test engine finally moves into an Auto Scaling group across two Availability Zones, so one host retiring no longer matters.

> 💡 **What changed**
> 
> AWS sent the same kind of notice as before. The difference was that the notice now landed in a channel the team watched, days before the deadline, and the team chose a quiet maintenance window instead of AWS choosing an exam morning for them.

---

## 8. Common Myths

**✅ Pros**

- Reality: the account view shows events for your own resources, which a public status page never will.
- Reality: EventBridge delivers Health events on every account, even on Basic support.
- Reality: scheduled changes often arrive days or weeks early, giving you time to act.
- Reality: an AWS event explains the cause, but you still own failover and customer updates.

**❌ Cons**

- Myth: if the public status page is green, AWS cannot be the cause.
- Myth: Health alerts need an expensive support plan.
- Myth: AWS maintenance always comes as a surprise.
- Myth: if AWS has an issue, there is nothing for the team to do.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Root email goes to one person's inbox | Retirement and security notices are never read | Use a shared team address and set alternate contacts |
| Health rule in only one Region | Events for resources in other Regions are missed | Deploy the rule to every Region you use |
| Calling the Health API on Basic support | SubscriptionRequiredException in scripts | Use EventBridge, or upgrade the support plan |
| Ignoring scheduled changes until the date | AWS stops or reboots at a time you did not pick | Act early in your own maintenance window |
| Debugging code before checking Health | Time wasted on a problem that is AWS side | Make a Health check step one of the incident runbook |

---

## 10. Interview Questions on This Topic

Health Dashboard questions often appear in AWS operations and SysOps style interviews.

| Question | What a strong answer includes |
|---|---|
| What is the AWS Health Dashboard? | Service health versus account specific events with affected resources |
| What is a scheduled change? | Planned AWS work such as instance retirement or maintenance, usually announced ahead |
| How do you get alerted automatically? | EventBridge rule on aws.health to SNS or chat, deployed in every Region |
| Health API requirements? | Business level support or higher, global endpoint in us-east-1, organizational view |
| How does it help in incidents? | Quickly decides AWS side versus our side and which runbook to follow |

#### A weak answer and a strong one

> The Health Dashboard shows whether AWS services are up or down.

> The AWS Health Dashboard has a public service health view and an account view that lists issues, scheduled changes and notices for my own resources, with the affected instance or database IDs. I never rely on someone checking it. I deploy an EventBridge rule on aws.health in every Region to an SNS topic that feeds Slack. That is how we caught an EC2 retirement two weeks early and moved the instance in our own maintenance window.

The strong answer separates the two views, shows how to automate it without depending on a support plan, and includes a real outcome.

---

## 11. Try This Today

This costs nothing on a free tier account and takes about 20 minutes.

- **Look around:** open AWS Health in the console and check the open issues, scheduled changes and other notifications tabs. Then open the public service health page and find the Asia Pacific (Mumbai) Region.
- **Check contacts:** under Account settings, look at the alternate contacts and confirm the operations contact reaches someone who reads email.
- **Deploy alerts:** save the CloudFormation template from section 5 with your own email, create the stack in your main Region and confirm the SNS subscription email.
- **Test the pattern:** save the sample event from section 5 with version, id, account and time fields added, and run `aws events test-event-pattern` against the pattern to see `"Result": true`.
- **Clean up:** delete the stack if you do not want to keep it.

---

## 12. Key Takeaways

- AWS Health is AWS reporting on itself: public service health plus events that affect your own resources.
- Every event has a category (issue, scheduledChange, accountNotification, investigation), a status and a scope.
- EventBridge delivers Health events on every account, so automate alerts with an aws.health rule in every Region.
- The Health API and organizational view need a Business level or higher support plan and use the us-east-1 endpoint.
- Check Health early in every incident, and act on scheduled changes before AWS acts for you.
- Next up is **Trusted Advisor**, which checks your account for cost, security, performance and fault tolerance problems and tells you what to fix.
