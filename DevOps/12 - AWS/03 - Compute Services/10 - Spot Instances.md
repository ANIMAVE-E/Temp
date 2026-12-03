# Spot Instances

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-spot-instances

Aadhya worked as a platform engineer at an edtech company in Pune. Every night the team transcoded the day's recorded lectures into five resolutions so that 6,000 students could watch them on patchy mobile networks the next morning. The job ran on 30 `c6i.2xlarge` On-Demand instances for about eight hours, and the compute bill for that one pipeline was close to ₹2.1 lakh a month. The CFO circled the number in a review and asked a simple question: why are we paying full price for work that happens while everyone sleeps?

Aadhya had read that Spot Instances were up to 90 percent cheaper, so the next week the launch script was switched to Spot. Same instance type, same subnet in `ap-south-1a`, nothing else changed. For four nights it was perfect. On the fifth night at 1:40 AM AWS reclaimed 18 of the 30 machines within a few minutes. Every half finished video restarted from zero, the pipeline finished at 11:20 AM, and support received 300 complaints about missing lectures. The idea was right. The design was not.

This lesson covers what Aadhya learned next: how Spot actually works, how to read the warning AWS gives you, and how to build a fleet that shrugs off interruptions.

![Map of this topic. A black header node named Spot Instances points to six parts. What Spot is, cheap spare capacity. Two minute warning, drain and checkpoint. Price checks, history and scores. Spot in an ASG, many types and zones. Workload fit, restartable work. And interview questions, what they ask.](../images/aws-spot-instances/1796032741507-492862996.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Spot Instance Actually Is

> 💡 **In one line**
> 
> A Spot Instance is a normal EC2 instance running on spare AWS capacity at a large discount, which AWS can take back with a two minute warning whenever it needs that capacity again.

AWS keeps a lot of hardware idle so that On-Demand customers can launch instances at any moment. Rather than leave it unused, AWS sells that spare capacity as **Spot**. The machine is identical: same CPU, same AMI, same EBS volumes, same networking. Only the deal is different.

- **Price:** often 60 to 90 percent below On-Demand. The Spot price for each instance type in each Availability Zone moves slowly with long term supply and demand.
- **No bidding:** the old bidding model ended in 2017. You simply pay the current Spot price. You can set a maximum price, but by default it is the On-Demand price, so you never pay more than On-Demand.
- **Interruption:** when AWS needs the capacity back, it gives a two minute notice and then terminates, stops or hibernates the instance.
- **Capacity pool:** one instance type in one Availability Zone, for example `c6i.2xlarge` in `ap-south-1a`. Each pool has its own price and its own chance of interruption.

Aadhya's first attempt used exactly one pool. When that pool got tight, everything in it went at once.

---

## 2. How Interruptions Work

Most Spot Instances run for hours or days without a problem. AWS publishes the historical interruption rate per instance type in the **Spot Instance Advisor**, in bands such as under 5 percent and 5 to 10 percent. When an interruption does come, it follows a fixed sequence.

![Interruption sequence in two rows. Top row: AWS needs the capacity back for On-Demand use, then a rebalance hint arrives early but is not promised, then the two minute notice appears in IMDS and EventBridge, highlighted yellow. Bottom row: the worker drains and writes a checkpoint to S3, highlighted yellow, then the instance is reclaimed by terminate or stop, then the Auto Scaling group replaces it from another pool, shown in black.](../images/aws-spot-instances/1796032742840-820583933.png)

*The two minute window is your chance to save work. Everything else is automatic.*

- **Rebalance recommendation:** a signal that the instance is at elevated risk. It often arrives earlier than the notice, but AWS does not promise it will arrive at all.
- **Interruption notice:** appears at `/latest/meta-data/spot/instance-action` in instance metadata and as an `EC2 Spot Instance Interruption Warning` event in EventBridge, two minutes before the action.
- **Interruption behaviour:** terminate is the default. Stop and hibernate are available for some request types, and they keep the EBS root volume so the instance can resume later.

> **Note**
> 
> Your application never gets more than two minutes. Anything that takes longer to save, such as a 40 GB model file or an hour of encoded video, must be saved continuously as the job runs, not at the last second.

---

## 3. Checking Prices and Capacity First

Before moving a workload, look at the numbers. Both of these are read only calls that cost nothing.

#### Current Spot price per Availability Zone

```bash
aws ec2 describe-spot-price-history \
  --region ap-south-1 \
  --instance-types c6i.2xlarge \
  --product-descriptions "Linux/UNIX" \
  --start-time "$(date -u +%Y-%m-%dT%H:%M:%S)" \
  --query 'SpotPriceHistory[].[AvailabilityZone,SpotPrice]' \
  --output text
```

*With a start time of now, the call returns the latest price for each zone.*

```plaintext
ap-south-1c	0.139700
ap-south-1b	0.128400
ap-south-1a	0.133100
```

This sample was shaped like a real Mumbai response; your prices will differ. The On-Demand price for the same type in Mumbai is around 0.34 USD an hour, so these rows are roughly 60 percent cheaper.

#### How likely is my request to succeed?

```bash
aws ec2 get-spot-placement-scores \
  --region ap-south-1 \
  --instance-types c6i.2xlarge c6a.2xlarge c7i.2xlarge c5.2xlarge \
  --target-capacity 30 \
  --region-names ap-south-1 \
  --single-availability-zone
```

*A Spot placement score from 1 to 10 estimates how likely a request of that size is to succeed.*

```plaintext
{
    "SpotPlacementScores": [
        {
            "Region": "ap-south-1",
            "AvailabilityZoneId": "aps1-az3",
            "Score": 9
        },
        {
            "Region": "ap-south-1",
            "AvailabilityZoneId": "aps1-az1",
            "Score": 8
        },
        {
            "Region": "ap-south-1",
            "AvailabilityZoneId": "aps1-az2",
            "Score": 6
        }
    ]
}
```

Aadhya ran the same call with only `c6i.2xlarge` and got a score of 3. Adding three more instance types pushed it to 9. That single comparison explained the 1:40 AM incident better than any article.

---

## 4. Launching Spot: Simple Way and Right Way

#### One instance from the CLI

```bash
aws ec2 run-instances \
  --launch-template LaunchTemplateName=transcode-worker \
  --instance-market-options 'MarketType=spot,SpotOptions={SpotInstanceType=one-time,InstanceInterruptionBehavior=terminate}' \
  --count 1
```

*Fine for a quick experiment. A one time request is not replaced when it is interrupted.*

This is what Aadhya ran at first, 30 times over. For real workloads, put Spot inside an **Auto Scaling group** with a **mixed instances policy**. The group replaces interrupted instances, spreads them over many pools and can keep a small On-Demand base.

#### An Auto Scaling group that mixes On-Demand and Spot

```json
{
  "AutoScalingGroupName": "transcode-workers",
  "MinSize": 0,
  "MaxSize": 40,
  "DesiredCapacity": 12,
  "VPCZoneIdentifier": "subnet-0a11c3e5,subnet-0b22d4f6,subnet-0c33e5a7",
  "CapacityRebalance": true,
  "MixedInstancesPolicy": {
    "LaunchTemplate": {
      "LaunchTemplateSpecification": {
        "LaunchTemplateName": "transcode-worker",
        "Version": "$Latest"
      },
      "Overrides": [
        { "InstanceType": "c6i.2xlarge" },
        { "InstanceType": "c6a.2xlarge" },
        { "InstanceType": "c7i.2xlarge" },
        { "InstanceType": "c5.2xlarge" },
        { "InstanceType": "c5a.2xlarge" },
        { "InstanceType": "m6i.2xlarge" }
      ]
    },
    "InstancesDistribution": {
      "OnDemandBaseCapacity": 2,
      "OnDemandPercentageAboveBaseCapacity": 0,
      "SpotAllocationStrategy": "price-capacity-optimized"
    }
  }
}
```

*Saved as asg.json and created with: aws autoscaling create-auto-scaling-group --cli-input-json file://asg.json*

- **Three subnets:** one per Availability Zone, so six types across three zones gives 18 capacity pools instead of one.
- **OnDemandBaseCapacity: 2:** the first two instances are always On-Demand, so some work progresses even in a bad Spot hour.
- **OnDemandPercentageAboveBaseCapacity: 0:** everything above the base is Spot.
- **CapacityRebalance: true:** when a rebalance recommendation arrives, the group launches a replacement first and then retires the at risk instance.
- **price-capacity-optimized:** picks pools with the most spare capacity and, among those, the lowest price. AWS recommends it for most Spot workloads.

| Allocation strategy | How it chooses pools | When to use it |
|---|---|---|
| price-capacity-optimized | Deep capacity first, then low price | Default choice for most workloads |
| capacity-optimized | Deepest capacity, ignores price | Jobs where any interruption is expensive |
| capacity-optimized-prioritized | Capacity, but respects your type order | You prefer certain types, for example newer ones |
| lowest-price | Cheapest pools only | Rarely; it tends to cause more interruptions |

![Architecture of the rebuilt pipeline from top to bottom. An SQS job queue holds one message per video. It feeds an Auto Scaling group using the price capacity optimized strategy, highlighted yellow. The group runs three things side by side: an On-Demand base of 2 instances always on, Spot pools of 6 types in 3 zones highlighted yellow, and Capacity Rebalancing that replaces at risk nodes. All of them write to S3 output and checkpoints, shown in black, so work survives any interruption.](../images/aws-spot-instances/1796032743802-406964393.png)

*The queue and S3 hold the state. The instances themselves are disposable.*

---

## 5. Handling the Two Minute Warning

A worker should notice the warning, stop taking new work and save its progress. The simplest way is a small loop that polls instance metadata using IMDSv2.

```bash
#!/usr/bin/env bash
set -euo pipefail

IMDS="http://169.254.169.254/latest"
BUCKET="s3://vidya-transcode-checkpoints"

while true; do
  TOKEN=$(curl -s -X PUT "$IMDS/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
  CODE=$(curl -s -o /dev/null -w '%{http_code}' -H "X-aws-ec2-metadata-token: $TOKEN" "$IMDS/meta-data/spot/instance-action")
  if [ "$CODE" = "200" ]; then
    logger "spot interruption notice received, draining worker"
    systemctl stop transcode-worker
    INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" "$IMDS/meta-data/instance-id")
    aws s3 cp /var/lib/transcode/checkpoint.json "$BUCKET/$INSTANCE_ID.json"
    break
  fi
  sleep 5
done
```

*spot-watch.sh runs as a systemd service. The path returns 404 until a notice exists, then 200.*

When a notice exists, reading the same path returns a tiny JSON document. On an Amazon Linux 2023 worker it looks like this; the time is when the action will happen.

```plaintext
{"action": "terminate", "time": "2026-11-30T20:12:47Z"}
```

For a central view, an EventBridge rule can send both signals to an SNS topic or a Lambda function that logs them or drains a load balancer target.

```json
{
  "source": ["aws.ec2"],
  "detail-type": [
    "EC2 Spot Instance Interruption Warning",
    "EC2 Instance Rebalance Recommendation"
  ]
}
```

*EventBridge event pattern. The event detail carries the instance ID and the action.*

On EKS you rarely write this yourself. Karpenter can watch interruption events through an SQS queue, and the AWS Node Termination Handler does the same for self managed node groups, cordoning and draining the node so pods move before the instance goes.

---

## 6. Which Workloads Fit Spot

| Workload | Fit for Spot | Why |
|---|---|---|
| Batch jobs, video transcoding, data processing | Excellent | Work is in small units that can be retried |
| CI/CD build runners | Excellent | A failed build is simply rerun |
| Stateless web tier behind a load balancer | Good, mixed with On-Demand | Other instances absorb traffic while one is replaced |
| Kubernetes worker nodes for stateless pods | Good | Pods reschedule; use PodDisruptionBudgets |
| ML training with regular checkpoints | Good | Resume from the last checkpoint in S3 |
| Primary database, single node services | Poor | An interruption becomes an outage |
| Long jobs that cannot save progress | Poor | Hours of work can vanish in two minutes |

The test is simple: if this machine vanished right now, would anything be lost that cannot be redone? If the answer is no, it belongs on Spot.

---

## 7. Aadhya's Pipeline, Rebuilt Properly

1. **Split the work:** each video became one SQS message, so a lost worker only loses one video in progress, not a whole batch.
2. **Save progress:** the encoder writes a checkpoint to S3 after every 5 minute segment of video.
3. **Diversify:** the Auto Scaling group above uses 6 instance types across 3 zones with `price-capacity-optimized`.
4. **Keep a floor:** 2 On-Demand instances guarantee progress even if Spot capacity dries up.
5. **React early:** Capacity Rebalancing plus `spot-watch.sh` drain workers before they disappear.
6. **Measure:** a CloudWatch alarm fires if the queue still has messages at 6 AM.

> 💡 **What changed**
> 
> Spot did not become more reliable. Aadhya's design stopped depending on any single machine. When AWS reclaimed four instances one night the next month, SQS made those four messages visible again, new instances picked them up from the last checkpoint, and the pipeline finished at 5:10 AM as usual.

The monthly bill for the pipeline dropped from about ₹2.1 lakh to about ₹78,000, and the morning lectures have been on time ever since.

---

## 8. Common Myths

**✅ Pros**

- Reality: with diversified pools, many teams see only a few interruptions a month.
- Reality: production web tiers and Kubernetes nodes run on Spot every day when designed for it.
- Reality: there is no bidding; you pay the current Spot price, capped at On-Demand by default.
- Reality: Spot works with ASG, EKS, ECS, EMR and AWS Batch without custom tooling.

**❌ Cons**

- Myth: Spot Instances get interrupted every few minutes.
- Myth: Spot is only for test environments.
- Myth: you must bid against other customers and watch prices all day.
- Myth: Spot needs a complicated custom scheduler.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One instance type in one zone | A single pool runs dry and everything goes together | Use 6 or more types across all zones |
| Choosing lowest-price | Cheapest pools are often the most contested | Use price-capacity-optimized |
| Saving state only on the warning | Two minutes is not enough for big files | Checkpoint continuously to S3 |
| Putting the database on Spot | An interruption becomes a full outage | Keep stateful core services On-Demand or reserved |
| No On-Demand base | Zero progress during a capacity crunch | Set OnDemandBaseCapacity for critical pipelines |
| Forgetting Spot quotas | Launches fail with a limit error | Check the Spot vCPU quota in Service Quotas |

---

## 10. Interview Questions on This Topic

Spot comes up in cost optimisation and architecture rounds, usually as a scenario.

| Question | What a strong answer includes |
|---|---|
| What is a Spot Instance? | Spare capacity, big discount, two minute interruption notice |
| How do you know an interruption is coming? | IMDS instance-action, EventBridge warning, rebalance recommendation |
| How do you reduce interruptions? | Many types and zones, price-capacity-optimized, Capacity Rebalancing |
| What should never run on Spot? | Stateful single node services and jobs that cannot checkpoint |
| How do you run Kubernetes on Spot? | Karpenter or Spot node groups, drain on notice, PodDisruptionBudgets |

#### A weak answer and a strong one

> Spot Instances are cheap instances, but they can be taken away, so we use them for testing.

> Spot is spare EC2 capacity at up to 90 percent off, reclaimable with a two minute notice through instance metadata and EventBridge. I treat instances as disposable: work goes through a queue, progress is checkpointed to S3, and an Auto Scaling group spreads Spot across six instance types and three zones with price-capacity-optimized and Capacity Rebalancing on, over a small On-Demand base. That cut our transcoding bill by about 60 percent without missing a morning deadline.

The strong answer names the signals, the design pattern and a measurable result. Interviewers almost always follow up with "what happens when an instance is reclaimed?", and this answer already covers it.

---

## 11. Try This Today

This takes about 20 minutes. The first three steps are read only and cost nothing.

- **Check prices:** run the `describe-spot-price-history` command from section 3 for `t3.micro` and `c6i.large` in your Region.
- **Check placement:** run `get-spot-placement-scores` with one instance type, then with four, and compare the scores.
- **Read the Advisor:** open the Spot Instance Advisor page and note the interruption band for three types you use.
- **Optional launch:** launch one `t3.micro` Spot Instance with the `run-instances` command, run `curl` against the `spot/instance-action` path to see the 404, then terminate it. Ten minutes costs well under a rupee, and free tier credits cover it.

---

## 12. Key Takeaways

- Spot Instances are normal EC2 instances on spare capacity, often 60 to 90 percent cheaper than On-Demand.
- AWS gives a two minute notice through instance metadata and EventBridge, sometimes preceded by a rebalance recommendation.
- Diversify across many instance types and zones, and use price-capacity-optimized.
- Keep state in queues and S3 so any instance can disappear without losing work.
- Use Spot for batch, CI, stateless tiers and checkpointed training, never for single node stateful services.
- Next up is **Reserved Instances**, which covers the opposite trade: committing to steady usage for one or three years in exchange for a lower, predictable price.
