# Canary Deployment

*AWS › CI/CD on AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-canary-deployment

Advik worked on the payments team at a bill payment startup in Gurugram. Every time a customer paid an electricity or broadband bill, the partner bank sent a callback to an AWS Lambda function behind API Gateway, about 2,400 callbacks a minute in the evening peak. Releases were simple: `sam deploy`, and the new code took all traffic at once.

One Tuesday at 7:15 PM, a small change to date parsing went out. It passed every test. But one large bank sent timestamps in a slightly different format, and every callback from that bank failed. For 18 minutes nobody noticed, until the support queue jumped to 600 tickets saying money had left the account but the bill showed unpaid. About 31,000 payments needed manual reconciliation over the next two days. In the review, Advik's manager asked: why did this code get 100% of the traffic before it had proven anything?

![Map of this topic. A black header node reads Canary Deployment and points to a dashed box with six parts in two columns. The core idea, a small slice of real traffic. Watching the canary, alarms on the new version. Canary versus the rest, blue-green, rolling and linear. ECS, ALB and API Gateway, other places to split traffic. Lambda with SAM, alias, CodeDeploy and hooks. Interview questions, what they really ask.](../images/aws-canary-deployment/1796034025515-574695424.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Canary Deployment Is

> 💡 **In one line**
> 
> A canary deployment sends a small share of real production traffic to the new version first, watches its health for a fixed time, and only then moves everyone over, rolling back automatically if the new version misbehaves.

The name comes from coal miners who carried a canary into the mine. If the air turned bad, the small bird reacted first and the miners got out in time. In a release, the small slice of users on the new version plays that role. If the new code is bad, a few users feel it for a few minutes instead of everyone feeling it for half an hour.

Three numbers define every canary: the **percentage** that goes to the new version first, the **bake time** you wait while watching, and the **signals** that decide pass or fail. Get those three right and the rest is plumbing.

---

## 2. Canary Compared With Other Strategies

You met blue-green in the last topic. Here is how canary sits next to it and the other common strategies.

| Strategy | How traffic moves | Blast radius if bad | Rollback speed | AWS examples |
|---|---|---|---|---|
| All at once | 100% to the new version immediately | Every user | A full redeploy | LambdaAllAtOnce, ECSAllAtOnce |
| Blue-green | 0% then 100% to a full second environment | Every user, but switch back is fast | Seconds | ALB listener swap, Beanstalk CNAME swap |
| Canary | Small slice, wait, then the rest | Only the slice, for the bake time | Seconds | LambdaCanary10Percent5Minutes, ECSCanary10Percent5Minutes |
| Linear | Equal steps on a timer, such as 10% every minute | Grows with each step | Seconds | LambdaLinear10PercentEvery1Minute |
| Rolling | Replaces servers or tasks in batches | Grows as batches finish | Another rolling update | ECS rolling update, ASG instance refresh |

Canary and blue-green often work together. On ECS, CodeDeploy starts a full green task set like blue-green, then shifts traffic to it in canary steps.

---

## 3. How the Traffic Split Works on Lambda

For Lambda, the split happens at the **alias**. An alias such as `live` points at one published version, and it can also send a weighted share of requests to a second version. API Gateway calls the alias, never a raw version, so callers never notice the switch.

![Traffic split for Advik's service, top to bottom. Bank callbacks arrive through API Gateway at 2,400 a minute. They hit the Lambda alias live, which uses weighted routing, in yellow. One arrow marked 90% goes to version 41, current and stable. Another arrow marked 10% goes to version 42, the canary, in yellow. Version 42 feeds CloudWatch alarms that watch errors and p99 latency for version 42 only. The alarms feed a black box where CodeDeploy decides to promote or roll back.](../images/aws-canary-deployment/1796034027218-270088742.png)

*The alias splits the traffic. The alarms watch only the canary. CodeDeploy acts on what they say.*

You can do this by hand to see the mechanism. The outputs below are from the AWS CLI v2 in ap-south-1; your versions will differ.

```bash
aws lambda update-alias \
  --function-name bank-callback \
  --name live \
  --function-version 41 \
  --routing-config 'AdditionalVersionWeights={"42"=0.1}' \
  --query "[FunctionVersion,RoutingConfig]"
```

*Keep version 41 as the main target and send 10% of invocations to version 42.*

```plaintext
[
    "41",
    {
        "AdditionalVersionWeights": {
            "42": 0.1
        }
    }
]
```

By hand, you would watch dashboards and run the command again with a bigger weight or with the weight removed. CodeDeploy does exactly these alias updates for you, on a timer, and checks alarms in between.

---

## 4. Lambda Canary With SAM and CodeDeploy

With AWS SAM, two properties turn on a managed canary. `AutoPublishAlias` publishes a new version on every deploy and points the `live` alias at it. `DeploymentPreference` makes SAM create a CodeDeploy application and deployment group that shift the alias gradually.

```yaml
AWSTemplateFormatVersion: "2010-09-09"
Transform: AWS::Serverless-2016-10-31

Resources:
  CallbackFunction:
    Type: AWS::Serverless::Function
    Properties:
      FunctionName: bank-callback
      Runtime: python3.12
      Handler: app.handler
      CodeUri: src/
      MemorySize: 512
      Timeout: 10
      AutoPublishAlias: live
      DeploymentPreference:
        Type: Canary10Percent5Minutes
        Alarms:
          - !Ref NewVersionErrorsAlarm
          - !Ref NewVersionLatencyAlarm
        Hooks:
          PreTraffic: !Ref PreTrafficCheck

  NewVersionErrorsAlarm:
    Type: AWS::CloudWatch::Alarm
    Properties:
      AlarmName: bank-callback-new-version-errors
      Namespace: AWS/Lambda
      MetricName: Errors
      Dimensions:
        - Name: FunctionName
          Value: !Ref CallbackFunction
        - Name: Resource
          Value: !Sub "${CallbackFunction}:live"
        - Name: ExecutedVersion
          Value: !GetAtt CallbackFunction.Version.Version
      Statistic: Sum
      Period: 60
      EvaluationPeriods: 1
      Threshold: 3
      ComparisonOperator: GreaterThanOrEqualToThreshold
      TreatMissingData: notBreaching

  NewVersionLatencyAlarm:
    Type: AWS::CloudWatch::Alarm
    Properties:
      AlarmName: bank-callback-new-version-p99
      Namespace: AWS/Lambda
      MetricName: Duration
      Dimensions:
        - Name: FunctionName
          Value: !Ref CallbackFunction
        - Name: Resource
          Value: !Sub "${CallbackFunction}:live"
        - Name: ExecutedVersion
          Value: !GetAtt CallbackFunction.Version.Version
      ExtendedStatistic: p99
      Period: 60
      EvaluationPeriods: 2
      Threshold: 800
      ComparisonOperator: GreaterThanThreshold
      TreatMissingData: notBreaching

  PreTrafficCheck:
    Type: AWS::Serverless::Function
    Properties:
      FunctionName: CodeDeployHook_bank-callback-pretraffic
      Runtime: python3.12
      Handler: hook.handler
      CodeUri: hooks/
      Timeout: 60
      DeploymentPreference:
        Enabled: false
      Environment:
        Variables:
          TARGET_VERSION_ARN: !Ref CallbackFunction.Version
      Policies:
        - Version: "2012-10-17"
          Statement:
            - Effect: Allow
              Action: codedeploy:PutLifecycleEventHookExecutionStatus
              Resource: !Sub "arn:${AWS::Partition}:codedeploy:${AWS::Region}:${AWS::AccountId}:deploymentgroup:${ServerlessDeploymentApplication}/*"
            - Effect: Allow
              Action: lambda:InvokeFunction
              Resource: !Ref CallbackFunction.Version
```

*template.yaml. The alarms watch only the new version through the ExecutedVersion dimension, and the hook tests it before any user traffic arrives.*

- **Type:** `Canary10Percent5Minutes` sends 10% for 5 minutes, then the rest. SAM also offers 10, 15 and 30 minute canaries, and linear options like `Linear10PercentEvery1Minute`.
- **Alarms:** if any listed alarm goes into ALARM during the deployment, CodeDeploy stops it and points the alias back at the old version.
- **ExecutedVersion:** this dimension is the important trick. It isolates the new version's metrics so a problem in 10% of traffic is not diluted by the healthy 90%.
- **Hooks:** `PreTraffic` runs before any shift, `PostTraffic` after the last one. The hook must report back to CodeDeploy, or the deployment waits until it times out and fails.

#### The PreTraffic hook

```python
import json
import os

import boto3

codedeploy = boto3.client("codedeploy")
lambda_client = boto3.client("lambda")


def handler(event, context):
    status = "Succeeded"
    try:
        response = lambda_client.invoke(
            FunctionName=os.environ["TARGET_VERSION_ARN"],
            Payload=json.dumps({"bank": "smoke-test", "amount": 1}).encode(),
        )
        body = json.loads(response["Payload"].read())
        if response.get("FunctionError") or body.get("statusCode") != 200:
            status = "Failed"
    except Exception:
        status = "Failed"
    codedeploy.put_lifecycle_event_hook_execution_status(
        deploymentId=event["DeploymentId"],
        lifecycleEventHookExecutionId=event["LifecycleEventHookExecutionId"],
        status=status,
    )
    return status
```

*hooks/hook.py. It calls the new version directly with a test payload and reports Succeeded or Failed to CodeDeploy.*

The hook function name starts with `CodeDeployHook_` because the default CodeDeploy role SAM creates is only allowed to invoke functions with that prefix.

---

## 5. Choosing the Percentage, Bake Time and Signals

A canary is only as good as the evidence it collects. Do the maths before picking a configuration.

- **Evening peak:** 10% of 2,400 a minute is 240 a minute. Over 5 minutes that is about 1,200 callbacks on the new version, enough to catch a bug that hits one bank in ten.
- **Late night:** at 300 a minute, the same canary sees only about 150 callbacks. A bug that fails 1% of requests might produce one error, too little to trust.
- **So:** for low traffic, use a longer bake time, release during busier hours, or both.

When a predefined option does not fit, create your own configuration.

```bash
aws deploy create-deployment-config \
  --deployment-config-name Canary5Percent20Minutes \
  --compute-platform Lambda \
  --traffic-routing-config "type=TimeBasedCanary,timeBasedCanary={canaryPercentage=5,canaryInterval=20}"
```

*5% of traffic for 20 minutes, then the rest. Use it from SAM as DeploymentPreference Type: Canary5Percent20Minutes.*

```plaintext
{
    "deploymentConfigId": "6b1f2c9e-3a47-4d82-9e5b-0c7d18a4f2e3"
}
```

> **Note**
> 
> Pick signals that users feel: error count, p99 latency, and a business metric such as failed payments if you publish one. CPU and memory alone rarely catch logic bugs like Advik's date parsing.

---

## 6. Canary Beyond Lambda

| Where | How the split happens | Notes |
|---|---|---|
| Amazon ECS with CodeDeploy | A green task set behind a second ALB target group, traffic shifted by listener weights | Configs such as CodeDeployDefault.ECSCanary10Percent5Minutes |
| EC2 behind an ALB | Weighted forward action between two target groups | CodeDeploy in place deployments do not shift traffic this way, so you set weights yourself or use blue/green |
| API Gateway REST APIs | Stage canary settings with a percentTraffic value | Promote by updating the stage once metrics look good |
| Kubernetes on EKS | Ingress or service mesh weights, often driven by Argo Rollouts or Flagger | Same idea, different tools |

Whatever the platform, the steps match the diagram below: test the new version, shift a slice, bake while watching, then promote or roll back.

![Canary timeline. Top row: a PreTraffic hook makes a test call to version 42, then shift 10% with the alias weight set to 0.1. Below that, bake for 5 minutes while alarms are watched, in yellow. From the bake step two arrows go down. One marked healthy leads to a black box: alarms stay OK and 100% moves to version 42. The other, marked alarm, leads to a yellow box: an alarm fires and 100% goes back to version 41.](../images/aws-canary-deployment/1796034035376-293745114.png)

*The bake step is where the decision happens. Both outcomes are automatic.*

---

## 7. Advik's Next Bad Release

Three weeks later, a refactor of the amount rounding code went out with a bug for one bank's paise format. This time the release went through the canary.

1. **Deploy:** `sam deploy` published version 42 and started a CodeDeploy deployment.
2. **Hook:** the PreTraffic test used a sample payload from a different bank, so it passed.
3. **Shift:** the alias sent 10% of callbacks to version 42 at 7:32 PM.
4. **Detect:** by 7:35 PM the new version had 9 errors in one minute, and the errors alarm went into ALARM.
5. **Roll back:** CodeDeploy stopped the deployment and pointed 100% back at version 41 within seconds.
6. **Fix:** the team added that bank's payload to the hook's test cases and redeployed the next morning.

```bash
aws deploy get-deployment \
  --deployment-id d-4B7XK2QZE \
  --query "deploymentInfo.[status,errorInformation.code,rollbackInfo.rollbackDeploymentId]"
```

*Check what happened to the deployment after the alarm.*

```plaintext
[
    "Stopped",
    "ALARM_ACTIVE",
    "d-9TQ1M8VZE"
]
```

About 70 callbacks failed instead of 31,000, and all of them were retried by the bank's own retry logic. There were no support tickets. Advik's manager did not have to ask anything in the review.

> 💡 **What changed**
> 
> The bug was just as bad as the first one. What changed was the exposure: 10% of traffic for 3 minutes instead of 100% for 18 minutes, and a machine made the rollback decision instead of a tired human reading a support queue.

---

## 8. Common Myths

**✅ Pros**

- Reality: a canary catches what tests miss because it uses real traffic, real data and real partners.
- Reality: without alarms on the new version, a canary is just a slow release.
- Reality: both versions run at once, so database changes must work with old and new code.
- Reality: a CloudWatch Synthetics canary is a scripted probe, not a deployment strategy.

**❌ Cons**

- Myth: if tests pass, a canary adds nothing.
- Myth: sending 10% of traffic is protection on its own.
- Myth: you can ship a breaking schema change in a canary release.
- Myth: a Synthetics canary and a canary deployment are the same thing.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Alarms on the whole function | A bad 10% is diluted by the healthy 90% | Use the ExecutedVersion dimension or per target group metrics |
| Bake time too short for the traffic | Too few requests to show the bug | Do the request maths and lengthen the bake time |
| Hook that never reports a status | Deployment hangs and then fails on timeout | Always call PutLifecycleEventHookExecutionStatus |
| Breaking database changes in the release | Old version 41 fails while both run | Expand first, release, then contract later |
| Canary at 3 AM with almost no users | The canary passes with no real evidence | Release when there is enough traffic to judge |

---

## 10. Interview Questions on This Topic

Canary questions often appear as a scenario: a bad release reached every user, how would you stop that next time?

| Question | What a strong answer includes |
|---|---|
| Canary vs blue-green? | Gradual slice of real traffic vs a full switch; canary limits blast radius, blue-green gives instant swap |
| How does a Lambda canary work? | Alias weighted routing, CodeDeploy shifts weights, alarms trigger rollback |
| What do you monitor? | Errors and p99 for the new version only, plus a business metric |
| How long should a canary bake? | Long enough to collect meaningful requests at current traffic |
| What breaks canaries? | Shared state, breaking schema changes, sticky sessions, too little traffic |

#### A weak answer and a strong one

> A canary deployment means releasing to some users first and checking that it works.

> We ran our Lambda payments callback with SAM AutoPublishAlias and Canary10Percent5Minutes. CodeDeploy shifts the live alias to 10% on the new version, and CloudWatch alarms on errors and p99 use the ExecutedVersion dimension so the canary is not hidden by healthy traffic. A PreTraffic hook tests the new version first. When a rounding bug slipped through, the alarm fired in 3 minutes and CodeDeploy rolled back, so about 70 callbacks failed instead of tens of thousands.

The strong answer covers the mechanism, the signals, the safety net and a real number.

---

## 11. Try This Today

Everything here fits in the Lambda and CodeDeploy free usage for small tests. CodeDeploy has no extra charge for Lambda deployments.

- **Start:** install the AWS SAM CLI and run `sam init` with the Python hello world template.
- **Enable canary:** add `AutoPublishAlias: live` and `DeploymentPreference` with `Type: Canary10Percent5Minutes`, then `sam deploy --guided`.
- **Watch:** change the response text, deploy again and open the CodeDeploy console to see the traffic shift step by step.
- **Break it:** add an alarm on the Errors metric, deploy a version that raises an exception, call the API in a loop and watch the automatic rollback.
- **Clean up:** run `sam delete` to remove the stack.

---

## 12. Key Takeaways

- A canary sends a small slice of real traffic to the new version, bakes, then promotes or rolls back.
- Percentage, bake time and signals are the three numbers that decide whether a canary protects you.
- On Lambda the split lives in the alias, and CodeDeploy moves the weights for you.
- Alarm on the new version only, using ExecutedVersion, so problems are not diluted.
- Both versions run at the same time, so data and schema changes must work with both.
- Next up is **Rolling Deployment**, which replaces servers or tasks in batches and shows when that simpler approach is the right choice.
