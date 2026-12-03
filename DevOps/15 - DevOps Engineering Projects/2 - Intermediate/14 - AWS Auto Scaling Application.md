# AWS Auto Scaling Application

*DevOps Engineering Projects › intermediate*

Source: https://algorithmxlr8.io/devops/engineering/home/projects/devops-engineering-project-aws-auto-scaling-application

Imagine your app suddenly gets featured somewhere and traffic spikes ten times overnight. A fixed number of servers either falls over under the load or sits mostly idle burning money the rest of the year waiting for a spike that might never come again.

Auto Scaling solves both sides of this problem at once. It adds capacity automatically the moment real demand shows up and removes that same capacity automatically once demand drops back down. You pay for roughly what you use instead of a fixed guess made once and never revisited.

The earlier AWS 3-Tier Web Application project touched Auto Scaling briefly. This project goes deep into every piece of it. Different scaling policy types cooldown periods lifecycle hooks and how a scale in event decides which instance to remove. Every command is explained before you run it.

![Rising traffic gets noticed by an Auto Scaling Group which launches new instances automatically to stay responsive](../images/devops-engineering-project-aws-auto-scaling-application/1787142284318-711083132.png)

*This is the entire promise of Auto Scaling in one picture.*

---

## 1. What You Will Build

> 💡 **Overview**
> 
> A fully configured Auto Scaling Group with multiple real scaling policies proven with actual load. Lifecycle hooks scheduled scaling and complete visibility into every scaling decision.- Build a launch template and an Auto Scaling Group from scratch
> - Add a target tracking scaling policy based on CPU
> - Watch real load trigger a real scale out event
> - Watch the fleet scale back in once load drops
> - Add a step scaling policy for a custom metric
> - Add scheduled scaling for predictable daily traffic
> - Add a lifecycle hook that drains connections before termination
> - Configure a warm pool to speed up scale out
> - Choose an instance termination policy
> - Monitor every scaling decision through its full history
> 

---

## 2. Prerequisites

- An AWS account with permission to create EC2 instances Auto Scaling Groups and CloudWatch alarms
- The AWS CLI installed and configured with valid credentials
- Basic comfort with a terminal and EC2 concepts. This is covered in the AWS 3-Tier Web Application project
- About 90 to 120 minutes of free time to go through every step without rushing

---

## 3. Concepts You Should Know First

This section explains every idea this project depends on in plain language before you touch the AWS console. If you already tune Auto Scaling Groups every day feel free to skip ahead to the architecture section.

### 3.1 What Is an Auto Scaling Group

An Auto Scaling Group is a collection of EC2 instances AWS manages as one unit. It launches new instances when needed and terminates extra ones automatically. It always works to keep the actual count matching what you have configured.

The group itself is a management layer sitting on top of plain EC2 instances rather than a special instance type. Any instance it launches is just a regular EC2 instance that happens to be tagged and tracked as belonging to this group.

This is exactly why every AWS CLI command in this project targets the group by name rather than any individual instance. The group is always the real unit of management even though instances are what run your code.

### 3.2 What Is a Launch Template

A launch template captures every setting a new instance needs. That includes its AMI its instance type its security groups and its startup script saved as one reusable definition the group launches from every single time.

A launch template can hold multiple numbered versions at once. The Auto Scaling Group can be pointed at a specific version or configured to always use whichever version is currently marked as the default.

Updating an existing instance's configuration is never done by editing a running instance directly. A new launch template version gets created instead and future instances simply launch from that newer version going forward.

### 3.3 What Is Desired Minimum and Maximum Capacity

Minimum is the fewest instances ever allowed to run. Maximum is the most instances ever allowed to run. Desired is the actual target the group tries to maintain right now always somewhere between those two boundaries.

The group never lets desired capacity drift outside the minimum and maximum boundaries even if a scaling policy technically asks for something beyond them. Both act as hard limits that always win.

Setting minimum and maximum too close together removes most of the real benefit of Auto Scaling in the first place. There is barely any room left for the group to respond to changing demand.

