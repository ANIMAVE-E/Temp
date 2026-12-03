# Rolling Deployment

*AWS › CI/CD on AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-rolling-deployment

Aadhya was the only DevOps engineer at an edtech company in Pune that ran online mock tests for engineering entrance exams. The exam portal was a Node.js app on 12 EC2 instances in an Auto Scaling group behind an Application Load Balancer. Releases went out through a Jenkins job that copied the new build to all 12 servers over SSH and restarted the app on every one of them at the same moment.

For months nobody noticed, because releases happened at noon when traffic was low. Then a hotfix had to go out at 7:10 PM on a Sunday, in the middle of a mock test with 38,000 students online. All 12 servers restarted together, the load balancer had no healthy target for about three minutes, and roughly 900 students saw a 502 page while their timers kept running. Support got 400 emails that night. The fix Aadhya needed did not cost a single extra server. It was a rolling deployment.

![Map of this topic. A black header node reads Rolling Deployment and points to six parts. The core idea, batches on the same fleet. CodeDeploy on EC2, with a custom batch size and hooks. The knobs: minimum healthy, surge and draining. Instance refresh, with checkpoints and rollback. ECS and Beanstalk, the same idea with other settings. And interview questions, what they really ask.](../images/aws-rolling-deployment/1796033272817-444924414.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rolling Deployment Is

> 💡 **In one line**
> 
> A rolling deployment updates an existing fleet a few servers or tasks at a time, taking each batch out of the load balancer, updating it, checking its health and putting it back, so the rest of the fleet keeps serving users throughout.

Blue-green builds a complete second environment. Canary sends a small share of traffic to new code first. Rolling is the plain, practical middle path: you work on the fleet you already have. With 12 servers and a batch of 3, at any moment 9 servers are serving users and 3 are being updated.

That gives you two honest trade-offs. First, for a few minutes some users hit the old version and some hit the new one, so both versions must work side by side. Second, rollback is another rolling deployment in the opposite direction, so it is slower than flipping blue-green back. In return you pay for no extra environment, and most AWS services support it out of the box.

> Rolling deployment does not make a bad release safe. It makes a bad release small, as long as you stop at the first unhealthy batch.

---

## 2. The Knobs That Control a Rollout

Every AWS service that does rolling updates asks you the same few questions, under different names.

| Question | CodeDeploy on EC2 | ASG instance refresh | Amazon ECS service |
|---|---|---|---|
| How many must stay serving? | Minimum healthy hosts | MinHealthyPercentage | minimumHealthyPercent |
| Can we add extra capacity first? | No, works in place | MaxHealthyPercentage above 100 | maximumPercent above 100 |
| When is a new one ready? | ValidateService hook and ALB health check | InstanceWarmup and health checks | Container and ALB health checks |
| What stops a bad release? | Failed hook, alarms, auto rollback | AutoRollback and CloudWatch alarms | Deployment circuit breaker and alarms |

Two load balancer settings matter just as much. The **health check** decides when a target is considered healthy again. The **deregistration delay**, also called connection draining, is how long the ALB lets in flight requests finish before a target is removed. The default is 300 seconds, which makes every batch slow. Aadhya's requests finished in under 2 seconds, so 30 seconds was plenty.

```bash
aws elbv2 modify-target-group-attributes \
  --target-group-arn arn:aws:elasticloadbalancing:ap-south-1:123456789012:targetgroup/exam-portal/7f3c2a91d4e8b650 \
  --attributes Key=deregistration_delay.timeout_seconds,Value=30
```

*Shorter draining means faster batches, but keep it longer than your slowest normal request.*

![A rolling deployment in the middle of a release, top to bottom. The ALB listener on port 443, highlighted in yellow, sends traffic only to healthy targets. It sends traffic to batch 1, which is done, 3 instances on version 214. A dashed line marked drained goes to batch 2, 3 instances out of service while updating, also yellow. It also sends traffic to batches 3 and 4, 6 instances still on version 213, shown in grey. Both serving groups use the shared MySQL database, shown in black, which must work for version 213 and version 214.](../images/aws-rolling-deployment/1796033276957-220490214.png)

*Mid rollout, two versions serve users at once and share the same database.*

---

## 3. Rolling on EC2 with CodeDeploy

Aadhya moved the release from the Jenkins SSH loop to AWS CodeDeploy with an in-place deployment. CodeDeploy ships with `CodeDeployDefault.OneAtATime`, `CodeDeployDefault.HalfAtATime` and `CodeDeployDefault.AllAtOnce`. One at a time on 12 servers was too slow, and half at a time removed too much capacity during a test, so Aadhya made a custom configuration that keeps 9 hosts healthy, which means 3 at a time.

```bash
aws deploy create-deployment-config \
  --deployment-config-name ThreeAtATime \
  --compute-platform Server \
  --minimum-healthy-hosts type=HOST_COUNT,value=9
```

The `appspec.yml` in the bundle tells the CodeDeploy agent on each instance what to copy and which scripts to run at each lifecycle hook.

```yaml
version: 0.0
os: linux
files:
  - source: /
    destination: /opt/exam-portal
hooks:
  ApplicationStop:
    - location: scripts/stop.sh
      timeout: 60
      runas: root
  AfterInstall:
    - location: scripts/install-deps.sh
      timeout: 300
      runas: root
  ApplicationStart:
    - location: scripts/start.sh
      timeout: 60
      runas: root
  ValidateService:
    - location: scripts/validate.sh
      timeout: 120
      runas: root
```

*appspec.yml at the root of the release bundle.*

The most important hook is `ValidateService`. If it exits with a non zero code, that instance fails, and once too many fail to keep 9 healthy, the whole deployment stops instead of marching on.

```bash
#!/usr/bin/env bash
set -euo pipefail
for attempt in $(seq 1 20); do
  if curl -fsS --max-time 2 http://localhost:3000/health > /dev/null; then
    echo "healthy after ${attempt} checks"
    exit 0
  fi
  sleep 3
done
echo "exam-portal did not become healthy" >&2
exit 1
```

*scripts/validate.sh polls the local health endpoint for up to a minute.*

Because the deployment group is linked to the ALB target group, CodeDeploy also runs `BlockTraffic` before stopping the app and `AllowTraffic` after validation. That is how the 3 instances in a batch leave the load balancer cleanly and come back only when healthy.

![The cycle each batch goes through with CodeDeploy, in two rows. Row one: BlockTraffic deregisters the instance and drains for 30 seconds. Then stop and install copies the version 214 bundle. Then ApplicationStart runs systemctl start. Row two: ValidateService, highlighted in yellow, passes when curl to /health succeeds. Then AllowTraffic registers the instance again once the ALB health check passes. Finally, shown in black, CodeDeploy moves to the next batch or starts an automatic rollback.](../images/aws-rolling-deployment/1796033278886-336961284.png)

*A batch rejoins the load balancer only after its own health check and the ALB agree it is healthy.*

Starting a release and watching it looks like this. The output comes from the AWS CLI v2; your IDs will differ.

```bash
aws deploy create-deployment \
  --application-name exam-portal \
  --deployment-group-name prod \
  --deployment-config-name ThreeAtATime \
  --s3-location bucket=exam-portal-releases,key=exam-portal-v214.zip,bundleType=zip

aws deploy get-deployment --deployment-id d-7XKQ2M9PB \
  --query "deploymentInfo.[status,deploymentOverview]"
```

```plaintext
{
    "deploymentId": "d-7XKQ2M9PB"
}
[
    "InProgress",
    {
        "Pending": 6,
        "InProgress": 3,
        "Succeeded": 3,
        "Failed": 0,
        "Skipped": 0,
        "Ready": 0
    }
]
```

---

## 4. Replacing Instances with ASG Instance Refresh

CodeDeploy changes the app on existing servers. For a new AMI, such as a monthly OS patch, you replace the servers themselves. EC2 Auto Scaling does this with **instance refresh**, which is a rolling replacement driven by the group.

```json
{
  "LaunchTemplate": {
    "LaunchTemplateName": "exam-portal",
    "Version": "7"
  }
}
```

*desired.json, the launch template version every instance should end up on.*

```json
{
  "MinHealthyPercentage": 90,
  "MaxHealthyPercentage": 110,
  "InstanceWarmup": 180,
  "CheckpointPercentages": [25, 100],
  "CheckpointDelay": 600,
  "SkipMatching": true,
  "AutoRollback": true,
  "AlarmSpecification": { "Alarms": ["exam-portal-5xx-high"] }
}
```

*prefs.json, how the refresh is allowed to behave.*

- **MinHealthyPercentage 90 and MaxHealthyPercentage 110:** the group may launch about one extra instance before terminating an old one, so capacity never drops below 90%.
- **InstanceWarmup 180:** a new instance counts as ready only 180 seconds after it is in service.
- **CheckpointPercentages and CheckpointDelay:** pause for 10 minutes after 25% of the group is replaced, so a human or an alarm can catch problems.
- **SkipMatching:** instances already on version 7 are left alone.
- **AutoRollback with an alarm:** if `exam-portal-5xx-high` goes into ALARM, the group rolls back to the previous launch template version on its own.

```bash
aws autoscaling start-instance-refresh \
  --auto-scaling-group-name exam-portal-asg \
  --desired-configuration file://desired.json \
  --preferences file://prefs.json

aws autoscaling describe-instance-refreshes \
  --auto-scaling-group-name exam-portal-asg \
  --query "InstanceRefreshes[0].[Status,PercentageComplete,InstancesToUpdate]" \
  --output text
```

At the 25% checkpoint the output looks like this; your refresh ID will differ.

```plaintext
{
    "InstanceRefreshId": "08b91cf7-8fa6-48af-b6a6-d227f40f1b9b"
}
InProgress	25	9
```

---

## 5. Rolling on Amazon ECS

The results service ran on ECS with Fargate, and the default ECS deployment type is already a rolling update. It is controlled by two percentages of the desired count. With 8 tasks, `minimumHealthyPercent` 100 means 8 tasks must always run, and `maximumPercent` 150 lets ECS start 4 new tasks before stopping old ones.

```json
{
  "cluster": "exam-prod",
  "service": "results-api",
  "taskDefinition": "results-api:42",
  "deploymentConfiguration": {
    "minimumHealthyPercent": 100,
    "maximumPercent": 150,
    "deploymentCircuitBreaker": { "enable": true, "rollback": true }
  }
}
```

*rolling.json, used with aws ecs update-service --cli-input-json file://rolling.json.*

The **deployment circuit breaker** watches whether new tasks reach a steady healthy state. If they keep failing, it marks the deployment failed and, with `rollback` set to true, returns the service to the last completed deployment.

```bash
aws ecs describe-services --cluster exam-prod --services results-api \
  --query "services[0].deployments[].[status,taskDefinition,runningCount,rolloutState]" \
  --output text
```

```plaintext
PRIMARY	arn:aws:ecs:ap-south-1:123456789012:task-definition/results-api:42	4	IN_PROGRESS
ACTIVE	arn:aws:ecs:ap-south-1:123456789012:task-definition/results-api:41	8	COMPLETED
```

---

## 6. Elastic Beanstalk Deployment Policies

Elastic Beanstalk names its options directly, and the choice shows the whole family of rolling styles.

| Policy | What happens | Capacity during deploy | Rollback |
|---|---|---|---|
| All at once | Every instance updated together | Drops to zero briefly | Redeploy the old version |
| Rolling | Batches updated in place | Reduced by one batch | Another rolling deploy |
| Rolling with additional batch | One extra batch launched first | Stays at full capacity | Another rolling deploy |
| Immutable | New instances in a temporary group | Full, plus the new set | Terminate the new instances |
| Traffic splitting | Share of traffic to new instances | Full, plus the new set | Shift traffic back |

```yaml
option_settings:
  aws:elasticbeanstalk:command:
    DeploymentPolicy: RollingWithAdditionalBatch
    BatchSizeType: Percentage
    BatchSize: 25
  aws:autoscaling:updatepolicy:rollingupdate:
    RollingUpdateEnabled: true
    RollingUpdateType: Health
    MaxBatchSize: 2
    MinInstancesInService: 4
```

*.ebextensions/deploy.config. The command namespace controls app deployments; the rollingupdate namespace controls instance replacements after configuration changes.*

---

## 7. The Mixed Version Window and Rollback

For the length of the rollout, v213 and v214 serve users together, and one student can even hit both in a single session. Two rules keep this safe.

- **Backward compatible database changes:** add columns first and remove old ones only in a later release. Never rename a column in the same release that starts using the new name.
- **Compatible APIs and sessions:** new code must accept requests and session data shaped by the old code, and old code must survive data written by the new code.

> 💡 **Rollback is a deployment too**
> 
> When a rolling release fails, CodeDeploy auto rollback does not undo anything magically. It starts a new deployment of the last good revision, batch by batch. Keep the previous bundle in S3, keep rollback enabled on alarms, and know that undoing 12 servers takes about as long as releasing to them.

---

## 8. Aadhya's Next Hotfix, Done Properly

Three weeks later another urgent fix had to ship at 6:45 PM during a live mock test. This time the release looked like this.

1. **Prepare:** deregistration delay set to 30 seconds and the ALB health check pointed at `/health` every 10 seconds.
2. **Configure:** deployment group `prod` uses `ThreeAtATime`, with auto rollback on failure and on the `exam-portal-5xx-high` alarm.
3. **Release:** Jenkins now runs `aws deploy create-deployment` instead of the SSH loop.
4. **Watch:** four batches of 3 instances, about 2 minutes each, while 9 servers keep serving.
5. **Confirm:** the 5xx alarm stays in OK and all 12 targets show healthy.

The fix went live in 9 minutes. Students saw no error page, the 5xx count stayed at zero, and the AWS bill did not change by a rupee.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: rolling keeps most of the fleet serving, so users see no downtime when health checks are right.
- Reality: a failing batch can stop the rollout, so only a few servers ever run bad code.
- Reality: rollback takes about as long as the release, which is fine for most services.
- Reality: the main cost is a short mixed version window, not money.

**❌ Cons**

- Myth: rolling still causes downtime because servers restart.
- Myth: a bad release always reaches the whole fleet.
- Myth: you cannot roll back a rolling deployment.
- Myth: rolling is only for teams that cannot afford blue-green.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Health check on / instead of a real health endpoint | Broken instances rejoin the ALB | Check an endpoint that tests the app and its dependencies |
| Leaving deregistration delay at 300 seconds | Each batch waits 5 minutes for nothing | Match it to your slowest normal request |
| Batch size of half the fleet at peak | Remaining servers overload | Keep enough healthy capacity, or add a surge batch |
| Dropping a column in the same release | Old version crashes mid rollout | Expand first, contract in a later release |
| No alarm linked to rollback | Bad code keeps rolling forward | Tie a 5xx or latency alarm to auto rollback |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a rolling deployment? | Batches on the same fleet, removed from the load balancer, updated, health checked, returned |
| Rolling vs blue-green? | No extra environment, but a mixed version window and slower rollback |
| How do you choose batch size? | Capacity left must handle peak load; smaller batches limit blast radius |
| How does ECS do it? | minimumHealthyPercent, maximumPercent, circuit breaker with rollback |
| What breaks during the mixed window? | Schema changes, API contracts, sessions; use expand and contract |

#### A weak answer and a strong one

> Rolling deployment means we update servers one by one so there is no downtime.

> We update the fleet in batches. Each batch is drained from the ALB, updated, validated by a health check hook and put back, while the rest serves traffic. On EC2 I used a CodeDeploy config with 9 of 12 hosts kept healthy and auto rollback on a 5xx alarm. Both versions run together for a few minutes, so database changes must be backward compatible.

The strong answer explains the mechanism, names real settings and admits the trade-off, which is exactly what an interviewer probes next.

---

## 11. Try This Today

Practise on the AWS free tier in about 40 minutes, and delete everything when you finish.

- **Build:** a launch template with a small user data script that serves a page showing version 1, then an Auto Scaling group of 3 t3.micro or t2.micro instances behind an ALB.
- **Change:** create launch template version 2 that shows version 2.
- **Roll:** run `start-instance-refresh` with MinHealthyPercentage 66 and refresh the ALB URL in a loop with `curl` to watch versions mix and then settle.
- **Clean up:** delete the group, the ALB and the target group so nothing keeps billing.

---

## 12. Key Takeaways

- A rolling deployment updates the existing fleet in batches while the rest keeps serving.
- Minimum healthy capacity, surge, health checks and draining are the knobs on every AWS service.
- CodeDeploy handles in-place app updates; ASG instance refresh replaces whole instances.
- ECS uses minimumHealthyPercent, maximumPercent and the deployment circuit breaker.
- Two versions run together for a while, so schema and API changes must be backward compatible.
- Next up is **Deployment Strategies**, which compares all at once, rolling, blue-green, canary and linear releases and shows how to pick one for each service.
