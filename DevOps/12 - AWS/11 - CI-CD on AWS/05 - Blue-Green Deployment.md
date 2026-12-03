# Blue-Green Deployment

*AWS › CI/CD on AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-blue-green-deployment

Yash ran the platform team at a food delivery startup in Hyderabad. The orders service ran as 18 tasks on Amazon ECS with Fargate, and releases used the default ECS rolling update: start a few new tasks, stop a few old ones, repeat. It worked fine for months, so nobody thought about it much.

Then a release at 8:05 PM, right in the dinner rush, carried a bug that only showed up under real load. By the time the alerts fired, the rolling update had already replaced 12 of the 18 tasks. Rolling back meant another full rolling update in the other direction, which took 25 minutes. About 1,900 orders failed, restaurants were calling support, and the CTO asked Yash for a way to undo a bad release in seconds, not half an hour. The answer was blue-green deployment.

![Map of this topic. A black header node reads Blue-Green Deployment and points to six parts. The core idea, two full environments. CodeDeploy on ECS, with a test listener and hooks. Ways to switch: ALB, DNS and Beanstalk. Databases and state, the hard part. Switching by hand with weighted target groups. And interview questions, what they really ask.](../images/aws-blue-green-deployment/1796023642678-35118338.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Blue-Green Deployment Is

> 💡 **In one line**
> 
> Blue-green deployment runs the new version in a complete second environment next to the current one, tests it there, then moves all traffic from blue (old) to green (new) in one switch, keeping blue ready so you can switch back just as fast.

The important word is *complete*. Green is not a few new tasks mixed in with old ones. It is the full capacity, 18 tasks in Yash's case, sitting behind its own target group. Until the switch, real users never touch it, but you can hit it with smoke tests and internal traffic.

This gives you two things a rolling update cannot. First, users only ever see one version at a time. Second, rollback is not a redeploy. Blue is still running, so going back is the same switch in reverse, which takes seconds. The price is that you pay for double capacity during the release window.

> A rolling update asks how to replace the servers safely. Blue-green asks how to avoid replacing anything until you are sure.

---

## 2. Ways to Switch Traffic on AWS

The idea is the same everywhere. What changes is the switch.

| Switch | Where it fits | How fast rollback is |
|---|---|---|
| ALB weighted target groups | EC2 or ECS behind an Application Load Balancer | Seconds, one listener change |
| CodeDeploy blue/green | EC2 Auto Scaling groups, ECS services, Lambda aliases | Seconds while blue is kept, automatic on alarms |
| ECS built in blue/green | ECS services using the ECS deployment controller | Seconds during the bake time |
| Elastic Beanstalk CNAME swap | Two Beanstalk environments | Minutes, because it is a DNS change |
| Route 53 weighted records | Whole stacks, even across Regions | Minutes or more, clients cache DNS |

Since 2025, Amazon ECS also has its own blue/green strategy that does not need CodeDeploy, with a bake time and Lambda lifecycle hooks. Many existing teams still run the CodeDeploy version, and the ideas are the same, so this lesson uses it.

![Blue-green with an Application Load Balancer, top to bottom. Users of the app and website reach the ALB listener on port 443, highlighted in yellow, which has a forward rule with weights. With weight 0 it points to the blue target group, 18 tasks running version 57, shown in grey. With weight 100 it points to the green target group, 18 tasks running version 58. Both target groups talk to the same shared database, shown in black, which must work with both versions.](../images/aws-blue-green-deployment/1796023643654-35832726.png)

*Both environments exist at once. The listener weights decide which one users reach.*

---

## 3. Switching by Hand with Weighted Target Groups

Before automating anything, Yash did one release by hand to understand the moving parts. Green tasks were started in their own ECS service registered to the `orders-green` target group. First, check that every green target is healthy.

```bash
aws elbv2 describe-target-health \
  --target-group-arn arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/orders-green/2b8f1e5a7c3d4e61 \
  --query "TargetHealthDescriptions[].[Target.Id,TargetHealth.State]" \
  --output text
```

With Fargate tasks the targets are IP addresses. The first few lines of the output look like this; your addresses will differ.

```plaintext
10.0.12.41	healthy
10.0.13.87	healthy
10.0.14.22	healthy
```

Then the switch itself. This file sets blue to weight 0 and green to weight 100.

```json
[
  {
    "Type": "forward",
    "ForwardConfig": {
      "TargetGroups": [
        { "TargetGroupArn": "arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/orders-blue/6d0ecf831eec9f09", "Weight": 0 },
        { "TargetGroupArn": "arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/orders-green/2b8f1e5a7c3d4e61", "Weight": 100 }
      ]
    }
  }
]
```

*green.json, the new default action for the production listener.*

```bash
aws elbv2 modify-listener \
  --listener-arn arn:aws:elasticloadbalancing:ap-south-1:123456789012:listener/app/food-alb/50dc6c495c0c9188/0467ef3c8400ae65 \
  --default-actions file://green.json
```

*Rolling back is the same command with the weights reversed.*

> **Note**
> 
> Weights do not have to be 0 and 100. Setting 90 and 10 sends a slice of real users to green first. That is the bridge to canary deployment, the next topic.

---

## 4. CodeDeploy Blue/Green on ECS

Doing the switch by hand works, but CodeDeploy adds a test listener, hooks and automatic rollback. The ECS service must be created with the `CODE_DEPLOY` deployment controller, and the load balancer needs two target groups and two listeners: production on 443 and test on 8443.

```json
{
  "applicationName": "orders-ecs",
  "deploymentGroupName": "prod",
  "serviceRoleArn": "arn:aws:iam::123456789012:role/CodeDeployECSRole",
  "deploymentConfigName": "CodeDeployDefault.ECSAllAtOnce",
  "deploymentStyle": { "deploymentType": "BLUE_GREEN", "deploymentOption": "WITH_TRAFFIC_CONTROL" },
  "ecsServices": [{ "clusterName": "food-prod", "serviceName": "orders" }],
  "loadBalancerInfo": {
    "targetGroupPairInfoList": [
      {
        "targetGroups": [{ "name": "orders-blue" }, { "name": "orders-green" }],
        "prodTrafficRoute": { "listenerArns": ["arn:aws:elasticloadbalancing:ap-south-1:123456789012:listener/app/food-alb/50dc6c495c0c9188/0467ef3c8400ae65"] },
        "testTrafficRoute": { "listenerArns": ["arn:aws:elasticloadbalancing:ap-south-1:123456789012:listener/app/food-alb/50dc6c495c0c9188/9f3a1c2b7d6e5a40"] }
      }
    ]
  },
  "blueGreenDeploymentConfiguration": {
    "deploymentReadyOption": { "actionOnTimeout": "CONTINUE_DEPLOYMENT" },
    "terminateBlueInstancesOnDeploymentSuccess": { "action": "TERMINATE", "terminationWaitTimeInMinutes": 30 }
  },
  "autoRollbackConfiguration": { "enabled": true, "events": ["DEPLOYMENT_FAILURE", "DEPLOYMENT_STOP_ON_ALARM"] },
  "alarmConfiguration": { "enabled": true, "alarms": [{ "name": "orders-5xx-high" }] }
}
```

*dg.json, used with aws deploy create-deployment-group --cli-input-json file://dg.json.*

`terminationWaitTimeInMinutes` is the safety window: blue keeps running for 30 minutes after the switch, and the alarm can still trigger a rollback in that time. Each release then ships an AppSpec that names the new task definition and a smoke test hook.

```yaml
version: 0.0
Resources:
  - TargetService:
      Type: AWS::ECS::Service
      Properties:
        TaskDefinition: "arn:aws:ecs:ap-south-1:123456789012:task-definition/orders:58"
        LoadBalancerInfo:
          ContainerName: "orders"
          ContainerPort: 8080
Hooks:
  - AfterAllowTestTraffic: "arn:aws:lambda:ap-south-1:123456789012:function:orders-smoke-test"
```

*appspec.yaml for ECS. AfterAllowTestTraffic runs the Lambda while only the test listener reaches green.*

![CodeDeploy blue/green flow for ECS in two rows. Row one: start green, new tasks with revision 58. Then the test listener on port 8443 sends traffic to green. Then the AfterAllowTestTraffic hook runs a Lambda smoke test, highlighted in yellow. Row two: reroute the production listener so port 443 goes to green, also yellow. Then wait 30 minutes while the alarm can still roll back. Then terminate blue, and the release is complete, shown in black.](../images/aws-blue-green-deployment/1796023644604-392608928.png)

*Green is tested on its own port before any customer reaches it.*

The ECS hooks are BeforeInstall, AfterInstall, AfterAllowTestTraffic, BeforeAllowTraffic and AfterAllowTraffic. Each one calls a Lambda function, which reports success or failure back with `PutLifecycleEventHookExecutionStatus`. A failed hook before the reroute means customers never saw the new version at all.

---

## 5. Elastic Beanstalk and Route 53

Teams on Elastic Beanstalk get blue-green with almost no setup. You clone the environment, deploy the new version to the clone, test it on its own URL, then swap the CNAMEs.

```bash
aws elasticbeanstalk swap-environment-cnames \
  --source-environment-name orders-blue \
  --destination-environment-name orders-green
```

Both this swap and Route 53 weighted records work through DNS. Resolvers and clients cache answers for at least the TTL, and some keep them longer, so traffic drains over minutes rather than seconds. Keep blue running until its request count really drops to zero before you delete it.

---

## 6. The Hard Part: Databases and State

Blue and green almost always share one database. During the switch, and for the whole rollback window, *both* versions must work with the same schema. If green renames a column, blue breaks the moment you switch back.

The safe pattern is **expand and contract**:

1. **Expand:** add the new column or table without removing anything. Old code ignores it.
2. **Release green:** new code writes to both the old and new columns and reads the new one.
3. **Backfill:** copy old rows into the new column in small batches.
4. **Wait:** keep blue ready for rollback until you are confident in green.
5. **Contract:** in a later release, stop using the old column, then drop it.

> 💡 **Sessions and queues count too**
> 
> Database schema is not the only shared state. Sessions kept in task memory are lost on the switch, so keep them in ElastiCache or DynamoDB. Background workers reading an SQS queue must also handle messages written by either version.

---

## 7. Common Myths

**✅ Pros**

- Reality: green needs full capacity only for the release window, then blue is removed.
- Reality: database changes must be backward compatible, or rollback breaks.
- Reality: the ALB switch is near instant, but DNS based switches take minutes.
- Reality: blue-green and canary combine well, by shifting weights in steps.

**❌ Cons**

- Myth: blue-green doubles your AWS bill all the time.
- Myth: blue-green makes database migrations safe on its own.
- Myth: every blue-green switch is instant.
- Myth: you must choose blue-green or canary, never both.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Destructive schema change in the same release | Rolling back to blue throws database errors | Use expand and contract over two releases |
| Terminating blue right after the switch | No fast rollback when a bug shows up later | Keep blue for a wait window such as 30 minutes |
| Green smaller than blue | Green falls over the moment it gets full traffic | Give green the same desired count as blue |
| No test listener or smoke test | Customers become the first testers | Test green on port 8443 before the reroute |
| Sessions stored in task memory | Users are logged out on the switch | Keep sessions in ElastiCache or DynamoDB |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is blue-green deployment? | Two full environments, one traffic switch, instant rollback by switching back |
| Blue-green versus rolling? | Rolling replaces in place and rolls back slowly; blue-green costs double capacity but rolls back in seconds |
| How do you do it on ECS? | CODE_DEPLOY controller, two target groups, prod and test listeners, appspec hooks, termination wait |
| How do you handle database changes? | Backward compatible schema, expand and contract, never drop columns in the same release |
| Why might traffic still reach blue after a switch? | DNS caching for Route 53 or Beanstalk swaps, long lived connections |

#### A weak answer and a strong one

> Blue-green means you have two servers, blue and green, and you deploy to green and then switch.

> Blue-green runs the new version at full capacity next to the old one. On ECS we use CodeDeploy with two target groups: green gets smoke tested through a test listener on 8443, then the 443 listener moves to green. Blue stays up for 30 minutes so an alarm can flip traffic back in seconds. Schema changes follow expand and contract so both versions work with the same database.

The strong answer shows the mechanism, the safety window and the database rule, which is where most interviewers push next.

---

## 10. Try This Today

You can practise the core switch on the free tier in about 40 minutes.

- **Launch:** two free tier EC2 instances running nginx, one serving a page that says Blue and one that says Green.
- **Wire up:** create two target groups, one per instance, and an Application Load Balancer with a weighted forward rule set to 100 and 0.
- **Switch:** run `aws elbv2 modify-listener` with the weights reversed and refresh the page.
- **Roll back:** switch back and time how long it takes.
- **Clean up:** delete the load balancer quickly, since an ALB is billed by the hour, then terminate both instances.

Six weeks after the move, another release went out at 7:50 PM. The smoke test passed, but five minutes after the reroute the 5xx alarm fired. CodeDeploy pointed the listener back to blue in under a minute, and fewer than 40 orders were affected. Yash fixed the bug the next morning without anyone calling a war room.

---

## 11. Key Takeaways

- Blue-green runs a complete second environment and moves traffic in one switch.
- Rollback is switching back to blue, so keep blue alive for a wait window.
- On AWS the switch can be ALB weights, CodeDeploy, ECS blue/green, a Beanstalk CNAME swap or Route 53.
- DNS based switches are slower because resolvers and clients cache answers.
- Both versions share the database, so schema changes must follow expand and contract.
- Next up is **Canary Deployment**, which sends a small slice of real traffic to the new version first and grows it only while the metrics stay healthy.