### 3.4 What Is a Scaling Policy

A scaling policy is a rule deciding exactly when and by how much the group's desired capacity should change. Different policy types react to different kinds of signals covered individually in the next few sections.

More than one scaling policy can be attached to the same group at the same time. This is exactly what this project does in steps 5 and 9. Each one reacts to a different signal independently.

This is exactly why step 9 adds a second policy directly on top of step 5's existing one. Both stay active on the same group at the same time without any conflict.

### 3.5 What Is Target Tracking Scaling

Target tracking scaling picks one metric like average CPU and a target value like 50 percent. It then automatically adjusts capacity up or down to keep that metric near the target. It is the simplest policy type since you never calculate the scaling math yourself.

Behind the scenes target tracking is really managing a pair of CloudWatch alarms for you automatically. One is for scaling out and one is for scaling in so you never have to create either alarm by hand.

You can view these two automatically created alarms directly in the CloudWatch console even though you never had to write either one by hand yourself.

### 3.6 What Is Step Scaling

Step scaling lets you define different sized responses for different sized breaches of a threshold. A small breach adds one instance. A large breach adds several at once. This gives finer control than target tracking's single smooth response.

Step scaling requires you to create and manage the underlying CloudWatch alarm yourself unlike target tracking which handles that part automatically. This gives you more control at the cost of a little more setup work.

This tradeoff is exactly why most teams start with target tracking as their primary policy and only add step scaling later once they have identified a real spiky metric that needs that finer proportional control.

### 3.7 What Is Scheduled Scaling

Scheduled scaling changes capacity at a specific time you set in advance. This is useful for traffic patterns you already know about like a daily 9am surge rather than waiting for a metric based policy to react after the fact.

A scheduled action can also be set to recur. That is exactly what step 10 configures with a daily cron style recurrence so you never have to manually recreate the same schedule every single day.

A one time non recurring action is equally valid for a single known event like a planned marketing campaign. Simply omit the recurrence field and provide a fixed start time instead.

### 3.8 What Is a Cooldown Period

A cooldown period is a short pause after a scaling action during which the group ignores further alarms. Without one a single sustained spike could trigger several scaling actions in rapid succession before earlier instances even finish starting up.

Target tracking policies manage their own internal cooldown logic separately from this group wide default. This is why step 8 is more directly relevant to the step scaling policy added in step 9.

This distinction matters most while testing. Step 6's scale out and step 7's scale in are both driven by the target tracking policy's own internal timing rather than the group's DefaultCooldown value shown in step 8.

### 3.9 What Is a Lifecycle Hook

A lifecycle hook pauses an instance in a transition state most commonly right before termination. This gives you time to run a script like draining active connections before the instance disappears.

A hook also exists for the launch side of the lifecycle. It lets you run a warm up script and confirm an instance is truly ready before the group ever routes real traffic to it.

The launch side hook uses the exact same put-lifecycle-hook command shown in step 11. It only needs EC2_INSTANCE_LAUNCHING as the lifecycle-transition value instead of EC2_INSTANCE_TERMINATING.

### 3.10 What Is a Warm Pool

A warm pool keeps a small number of pre initialized instances on standby in a stopped or stopped hibernated state. When a real scale out event happens the group can pull from this pool instead of booting a completely fresh instance from scratch. This cuts the time it takes to add capacity.

A stopped warm pool instance is billed for its storage but not for compute time while sitting idle. It is a real middle ground between paying full price for a permanently running instance and accepting a slower cold start.

Choosing Running instead of Stopped as the warm pool state trades that storage only savings for an even faster response time. You pay full compute price for instances sitting idle in the pool.

### 3.11 What Is a CloudWatch Alarm

A CloudWatch alarm watches one metric and changes state the moment that metric crosses a threshold you define. A scaling policy is what listens for that alarm state change and reacts to it.

An alarm can watch a standard AWS metric like CPU or a completely custom metric your own application publishes. That is exactly what step 10 covers by publishing a custom metric of its own.

