# Deployment Strategies

*AWS › CI/CD on AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-deployment-strategies

Yuvan led the platform team at a digital lending company in Gurugram. About 40 services ran on AWS: older ones on EC2, most on Amazon ECS, and a growing set of Lambda functions. Every team released in whatever way it had copied from the last team, so some services went out all at once, a few used blue-green, and one internal admin tool had a careful canary that took two hours per release.

Then on a Tuesday at 11 AM the EMI quote service, the one that tells a customer their monthly instalment, shipped all at once to all 16 ECS tasks. A rounding change in the interest code was wrong. For 22 minutes every quote was off by a few rupees, about 3,400 loan offers went out with the wrong EMI, and the compliance team spent the next week writing to customers. In the review, the CTO asked a fair question: why did the admin tool have more release safety than the service that talks money to customers? Yuvan's job was to fix that with a clear policy.

![Map of this topic. A black header node reads Deployment Strategies and points to six parts. The menu, from all at once to canary. Four questions that decide the choice. Names on AWS: CodeDeploy, ECS and Beanstalk. Canary on Lambda, with SAM and alias weights. Feature flags, to release without deploying. And interview questions, what they really ask.](../images/aws-deployment-strategies/1796033447255-158521383.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Strategy Is

> 💡 **In one line**
> 
> A deployment strategy is the rule for how new code replaces old code in production: how much traffic sees it first, how much extra capacity you run while it happens, and how quickly you can go back if it is wrong.

The last three topics covered blue-green, canary and rolling one by one. This topic puts them on one table and gives you a way to choose. There is no single best strategy. The right one depends on how much damage a bad release can do, how fast you must undo it, and what you are willing to pay in servers and time.

> Pick the strategy for the service, not for the team. The EMI calculator and the admin tool deserve different answers.

---

## 2. The Strategies Side by Side

| Strategy | How it works | Extra cost | Rollback | Users on two versions? |
|---|---|---|---|---|
| All at once (recreate) | Every server or task updated together | None | Redeploy the old version | No, but there may be downtime |
| Rolling | Batches updated on the same fleet | None, or one surge batch | Another rolling deploy | Yes, for minutes |
| Immutable | New instances launched, old ones removed after checks | Double instances briefly | Terminate the new instances | Yes, briefly |
| Blue-green | Full second environment, one traffic switch | Double for the release window | Switch back in seconds | No |
| Canary | Small share first, then everyone | Small | Shift the share back | Yes, on purpose |
| Linear | Equal steps, for example 10% every minute | Small | Shift back at any step | Yes, on purpose |

Notice that the safer strategies do not just cost more servers. They also need better signals. A canary is only as good as the alarm that judges it. Without a meaningful error or latency alarm, a canary is just a slow all at once release.

---

## 3. Four Questions That Decide

- **Blast radius:** how many users and how much money are hurt if this release is wrong? A payment or pricing service scores high; an internal dashboard scores low.
- **Rollback speed:** how many minutes of bad behaviour can you accept? Seconds points to blue-green or traffic shifting. Ten minutes allows rolling.
- **Compatibility:** can the old and new versions run together against the same database and queues? If not, you need a planned window.
- **Cost and signals:** can you afford double capacity, and do you have alarms that reliably tell good from bad?

![A decision flow for choosing a strategy, top to bottom. The first question, in yellow, asks whether old and new can run side by side. If no, use recreate in a planned window, all at once, shown in grey. If yes, the next yellow question asks whether rollback is needed in seconds. If yes, use blue-green, with double capacity for a while. If no, the third yellow question asks whether real traffic proof is needed before everyone gets it. If yes, use canary or linear, where alarms decide each step, shown in black. If no, use rolling, with no extra servers.](../images/aws-deployment-strategies/1796033448334-132887147.png)

*A simple decision path. Most customer facing services end at canary or blue-green.*

---

## 4. The Same Strategies Under AWS Names

AWS services use their own names for these ideas. Knowing the exact names saves time when you read a pipeline or a console.

| Platform | All at once | Rolling | Canary or linear | Blue-green |
|---|---|---|---|---|
| CodeDeploy on EC2 | CodeDeployDefault.AllAtOnce | OneAtATime, HalfAtATime, custom | Not offered for in-place | Blue/green deployment type |
| CodeDeploy on ECS | CodeDeployDefault.ECSAllAtOnce | Use the ECS rolling controller | ECSCanary10Percent5Minutes, ECSLinear10PercentEvery1Minutes | Always blue/green style |
| CodeDeploy on Lambda | CodeDeployDefault.LambdaAllAtOnce | Not used | LambdaCanary10Percent5Minutes, LambdaLinear10PercentEvery1Minute | Alias switch |
| Elastic Beanstalk | AllAtOnce | Rolling, RollingWithAdditionalBatch | TrafficSplitting | Immutable, or CNAME swap |

Amazon ECS has also grown its own options. Since 2025 the ECS deployment controller offers built in blue/green, and newer linear and canary strategies, so a new ECS service may not need CodeDeploy at all. Many existing services still use CodeDeploy, and the ideas carry over directly.

If the predefined steps do not fit, you can create your own. The EMI service got a slower canary: 5% for 20 minutes, which covers a full burst of morning traffic.

```bash
aws deploy create-deployment-config \
  --deployment-config-name ECSCanary5Percent20Minutes \
  --compute-platform ECS \
  --traffic-routing-config "type=TimeBasedCanary,timeBasedCanary={canaryPercentage=5,canaryInterval=20}"
```

```plaintext
{
    "deploymentConfigId": "0b3f6c2e-8d41-4a7b-9e15-c27a4d8f1b90"
}
```

For Elastic Beanstalk apps, traffic splitting gives a canary with two settings.

```yaml
option_settings:
  aws:elasticbeanstalk:command:
    DeploymentPolicy: TrafficSplitting
  aws:elasticbeanstalk:trafficsplitting:
    NewVersionPercent: 10
    EvaluationTime: 15
```

*.ebextensions/deploy.config: 10% of traffic goes to new instances for 15 minutes before the rest moves.*

---

## 5. Canary and Linear on Lambda

Lambda makes traffic shifting cheap because an alias can point at two versions with weights. Doing it by hand first shows the mechanism. This sends 10% of calls on the `live` alias to version 42.

```bash
aws lambda update-alias \
  --function-name emi-quote \
  --name live \
  --function-version 41 \
  --routing-config 'AdditionalVersionWeights={"42"=0.1}'
```

The response from the AWS CLI v2 looks like this; your revision ID will differ.

```plaintext
{
    "AliasArn": "arn:aws:lambda:ap-south-1:123456789012:function:emi-quote:live",
    "Name": "live",
    "FunctionVersion": "41",
    "Description": "",
    "RoutingConfig": {
        "AdditionalVersionWeights": {
            "42": 0.1
        }
    },
    "RevisionId": "5c1d8a7e-3f42-4b9e-a1d6-0e7b2c9f4a13"
}
```

In practice, teams let AWS SAM and CodeDeploy drive the steps. With `AutoPublishAlias` and a `DeploymentPreference`, every `sam deploy` publishes a new version and shifts the alias gradually, watching an alarm.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31
Resources:
  EmiQuoteFunction:
    Type: AWS::Serverless::Function
    Properties:
      FunctionName: emi-quote
      Handler: app.handler
      Runtime: python3.13
      CodeUri: src/
      MemorySize: 512
      AutoPublishAlias: live
      DeploymentPreference:
        Type: Canary10Percent10Minutes
        Alarms:
          - !Ref EmiQuoteErrorsAlarm
        Hooks:
          PreTraffic: !Ref PreTrafficCheck
  PreTrafficCheck:
    Type: AWS::Serverless::Function
    Properties:
      FunctionName: CodeDeployHook_emiQuotePreTraffic
      Handler: hook.handler
      Runtime: python3.13
      CodeUri: hooks/
      DeploymentPreference:
        Enabled: false
      Policies:
        - Statement:
            - Effect: Allow
              Action: codedeploy:PutLifecycleEventHookExecutionStatus
              Resource: "*"
            - Effect: Allow
              Action: lambda:InvokeFunction
              Resource: !GetAtt EmiQuoteFunction.Arn
      Environment:
        Variables:
          NEW_VERSION: !Ref EmiQuoteFunction.Version
  EmiQuoteErrorsAlarm:
    Type: AWS::CloudWatch::Alarm
    Properties:
      Namespace: AWS/Lambda
      MetricName: Errors
      Dimensions:
        - Name: FunctionName
          Value: emi-quote
      Statistic: Sum
      Period: 60
      EvaluationPeriods: 1
      Threshold: 1
      ComparisonOperator: GreaterThanOrEqualToThreshold
      TreatMissingData: notBreaching
```

*template.yaml. Hook functions must be named CodeDeployHook_ so the role SAM creates for CodeDeploy is allowed to invoke them.*

- **Type:** `Canary10Percent10Minutes` sends 10% for 10 minutes, then the rest. `Linear10PercentEvery1Minute` adds 10% each minute.
- **Alarms:** if any listed alarm goes into ALARM during the shift, CodeDeploy points the alias back at the old version.
- **PreTraffic hook:** a function that calls the new version directly and reports success or failure before any user traffic moves.

![A Lambda canary with SAM and CodeDeploy, in two rows. Row one: sam deploy publishes version 42. Then the PreTraffic hook tests version 42 directly. Then the alias live sends 10% of traffic to version 42, highlighted in yellow. Row two: wait 10 minutes while the errors alarm is watching, also yellow. If the alarm stays OK, the alias moves to 100%, shown in black. If the alarm fires, traffic goes back to version 41.](../images/aws-deployment-strategies/1796033449223-863296966.png)

*The alarm, not a person, decides whether the release continues.*

---

## 6. Feature Flags: Releasing Without Deploying

All the strategies above move traffic between code versions. A feature flag goes one step further: the new code is deployed but switched off, and you turn it on for a share of users through configuration. On AWS, **AWS AppConfig** has a feature flag configuration type and its own gradual deployment strategies, such as `AppConfig.Canary10Percent20Minutes`, with CloudWatch alarms that can roll the change back.

> 💡 **Deploy and release are two different events**
> 
> Deploying puts code on servers. Releasing lets users see the behaviour. When they are separate, a risky feature can ride a boring rolling deployment and be turned on later, for 5% of users, with an instant off switch that needs no redeploy.

Flags have a cost too. Every flag is a branch in the code, and old flags that nobody removes become confusing. Treat each flag as temporary and delete it once the feature is fully on.

---

## 7. Yuvan's Release Policy

Yuvan sorted all 40 services into three tiers and wrote one page that every team now follows.

| Tier | Examples | Strategy | Rollback trigger |
|---|---|---|---|
| Tier 1: money and customer facing | EMI quote, payments, loan offers | Canary, 5% for 20 minutes, then all | 5xx and p99 latency alarms |
| Tier 2: customer facing, lower risk | Notifications, document upload | Rolling with circuit breaker | Deployment circuit breaker |
| Tier 3: internal | Admin tool, reports | Rolling or all at once in office hours | Manual, redeploy previous image |

1. **Classify** every service by blast radius, and write the tier in the repo README.
2. **Check compatibility:** any release with a breaking schema change uses expand and contract, or a planned window.
3. **Wire the alarms** before switching to canary; no alarm, no canary.
4. **Put the strategy in code:** the deployment config lives in the pipeline, not in someone's memory.
5. **Review each quarter**, because a service can move up a tier as it grows.

Six weeks later the EMI service shipped another bad rounding change. This time only 5% of quote requests reached it. The p99 and error alarms did not fire, but the new business metric alarm on quote mismatches did, after 4 minutes. CodeDeploy shifted traffic back, about 60 quotes were affected instead of 3,400, and the admin tool now releases in 6 minutes instead of two hours.

---

## 8. Common Myths

**✅ Pros**

- Reality: good teams use different strategies for different services.
- Reality: a canary without a good alarm is just a slow full release.
- Reality: rolling with health checks is a perfectly sound default for many services.
- Reality: no traffic strategy fixes a schema change that breaks the old version.

**❌ Cons**

- Myth: there is one best strategy and everyone should use it.
- Myth: canary is automatically safe.
- Myth: rolling deployment is only for teams that cannot do better.
- Myth: blue-green makes database changes safe.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Same strategy for every service | Critical services get too little safety, small ones too much | Tier services by blast radius |
| Canary window shorter than traffic patterns | Rare paths never get tested in 5 minutes | Cover at least one busy period |
| Alarm only on 5xx | Wrong answers with status 200 pass | Add latency and business metric alarms |
| Strategy set by hand in the console | Next release quietly uses a different one | Keep the config in the pipeline code |
| Feature flags never removed | Code fills with dead branches | Delete each flag after full rollout |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Compare rolling, blue-green and canary | Cost, rollback speed, mixed versions, need for alarms |
| How would you choose for a payment service? | High blast radius, canary or blue-green, automated rollback on alarms |
| Canary vs linear? | Canary is one small step then all; linear is equal steps over time |
| What is the difference between deploy and release? | Deploy puts code out; release turns behaviour on, often with feature flags |
| How does Lambda do canary releases? | Alias weights, SAM DeploymentPreference, CodeDeploy, alarms and hooks |

#### A weak answer and a strong one

> Canary is the best strategy because it tests on a few users first, so we should always use it.

> It depends on blast radius and rollback needs. For our EMI service we run a 5% canary for 20 minutes with CodeDeploy, judged by error, latency and a quote mismatch alarm. Lower risk services use rolling with the ECS circuit breaker, and internal tools go all at once in office hours. Breaking schema changes use expand and contract whatever the strategy.

The strong answer shows judgement, not a favourite tool, and backs it with real settings and signals.

---

## 11. Try This Today

Run a real Lambda canary within the AWS free tier in about 30 minutes.

- **Create:** a small Python function with `sam init`, then add `AutoPublishAlias: live` and `DeploymentPreference` with `Type: Linear10PercentEvery1Minute`.
- **Deploy twice:** run `sam deploy --guided`, change the returned message, then deploy again.
- **Watch:** open the CodeDeploy console and see the alias weight move in 10% steps, or call the function in a loop and count both messages.
- **Clean up:** run `sam delete` so the stack and its resources are removed.

---

## 12. Key Takeaways

- A deployment strategy decides exposure, extra capacity and rollback speed for a release.
- Choose by blast radius, rollback speed, compatibility, and the cost and signals you have.
- CodeDeploy, ECS and Elastic Beanstalk offer the same ideas under different names.
- Canary and linear releases are only as safe as the alarms that judge them.
- Feature flags separate deploying code from releasing behaviour.
- Next up is **API Gateway**, which opens the serverless module and shows how to put a managed front door in front of Lambda and other backends.
