# CDK

*AWS › Infrastructure as Code*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cdk

Kartik was a platform engineer at a logistics startup in Gurugram that handled about 60,000 parcel events a day. Six small services talked to each other through Amazon SQS queues: pickup, tracking, delivery, returns, billing and notifications. Each service had its own CloudFormation template of roughly 400 lines, and every one of them had started life as a copy of the first.

The copies slowly drifted apart. When the team decided every queue needed a dead letter queue with an alarm, someone updated four templates and forgot two. Three weeks later the returns consumer started crashing on a bad message format, and about 9,000 return requests piled up in a dead letter queue that nobody was watching. Customers waited two extra days for refunds and the support team took over 700 angry calls. Kartik's conclusion was simple: the rule should be written once and reused, not copied six times. That is exactly what the **AWS CDK** is built for.

![Map of this topic. A black header node, CDK, points to a dashed group of six parts. What CDK is, code that makes templates. Constructs, L1, L2 and L3. How synth works, code to CloudFormation. Synth, diff, deploy, the daily loop. Project setup, init and bootstrap. And interview questions, what they really ask.](../images/aws-cdk/1796033735107-465308658.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CDK Actually Is

> 💡 **In one line**
> 
> The AWS Cloud Development Kit (CDK) is an open source framework that lets you define AWS infrastructure in a programming language such as TypeScript, Python, Java, C# or Go, and turns that code into CloudFormation templates that CloudFormation then deploys.

CDK does not replace CloudFormation. It sits on top of it. You write classes and loops; CDK produces the same JSON template you would otherwise write by hand; CloudFormation creates the stack, rolls back on failure and tracks the resources, exactly as in the previous topic.

|  | CloudFormation YAML | AWS CDK | Terraform |
|---|---|---|---|
| You write | A declarative template | Code in TypeScript, Python, Java, C# or Go | HCL configuration |
| Reuse | Copy, nested stacks, modules | Classes and functions, shared as packages | Modules |
| What deploys | CloudFormation | CloudFormation, from the synthesized template | Terraform with its own state file |
| Preview | Change sets | cdk diff | terraform plan |
| Clouds | AWS only | AWS only | Many clouds and services |

TypeScript is the language CDK itself is written in and has the most examples. Kartik's team wrote their services in Python, so they picked Python. Every language uses the same library underneath, so the concepts are identical.

---

## 2. How CDK Turns Code Into a Stack

![How CDK turns code into a stack, in two rows. Top row from left to right: your CDK app, Python constructs. Then cdk synth, which runs the app. Then a yellow node, the CloudFormation template, written to cdk.out. An arrow goes down to the second row: cdk deploy, which uploads assets to the bootstrap bucket. Then a black node, the CloudFormation stack with the real AWS resources.](../images/aws-cdk/1796033738912-176508252.png)

*CDK only writes the template. CloudFormation still does the deploying.*

When you run `cdk synth`, the CDK CLI runs your program. Your code builds a tree of **constructs**. At the end, `app.synth()` walks that tree and writes a CloudFormation template plus a few manifest files into a folder called `cdk.out`. `cdk deploy` then uploads that template and any assets, such as Lambda code or Docker images, and asks CloudFormation to create or update the stack.

> **Note**
> 
> Because the output is plain CloudFormation, everything from the last topic still applies: stack events, rollback states, DeletionPolicy and termination protection.

---

## 3. Setting Up a CDK Project

The CDK CLI is a Node.js package, even when your app is in Python. Since early 2025 the CLI has its own version numbers, starting at 2.1000, separate from the `aws-cdk-lib` library.

```bash
npm install -g aws-cdk
cdk --version
mkdir shipments-infra && cd shipments-infra
cdk init app --language python
source .venv/bin/activate
pip install -r requirements.txt
```

*`cdk init` creates the project, a virtual environment, `app.py`, `cdk.json` and a tests folder.*

Before the first deploy into an account and region, you **bootstrap** it once.

```bash
cdk bootstrap aws://123456789012/ap-south-1
```

Bootstrapping creates a CloudFormation stack called `CDKToolkit`. It holds an S3 bucket for templates and file assets, an ECR repository for Docker image assets, and IAM roles that `cdk deploy` assumes, with names like `cdk-hnb659fds-deploy-role-123456789012-ap-south-1`. The odd `hnb659fds` part is the default qualifier. If you skip this step, the first deploy fails with a message telling you to run `cdk bootstrap`.

---

## 4. Constructs: L1, L2 and L3

Everything in CDK is a construct: a stack, a queue, an alarm, or your own class that groups several of them. AWS sorts library constructs into three levels.

![Construct levels. A black node at the top, construct levels from raw to ready made, leads to three nodes side by side. L1, Cfn classes, raw CloudFormation, in white. L2, curated, with defaults and helpers, in yellow. L3, patterns, many resources, in white. All three lead down to a black node: all synthesize to plain CloudFormation.](../images/aws-cdk/1796033742580-820833507.png)

*Most day to day code uses L2. Drop to L1 only for a property L2 does not expose yet.*

| Level | Example in Python | What you get |
|---|---|---|
| L1 | sqs.CfnQueue | Exactly the CloudFormation properties, no defaults or helpers |
| L2 | sqs.Queue | Sensible defaults plus methods like grant_send_messages and metric helpers |
| L3 | ecs_patterns.ApplicationLoadBalancedFargateService | A load balancer, ECS service, task definition and roles in one call |
| Your own | QueueWithAlarm | Your team's rules packaged once and reused everywhere |

L2 defaults matter for data. An L2 `s3.Bucket` is retained when the stack is deleted unless you set a removal policy, while an L2 `sqs.Queue` is deleted. Always check the removal policy for anything that stores data.

---

## 5. Kartik's Construct in Python

Kartik wrote one construct that encodes the team rule: every queue gets a dead letter queue, and the dead letter queue gets an alarm that pages on call. Then the stack simply loops over the six services.

```python
import aws_cdk as cdk
from aws_cdk import Duration, Stack
from aws_cdk import aws_cloudwatch as cloudwatch
from aws_cdk import aws_cloudwatch_actions as cw_actions
from aws_cdk import aws_sns as sns
from aws_cdk import aws_sqs as sqs
from constructs import Construct

SERVICES = ["Pickup", "Tracking", "Delivery", "Returns", "Billing", "Notify"]
AT_LEAST = cloudwatch.ComparisonOperator.GREATER_THAN_OR_EQUAL_TO_THRESHOLD


class QueueWithAlarm(Construct):
    def __init__(
        self,
        scope: Construct,
        construct_id: str,
        *,
        topic: sns.ITopic,
        max_receive_count: int = 5,
    ) -> None:
        super().__init__(scope, construct_id)
        self.dlq = sqs.Queue(self, "Dlq", retention_period=Duration.days(14))
        self.queue = sqs.Queue(
            self,
            "Queue",
            visibility_timeout=Duration.seconds(60),
            dead_letter_queue=sqs.DeadLetterQueue(
                max_receive_count=max_receive_count, queue=self.dlq
            ),
        )
        alarm = cloudwatch.Alarm(
            self,
            "DlqAlarm",
            metric=self.dlq.metric_approximate_number_of_messages_visible(
                period=Duration.minutes(1)
            ),
            threshold=1,
            evaluation_periods=1,
            comparison_operator=AT_LEAST,
        )
        alarm.add_alarm_action(cw_actions.SnsAction(topic))


class ShipmentsStack(Stack):
    def __init__(self, scope: Construct, construct_id: str, **kwargs) -> None:
        super().__init__(scope, construct_id, **kwargs)
        oncall = sns.Topic(self, "OnCallTopic")
        for name in SERVICES:
            QueueWithAlarm(self, name, topic=oncall)


app = cdk.App()
ShipmentsStack(
    app,
    "ShipmentsStack",
    env=cdk.Environment(account="123456789012", region="ap-south-1"),
)
app.synth()
```

*app.py. It compiles cleanly and synthesizes 19 resources: 12 queues, 6 alarms and one SNS topic.*

- **QueueWithAlarm:** a class that extends `Construct`. Anything created with `self` as the scope becomes its child in the tree.
- **DeadLetterQueue:** after `max_receive_count` failed receives, SQS moves the message to the dead letter queue instead of retrying forever.
- **metric_approximate_number_of_messages_visible:** an L2 helper that builds the CloudWatch metric for you, with the right namespace and queue name dimension.
- **add_alarm_action:** connects the alarm to the SNS topic, so one message in any dead letter queue reaches the on call engineer within about a minute.
- **env:** pins the stack to an account and region. Without it the stack is environment agnostic, and some lookups are not available.

---

## 6. Synth, Diff, Deploy

#### Synthesize

```bash
cdk synth ShipmentsStack > template.yaml
grep -c 'Type: AWS::SQS::Queue' template.yaml
```

*`cdk synth` prints the template as YAML and also writes it as JSON to `cdk.out`.*

```plaintext
12
```

Six services with a queue and a dead letter queue each make 12 queues. Here is one of them from the synthesized template. Notice the logical ID: CDK builds it from the construct path, Tracking then Queue, plus a short hash.

```yaml
TrackingQueueECC92B55:
  Type: AWS::SQS::Queue
  Properties:
    RedrivePolicy:
      deadLetterTargetArn:
        Fn::GetAtt:
          - TrackingDlqB2FBB1CD
          - Arn
      maxReceiveCount: 5
    VisibilityTimeout: 60
  UpdateReplacePolicy: Delete
  DeletionPolicy: Delete
  Metadata:
    aws:cdk:path: ShipmentsStack/Tracking/Queue/Resource
```

*About 60 lines of Python became a template several hundred lines long.*

#### Preview a change

Later the tracking team wanted faster failure, so Kartik passed `max_receive_count=3` for Tracking only and ran a diff. With CDK CLI v2 against the deployed stack, the output looks like this:

```bash
cdk diff ShipmentsStack
```

```plaintext
Stack ShipmentsStack
Resources
[~] AWS::SQS::Queue Tracking/Queue TrackingQueueECC92B55
 └─ [~] RedrivePolicy
     └─ [~] .maxReceiveCount:
         ├─ [-] 5
         └─ [+] 3
```

#### Deploy and clean up

```bash
cdk deploy ShipmentsStack --require-approval broadening
cdk destroy ShipmentsStack
```

*`broadening` is the default: CDK asks for confirmation only when a change widens IAM permissions or security group access.*

```plaintext
ShipmentsStack: deploying... [1/1]
ShipmentsStack: creating CloudFormation changeset...

ShipmentsStack

Deployment time: 64.8s

Stack ARN:
arn:aws:cloudformation:ap-south-1:123456789012:stack/ShipmentsStack/5c1e2f30-cd41-11f0-9a2b-0a8e7c6d5b4f
```

---

## 7. Kartik's Six Services, Done Properly

1. **One construct:** write `QueueWithAlarm` once, with the dead letter queue and alarm built in.
2. **Test it:** a unit test using `aws_cdk.assertions.Template` checks that every synthesized queue has a `RedrivePolicy` and there are six alarms.
3. **Import carefully:** keep logical IDs stable when moving from the old templates, because a changed logical ID means CloudFormation replaces the queue.
4. **Diff in CI:** every pull request runs `cdk synth` and `cdk diff` and posts the result for review.
5. **Deploy from the pipeline:** only the pipeline role runs `cdk deploy`, never a laptop.
6. **Prove the alarm:** send one bad message to the returns queue in staging and confirm the page arrives.

> 💡 **Why this fixed the real problem**
> 
> The outage did not happen because YAML is bad. It happened because a team rule lived in six copies. With a construct, the rule lives in one class, so a new service cannot be created without its dead letter queue and alarm.

Two months later the billing consumer hit a bad message. The alarm paged on call in under two minutes, 14 messages were replayed by hand, and no customer noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: CDK generates CloudFormation, and CloudFormation still deploys and rolls back.
- Reality: Python, Java, C# and Go are supported, not just TypeScript, though the CLI needs Node.js.
- Reality: loops and conditions run at synth time; the deployed template is still static.
- Reality: changing a construct ID changes the logical ID, which can replace a resource.

**❌ Cons**

- Myth: CDK is a separate deployment engine that replaces CloudFormation.
- Myth: you must know TypeScript to use CDK.
- Myth: CDK code runs inside AWS when resources are created.
- Myth: renaming a construct in code is always a harmless refactor.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping cdk bootstrap | The first deploy fails asking for the bootstrap stack | Bootstrap each account and region once |
| Renaming construct IDs to tidy code | New logical IDs make CloudFormation replace resources | Keep IDs stable and check cdk diff for replacements |
| Ignoring removal policies | A queue or table is deleted with the stack | Set RemovalPolicy.RETAIN on anything holding data |
| Deploying from laptops | Nobody knows which code version is live | Deploy only from a pipeline after review |
| Reading cloud values at synth time without env | Lookups fail or give wrong results | Pin account and region with env |

---

## 10. Interview Questions on This Topic

CDK questions usually test whether you understand that it sits on CloudFormation.

| Question | What a strong answer includes |
|---|---|
| How is CDK related to CloudFormation? | CDK synthesizes templates; CloudFormation deploys, tracks and rolls back |
| What are L1, L2 and L3 constructs? | Cfn classes, curated classes with defaults, multi resource patterns |
| What does cdk bootstrap create? | The CDKToolkit stack with an assets bucket, an ECR repository and deploy roles |
| How do you preview a CDK change? | cdk diff, watching for replacements and IAM changes |
| How do you test CDK code? | Assertions on the synthesized template, plus diff review in CI |

#### A weak answer and a strong one

> CDK lets you write infrastructure in code like TypeScript instead of YAML, so it is easier.

> CDK is a framework that turns code into CloudFormation templates. Synth runs my app and writes the template to cdk.out, and deploy hands it to CloudFormation, so rollback and stack events work as usual. I mostly use L2 constructs and wrap team rules in my own constructs; we had a construct that gives every SQS queue a dead letter queue and an alarm. I check cdk diff in CI for replacements and keep construct IDs stable.

The strong answer explains the relationship to CloudFormation, the construct levels and a real reuse story, and shows awareness of the replacement risk.

---

## 11. Try This Today

This is free: a bootstrap stack and one SQS queue cost nothing at rest on a free tier account.

- **Install:** Node.js, then `npm install -g aws-cdk`, then `cdk init app --language python` in an empty folder.
- **Add a queue:** create an `sqs.Queue` with a dead letter queue in the generated stack file.
- **Synth:** run `cdk synth` and find your queue and its `RedrivePolicy` in the output.
- **Deploy and diff:** bootstrap, deploy, then change `max_receive_count` and read `cdk diff`.
- **Clean up:** run `cdk destroy`. Keep the `CDKToolkit` stack if you plan to practise again.

---

## 12. Key Takeaways

- CDK lets you define AWS infrastructure in a programming language and synthesizes it into CloudFormation.
- cdk synth writes the template to cdk.out; cdk deploy hands it to CloudFormation; cdk diff previews changes.
- Bootstrap each account and region once to create the CDKToolkit stack.
- Use L2 constructs day to day and wrap team rules in your own constructs so they cannot be forgotten.
- Construct IDs become logical IDs, so renaming them can replace resources.
- Next up is **Terraform Basics**, which covers the popular multi cloud alternative with its own plan, apply and state file.