A single alarm can also be shared across more than one scaling policy or even more than one Auto Scaling Group at once. This helps when several groups need to react to the exact same underlying signal.

### 3.12 What Is a Health Check Grace Period

A grace period gives a freshly launched instance time to finish booting and start passing its health check before the group considers marking it unhealthy and replacing it. This avoids a loop where a slow starting instance gets killed and relaunched over and over.

This grace period only applies to health checks the group itself performs. A separate load balancer health check if one is attached runs on its own independent timing and needs its own separate configuration.

Both checks ultimately feed into the same overall instance health status the group tracks. They just arrive from two independent sources on two independent schedules.

### 3.13 What Is an Instance Termination Policy

A termination policy decides which specific instance gets removed first during a scale in event when several are equally valid candidates. Common choices include the oldest instance or whichever one is closest to its next full hour of billing.

A custom Lambda based termination policy is also possible for an unusual requirement. The built in policies covered here handle the overwhelming majority of real world cases without any extra code.

Multiple built in termination policies can also be listed together in a priority order. This lets the group fall back to a second rule only when the first one still leaves more than one equally valid candidate to choose from.

### 3.14 What Is Sudo

Installing software and running scripts on any instance in this project still needs administrator rights. sudo stands for superuser do. It temporarily runs a single command with full administrator rights after checking your password.

### 3.15 What Is Predictive Scaling

Predictive scaling forecasts future load using historical patterns and machine learning then scales ahead of time before a metric even crosses its threshold. It works best for a workload with a repeating pattern such as traffic that spikes at roughly the same time every weekday.

Amazon builds this forecast using at least 14 days of historical data when available. It compares predicted demand against your target metric the same way target tracking already does for real time demand.

A brand new group with no history yet simply falls back to reactive scaling through its other attached policies until enough real data accumulates for a forecast to become available.

### 3.16 What Is a Scaling Cooldown vs an Instance Warmup Time

A cooldown from section 3.8 applies to the whole group after any scaling action. Instance warmup time is a separate per instance setting for target tracking specifically. It tells the policy how long a fresh instance needs before its metrics should count toward future scaling decisions.

Getting warmup time wrong in either direction causes a real problem. Too short and a booting instance's inflated metrics get counted prematurely. Too long and an overloaded fleet waits longer than necessary before the policy reacts to real sustained demand.

180 seconds used in step 20 works well for a lightweight Node.js app. A heavier Java based app with a longer startup routine would need a larger value tuned to its own real boot time.

### 3.17 What Is a Suspended Process

Any individual Auto Scaling process such as the launch or terminate process itself can be suspended temporarily. This is useful during a maintenance window where you want the group to stop reacting automatically without deleting the group's configuration.

Suspending the wrong process for too long is a common real world mistake. Forgetting to resume the HealthCheck process after a maintenance window can leave unhealthy instances running undetected for far longer than intended.

---

## 4. Architecture Overview

> 💡 **Overview**
> 
> A launch template defines what a new instance looks like. An Auto Scaling Group uses that template to maintain a desired count of instances between a minimum and a maximum. A CloudWatch alarm watches a metric and a scaling policy reacts to that alarm by adjusting the group's desired capacity. The group then fulfills that by launching or terminating instances.

![A launch template feeds an Auto Scaling Group whose capacity a CloudWatch alarm and scaling policy adjust automatically](../images/devops-engineering-project-aws-auto-scaling-application/1787142284710-462594619.png)

*This is the exact chain every scaling decision in this project flows through.*

### 4.1 Why Target Tracking Is Usually the Right Default

Target tracking requires the least tuning of the three policy types and reacts smoothly to gradually changing load. This matches how most real applications behave day to day.

| Policy Type | Best Fit |
|---|---|
| Target Tracking | Smooth gradual load changes and the right default for most apps |
| Step Scaling | Load that spikes sharply and needs a proportional response |
| Scheduled Scaling | Traffic patterns you already know about in advance |

### 4.2 How a Scale-In Event Decides Which Instance to Terminate

When capacity needs to drop the group first narrows candidates down to whichever availability zone currently has the most instances keeping the fleet balanced. Among instances in that zone the termination policy from section 3.13 picks the specific one to remove.

![A scale in event applies a termination policy like oldest instance or nearest to the next billing hour to pick which instance goes](../images/devops-engineering-project-aws-auto-scaling-application/1787142285326-836280793.png)

*This is exactly the decision your termination policy setting controls.*

### 4.3 Why Multiple Policies Can Coexist Safely

This project attaches both a target tracking policy and a step scaling policy to the same group. Each policy independently proposes a desired capacity and the group always adopts whichever proposal asks for the most capacity at any given moment. The two policies never fight each other.

This same highest wins rule is exactly why adding more scaling policies to a group is always safe from a correctness standpoint. The worst case is simply that one policy's recommendation goes unused for a moment and never that two policies actively conflict and produce an invalid capacity.

---

## 5. Step by Step Implementation

### Step 1: Launch a Base Instance

Launch one instance with the app already installed so its exact setup can become a reusable launch template next.

Getting this base instance working end to end before touching the launch template saves real time later. A broken launch template only reveals its problem once a new instance fails to boot correctly.

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install nodejs -y
mkdir ~/app && cd ~/app
npm init -y && npm install express
```

```javascript
const express = require('express');
const app = express();
const PORT = 3000;

app.get('/health', (req, res) => {
  res.status(200).send('OK');
});

app.listen(PORT, () => {
  console.log(`App running on port ${PORT}`);
});
```

```bash
sudo npm install -g pm2
pm2 start app.js --name app
pm2 startup
pm2 save
```

### Step 2: Create a Launch Template

Capture this instance's exact configuration as a reusable launch template. This ties back to the concept from section 3.2.

1. In the EC2 console click Launch Templates then Create launch template
2. Name it asg-launch-template
3. Select the AMI and instance type matching your base instance
4. Attach a security group allowing port 80 and port 3000
5. Under Advanced Details paste a user data script that starts the app automatically on boot

```bash
#!/bin/bash
cd /home/ubuntu/app
pm2 start app.js --name app
```

### Step 3: Create an Auto Scaling Group

1. In the EC2 console click Auto Scaling Groups then Create Auto Scaling group
2. Name it demo-asg and select asg-launch-template
3. Choose two subnets across two availability zones
4. Set minimum capacity to 2 desired capacity to 2 and maximum capacity to 6

> 💡 **Verify**
> 
> The group's instance list should show two instances reaching the InService state within a few minutes.

### Step 4: Confirm the Health Check Grace Period

Set a sensible grace period so a slow booting instance is not killed before it even gets a chance to pass its first health check. This ties back to the concept from section 3.12.

This value should comfortably exceed how long your own app takes to fully start based on real observed boot time rather than a guess. Setting it too short defeats the entire purpose of having a grace period at all.

```bash
aws autoscaling update-auto-scaling-group --auto-scaling-group-name demo-asg --health-check-grace-period 120
```

### Step 5: Add a Target Tracking Scaling Policy

Add a CPU based policy. This ties back to the concept from section 3.5.

A TargetValue of 50 is a reasonable starting point for most workloads. It leaves roughly half of each instance's CPU headroom to absorb a sudden burst while new capacity is still spinning up in response.

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name demo-asg \
  --policy-name cpu-target-tracking \
  --policy-type TargetTrackingScaling \
  --target-tracking-configuration '{"PredefinedMetricSpecification":{"PredefinedMetricType":"ASGAverageCPUUtilization"},"TargetValue":50.0}'
```

![The group adds instances when average CPU rises above the target and removes them when it falls back below it](../images/devops-engineering-project-aws-auto-scaling-application/1787142284788-264492096.png)

*This is exactly what the policy above just configured.*

### Step 6: Simulate Load and Watch It Scale Out

```bash
sudo apt install stress -y
ssh ubuntu@<instance-ip> "stress --cpu 4 --timeout 300"
```

> 💡 **Verify**
> 
> Watch the Auto Scaling Group's Activity tab. Within a few minutes of sustained high CPU new instances should begin launching automatically.

### Step 7: Watch It Scale Back In

Stop the stress command and wait. Once average CPU drops back below the target the group removes the extra capacity on its own.

Scale in intentionally happens more cautiously than scale out across AWS in general. Removing capacity too aggressively risks a fresh spike catching the fleet undersized right after it just shrank.

> 💡 **Verify**
> 
> The Activity tab should eventually show a terminate instance event bringing the group back down toward its original size.

### Step 8: Understand the Cooldown Period

Check the default cooldown value and see how it prevented rapid repeated scaling during step 6's test. This ties back to the concept from section 3.8.

```bash
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names demo-asg --query 'AutoScalingGroups[0].DefaultCooldown'
```

![A cooldown timer starts after every scaling action and ignores new alarms until it finishes to prevent overreacting to the same spike](../images/devops-engineering-project-aws-auto-scaling-application/1787142285218-860337977.png)

*This single setting is what kept step 6's test from launching far more instances than needed.*

### Step 9: Add a Step Scaling Policy

Add a policy with different sized responses for different sized breaches. This ties back to the concept from section 3.6.

The step ranges in this policy are measured relative to the alarm's own threshold rather than as raw metric values. A MetricIntervalLowerBound of 0 means right at the threshold and not a literal zero on the underlying metric scale.

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name demo-asg \
  --policy-name step-scale-out \
  --policy-type StepScaling \
  --adjustment-type ChangeInCapacity \
  --step-adjustments MetricIntervalLowerBound=0,MetricIntervalUpperBound=20,ScalingAdjustment=1 MetricIntervalLowerBound=20,ScalingAdjustment=3
```

![A small threshold breach adds one instance while a large breach adds three at once instead of one smooth continuous response](../images/devops-engineering-project-aws-auto-scaling-application/1787142284869-916011199.png)

*This proportional response is exactly what step scaling adds on top of target tracking.*

### Step 10: Add Scheduled Scaling

Add capacity ahead of a known daily traffic pattern. This ties back to the concept from section 3.7.

A scheduled action's min-size change is temporary only in the sense that it applies starting at its scheduled time. It stays in effect until either a later scheduled action changes it again or someone updates it manually.

```bash
aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name demo-asg \
  --scheduled-action-name scale-up-business-hours \
  --recurrence "0 9 * * *" \
  --min-size 4 --desired-capacity 4
```

```bash
aws autoscaling put-scheduled-update-group-action \
  --auto-scaling-group-name demo-asg \
  --scheduled-action-name scale-down-overnight \
  --recurrence "0 23 * * *" \
  --min-size 2 --desired-capacity 2
```

![Capacity is raised proactively before business hours and lowered again overnight based on a fixed schedule](../images/devops-engineering-project-aws-auto-scaling-application/1787142285164-244770717.png)

*This is exactly what the two scheduled actions above just configured.*

### Step 11: Add a Lifecycle Hook Before Termination

Add a hook that pauses termination long enough to drain active connections cleanly. This ties back to the concept from section 3.9.

Choosing 120 seconds as the heartbeat timeout in this project is a reasonable default for a small app with short lived connections. A workload with longer running requests such as a file upload would need a longer timeout tuned to its own real connection duration.

```bash
aws autoscaling put-lifecycle-hook \
  --auto-scaling-group-name demo-asg \
  --lifecycle-hook-name drain-connections \
  --lifecycle-transition autoscaling:EC2_INSTANCE_TERMINATING \
  --heartbeat-timeout 120
```

![A lifecycle hook pauses a terminating instance so a draining script can run before it disappears](../images/devops-engineering-project-aws-auto-scaling-application/1787142285272-709556024.png)

*This 120 second pause is exactly what gives connections time to finish before termination proceeds.*

### Step 12: Test the Lifecycle Hook

Manually terminate an instance and confirm it enters the Terminating:Wait state instead of disappearing immediately.

Marking an instance unhealthy this way is a safe deliberate way to trigger the exact same termination path a real failed health check would without needing to wait for an actual problem to happen naturally.

```bash
aws autoscaling set-instance-health --instance-id <instance-id> --health-status Unhealthy
```

> 💡 **Verify**
> 
> The instance's lifecycle state should show Terminating:Wait for up to 120 seconds before moving to Terminated. This is exactly the pause the hook was designed to create.

### Step 13: Complete the Lifecycle Action

A real draining script would run some cleanup then explicitly tell AWS it is finished instead of only waiting out the full timeout every single time.

A production draining script commonly runs a command telling the load balancer to stop sending new requests to this specific instance first. It then waits for any already in flight request to finish naturally before calling complete-lifecycle-action.

This exact pattern of draining a connection cleanly before removal is the same underlying idea a rolling deployment relies on. It is just triggered by a scaling event here instead of a new code release.

```bash
aws autoscaling complete-lifecycle-action --auto-scaling-group-name demo-asg --lifecycle-hook-name drain-connections --lifecycle-action-result CONTINUE --instance-id <instance-id>
```

### Step 14: Configure a Warm Pool

Reduce scale out latency by keeping a couple of pre initialized instances ready to go. This ties back to the concept from section 3.10.

A warm pool trades a small ongoing storage cost for a meaningfully faster scale out response. This is worth it for a workload where the first few minutes of a sudden spike matter to end users.

```bash
aws autoscaling put-warm-pool --auto-scaling-group-name demo-asg --min-size 2 --pool-state Stopped
```

> 💡 **Verify**
> 
> The group's Warm pool tab should show two instances in a Stopped state ready to be started quickly the next time a real scale out event happens.

### Step 15: Set an Instance Termination Policy

Choose a specific rule for which instance gets removed first during a scale in. This ties back to the concept from section 3.13.

OldestInstance is a reasonable default for most stateless workloads. A team running long lived batch jobs on some instances instead might prefer ClosestToNextInstanceHour to minimize wasted partial hour billing.

```bash
aws autoscaling update-auto-scaling-group --auto-scaling-group-name demo-asg --termination-policies OldestInstance
```

### Step 16: Monitor Scaling Activity History

```bash
aws autoscaling describe-scaling-activities --auto-scaling-group-name demo-asg
```

> 💡 **Verify**
> 
> This should list every scale out and scale in event from this project so far each with a timestamp and the exact reason it happened.

### Step 17: Add an SNS Notification for Scaling Events

```bash
aws sns create-topic --name asg-notifications
aws autoscaling put-notification-configuration \
  --auto-scaling-group-name demo-asg \
  --topic-arn <sns-topic-arn> \
  --notification-types autoscaling:EC2_INSTANCE_LAUNCH autoscaling:EC2_INSTANCE_TERMINATE
```

Subscribe your own email to this SNS topic so every future scaling event sends you a real notification instead of you needing to check the console.

### Step 18: Load Test End to End

```bash
sudo apt install apache2-utils -y
ab -n 200000 -c 300 http://<instance-or-lb-ip>/health
```

> 💡 **Verify**
> 
> Watch every piece built in this project react together. CloudWatch alarms fire scaling policies adjust capacity and lifecycle hooks run cleanly as instances come and go.

![Changing load triggers an alarm which a scaling policy reacts to while lifecycle hooks run cleanly as the fleet matches real demand](../images/devops-engineering-project-aws-auto-scaling-application/1787142285379-753407078.png)

*Every piece built across this project chained together into one working system.*

---

## 6. Testing the Full Setup

Working through this checklist right after step 23 while every policy and hook is still fresh keeps the whole system easy to reason about. Several pieces here interact directly with each other.

Before calling this project done run through every check below in order. This is exactly how a real Auto Scaling setup gets verified before it is trusted for production traffic.

- The group launches its initial desired count of instances successfully
- Sustained CPU load triggers a real scale out event within a few minutes
- Capacity scales back in once load drops and the cooldown period passes
- A step scaling breach adds a proportionally larger number of instances for a larger breach
- A scheduled action changes capacity at its configured time
- Terminating an instance pauses it in Terminating:Wait until the lifecycle hook completes
- Scaling activity history shows a clear timestamped reason for every single action

```bash
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names demo-asg --query 'AutoScalingGroups[0].Instances[*].[InstanceId,HealthStatus]'
```

> 💡 **Verify**
> 
> Every instance listed should show HealthStatus as Healthy. This confirms the group is currently in a fully stable state.

### Step 19: Suspend a Process During Maintenance

Pause automatic launching without deleting the group at all. This ties back to the concept from section 3.17.

Suspending Launch specifically still allows Terminate to keep working normally. An unhealthy instance during this window would still get removed. It just would not be replaced with a fresh one until you resume the process.

Suspending Terminate as well is the safer choice during real maintenance work if you want the fleet to stay completely frozen at its current size and composition until you are fully done.

```bash
aws autoscaling suspend-processes --auto-scaling-group-name demo-asg --scaling-processes Launch
```

> 💡 **Verify**
> 
> A CPU spike triggered manually during this suspension should no longer launch a new instance. Confirm this by checking the Activity tab shows nothing new.

```bash
aws autoscaling resume-processes --auto-scaling-group-name demo-asg --scaling-processes Launch
```

### Step 20: Set an Instance Warmup Time

Tell target tracking to ignore a fresh instance's metrics for a short window while it settles in. This ties back to the concept from section 3.16.

```bash
aws autoscaling put-scaling-policy --auto-scaling-group-name demo-asg --policy-name cpu-target-tracking --policy-type TargetTrackingScaling --estimated-instance-warmup 180 --target-tracking-configuration '{"PredefinedMetricSpecification":{"PredefinedMetricType":"ASGAverageCPUUtilization"},"TargetValue":50.0}'
```

Without this a freshly launched instance still warming up its own application could report artificially high CPU and trigger an unnecessary second scale out on top of the first.

### Step 21: Enable Predictive Scaling

Turn on forecasting for a workload with a repeating daily pattern. This ties back to the concept from section 3.15.

```bash
aws autoscaling put-scaling-policy \
  --auto-scaling-group-name demo-asg \
  --policy-name predictive-cpu \
  --policy-type PredictiveScaling \
  --predictive-scaling-configuration '{"MetricSpecifications":[{"TargetValue":50,"PredefinedMetricPairSpecification":{"PredefinedMetricType":"ASGCPUUtilization"}}],"Mode":"ForecastAndScale"}'
```

> **Needs History First**
> 
> Predictive scaling needs at least 24 hours of real metric history before it can produce a meaningful forecast. Expect it to run in ForecastOnly mode showing you its prediction before you ever switch it to ForecastAndScale for real.

### Step 22: Attach the Group to a Load Balancer Target Group

Connect this Auto Scaling Group to a load balancer so new instances automatically start receiving real traffic the moment they pass their health check.

A newly launched instance stays in an initial state until the load balancer's own health check passes. It will not receive real traffic during the brief window while it is still starting up.

```bash
aws autoscaling attach-load-balancer-target-groups --auto-scaling-group-name demo-asg --target-group-arns <target-group-arn>
```

> 💡 **Verify**
> 
> The target group's Targets tab should show every instance from demo-asg registering automatically with no manual step needed on your part.

### Step 23: Set an ELB Health Check Type

Switch the group's health check source from EC2 status checks to the load balancer's own health check. This better reflects whether the app itself is responding correctly.

Setting health-check-type to ELB without also having a real load balancer attached from step 22 first would leave the group with no health signal at all. Always confirm the attachment finished successfully before making this switch.

```bash
aws autoscaling update-auto-scaling-group --auto-scaling-group-name demo-asg --health-check-type ELB --health-check-grace-period 120
```

With this change an instance that is running fine at the operating system level but whose app has crashed will now correctly get marked unhealthy and replaced. A plain EC2 status check alone would miss this entirely.

### Step 24: Add a Custom CloudWatch Metric

Publish a metric your app itself computes such as active connection count so a scaling policy can react to something more specific than raw CPU.

```bash
aws cloudwatch put-metric-data --namespace CustomApp --metric-name ActiveConnections --value 45 --dimensions AutoScalingGroupName=demo-asg
```

> 💡 **Verify**
> 
> This custom metric should appear under the CustomApp namespace in the CloudWatch console within a couple of minutes of being published.

### Step 25: Scale Based on the Custom Metric

Point step scaling's underlying alarm at this custom metric instead of a built in one like CPU.

```bash
aws cloudwatch put-metric-alarm \
  --alarm-name high-active-connections \
  --namespace CustomApp \
  --metric-name ActiveConnections \
  --statistic Average \
  --period 60 \
  --threshold 100 \
  --comparison-operator GreaterThanThreshold \
  --evaluation-periods 2 \
  --alarm-actions <step-scaling-policy-arn>
```

evaluation-periods set to 2 means the metric needs to stay above the threshold for two full periods in a row before the alarm fires. This avoids a reaction to one brief momentary blip.

> **Publish This On a Schedule**
> 
> A one time put-metric-data call like step 24's is only for demonstration. A real setup would have the app itself publish this metric continuously on its own typically every 60 seconds using an AWS SDK from inside the application code.

---

## 7. Troubleshooting Common Issues

Most Auto Scaling issues trace back to one of three places. The CloudWatch metric a policy depends on the launch template's own configuration or a timing setting like a cooldown or grace period being too short.

1. New instances launch but fail their health check repeatedly. Check the grace period from step 4 first. A slow starting app needs enough time before the group starts judging it.
2. Target tracking never seems to trigger a scale out. Confirm the CloudWatch metric it references is reporting real data by checking the metric directly in the CloudWatch console.
3. Step scaling adds far more instances than expected for a small breach. Recheck the MetricIntervalLowerBound and MetricIntervalUpperBound values. An overlapping or misordered range can trigger the wrong step.
4. Scheduled scaling never fires at the configured time. Confirm the recurrence field uses valid cron syntax and that the time is specified in UTC rather than your own local timezone.
5. An instance stays stuck in Terminating:Wait forever. This means complete-lifecycle-action from step 13 was never called. Either automate it inside your draining script or it will eventually time out on its own after the configured heartbeat timeout.
6. Warm pool instances never get used during a real scale out. Confirm the warm pool's min-size is set high enough to cover the burst you are testing with.

---

## 8. Cleaning Up

```bash
aws autoscaling delete-auto-scaling-group --auto-scaling-group-name demo-asg --force-delete
aws ec2 delete-launch-template --launch-template-name asg-launch-template
```

> **Billing Reminder**
> 
> A warm pool's stopped instances still incur storage charges even while stopped. Confirm the group deletion above also cleaned up the warm pool. Check the EC2 console directly for any instance left behind.

> **Check Scheduled Actions Too**
> 
> Delete any scheduled actions created in step 10 separately since they persist independently and could otherwise try to resize a group that no longer exists on its next scheduled run time.

---

## 9. What You Learned

The concepts in this project apply identically whether the underlying compute is EC2 instances as built here or a container based workload on ECS. Only the exact API calls change.

This project went far deeper into Auto Scaling than the brief mention in the earlier three tier project.

- The real difference between target tracking step and scheduled scaling
- Why a cooldown period prevents overreacting to a single sustained spike
- How a lifecycle hook gives you a controlled window before an instance disappears
- How a warm pool cuts scale out latency by pre initializing instances
- How an instance termination policy decides which instance goes during scale in
- How to watch a complete history of every scaling decision a group has ever made
- How to get notified the moment a scaling event happens instead of checking manually

---

## 10. Next Steps

Once this feels comfortable push yourself a little further with these natural follow ups.

- Put this exact Auto Scaling Group behind the Application Load Balancer from the AWS 3-Tier Web Application project
- Manage this entire setup as Terraform code instead of raw AWS CLI commands
- Add predictive scaling which uses machine learning to anticipate load ahead of a metric crossing its threshold
- Explore scaling a container based workload with ECS Fargate instead of raw EC2 instances
