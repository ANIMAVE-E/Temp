# EC2 Instance Types

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ec2-instance-types

Harsh was the DevOps engineer at a payroll software company in Hyderabad with about 1,200 business customers. In March the finance head forwarded the AWS invoice with one line: "₹4.6 lakh for EC2 again. Can this go down?" On the same day the support team complained that payslips were late for the third month in a row.

Harsh spent an afternoon in CloudWatch. The Java API ran on eight `c5.2xlarge` instances, which are built for heavy CPU work, yet average CPU was 12% while memory sat at 88% and garbage collection pauses kept growing. The Redis cache ran on an instance with too little memory and was evicting keys all day. The month end payroll batch ran on a `t3.large` in standard credit mode. Other jobs had already drained its CPU credits, so after about 20 minutes it crawled at its 30% baseline, and a two hour job took about six hours. Every one of these servers was the wrong *type*, not the wrong *count*.

![Map of this topic. At the top is a black header node, EC2 Instance Types, pointing to six parts. Reading the name, m7g.2xlarge decoded. Burstable T types and CPU credits. The five families, from general purpose to storage optimized. Rightsizing, metrics first and then the change. Compare with the CLI using describe-instance-types. And interview questions, what they really ask.](../images/aws-ec2-instance-types/1796033220836-423308659.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Instance Type Is

> 💡 **In one line**
> 
> An EC2 instance type is a fixed hardware profile, a set amount of vCPUs, memory, network bandwidth and optional local disks or accelerators, that you choose at launch and can change later.

AWS offers hundreds of instance types, but they follow a clear pattern. Types are grouped into **families** by the balance of CPU to memory, and each family comes in **sizes** that roughly double each step: `large`, `xlarge`, `2xlarge`, `4xlarge` and so on. Within one family, doubling the size doubles the vCPUs, the memory and the hourly price.

A **vCPU** is one hardware thread. On most Intel and AMD types, two vCPUs share one physical core. On Graviton, the Arm processors designed by AWS, each vCPU is a full physical core.

> Picking an instance type is matching the shape of the server to the shape of the workload.

---

## 2. Reading an Instance Type Name

Every name follows the same format: family, generation, optional attributes, a dot, then the size.

![Anatomy of the name m7g.2xlarge, shown as a black header with four parts in two rows. m is the family, general purpose, highlighted in yellow. 7 is the generation, where higher is newer. g is the attribute, meaning a Graviton Arm CPU. 2xlarge is the size, 8 vCPU and 32 GiB of memory, highlighted in yellow.](../images/aws-ec2-instance-types/1796033222111-535797844.png)

*Once you can read the name, you can guess the hardware before opening any docs.*

| Attribute letter | Meaning | Example |
|---|---|---|
| i | Intel processor | m7i, c7i |
| a | AMD processor | m7a, c7a |
| g | AWS Graviton (Arm) processor | m7g, r8g |
| d | Local NVMe instance store disks | m6gd, c6id |
| n | Higher network bandwidth | c6in |
| e | Extra memory or storage | x2iedn, x2iezn |
| flex | Lower price, CPU can run below full speed at times | m7i-flex, c7i-flex |

Sizes also include `nano`, `micro`, `small` and `medium` for small types, and `metal` for bare metal access to the whole physical server.

---

## 3. The Five Families

| Family group | Common prefixes | Memory per vCPU | Typical workloads |
|---|---|---|---|
| General purpose | m, t, mac | About 4 GiB (m) | Web and API servers, small databases, most apps |
| Compute optimized | c | About 2 GiB | Batch processing, video encoding, game servers, CPU heavy APIs |
| Memory optimized | r, x, u, z | About 8 GiB (r) and much more on x and u | Caches like Redis, in memory analytics, large JVM heaps |
| Accelerated computing | p, g, inf, trn | Varies | GPU training, inference, graphics rendering |
| Storage optimized | i, d, im, is | Varies | High IOPS databases, search clusters, data warehouses on local NVMe |

- **m, c and r at the same size:** an `m7g.large`, `c7g.large` and `r7g.large` all have 2 vCPUs but 8, 4 and 16 GiB of memory. The price follows the memory.
- **Newer generations:** usually give better performance per rupee than older ones. Moving from `m5` to `m7i` is often a quick win.
- **Graviton:** types usually cost less per hour than comparable x86 types, but your software must have an Arm (arm64) build.

---

## 4. Comparing Types with the AWS CLI

You do not need to memorise specs. Ask EC2 directly. The output below is from `ap-south-1`; values come from AWS and stay the same across Regions where the type exists.

```bash
aws ec2 describe-instance-types \
  --instance-types t3.medium m7g.large c7i.large r7g.large \
  --query 'InstanceTypes[].[InstanceType,VCpuInfo.DefaultVCpus,MemoryInfo.SizeInMiB,ProcessorInfo.SupportedArchitectures[0],NetworkInfo.NetworkPerformance]' \
  --output text | sort
```

*The --query picks only the columns you care about.*

```plaintext
c7i.large	2	4096	x86_64	Up to 12.5 Gigabit
m7g.large	2	8192	arm64	Up to 12.5 Gigabit
r7g.large	2	16384	arm64	Up to 12.5 Gigabit
t3.medium	2	4096	x86_64	Up to 5 Gigabit
```

Not every type exists in every Availability Zone. Check before you build a launch template around one.

```bash
aws ec2 describe-instance-type-offerings \
  --location-type availability-zone \
  --filters Name=instance-type,Values=r7g.xlarge \
  --query 'InstanceTypeOfferings[].Location' --output text
```

```plaintext
ap-south-1a	ap-south-1b	ap-south-1c
```

---

## 5. Burstable T Types and CPU Credits

The `t` family (`t3`, `t3a`, `t4g`) is cheap because it assumes your CPU is mostly idle. Each size has a **baseline**: a `t3.medium` can use 20% of each vCPU all the time. Below the baseline it earns **CPU credits**; above it, it spends them. One credit equals one vCPU at 100% for one minute.

| Type | vCPU | Memory | Baseline per vCPU | Credits earned per hour |
|---|---|---|---|---|
| t3.micro | 2 | 1 GiB | 10% | 12 |
| t3.small | 2 | 2 GiB | 20% | 24 |
| t3.medium | 2 | 4 GiB | 20% | 24 |
| t3.large | 2 | 8 GiB | 30% | 36 |

- **Standard mode:** when credits run out, the CPU is held at the baseline. This is what turned Harsh's two hour batch into six hours.
- **Unlimited mode:** the default for T3 and T4g. The instance can keep bursting, and you pay a small extra charge for surplus credits if the average stays above baseline.

```bash
aws cloudwatch get-metric-statistics --namespace AWS/EC2 \
  --metric-name CPUCreditBalance \
  --dimensions Name=InstanceId,Value=i-0b7c1d2e3f4a5b6c7 \
  --start-time 2026-03-31T18:00:00Z --end-time 2026-03-31T22:00:00Z \
  --period 3600 --statistics Average \
  --query 'sort_by(Datapoints,&Timestamp)[].[Timestamp,Average]' --output text
```

*Hourly credit balance during the month end batch.*

```plaintext
2026-03-31T18:00:00+00:00	4.7
2026-03-31T19:00:00+00:00	0.0
2026-03-31T20:00:00+00:00	0.0
2026-03-31T21:00:00+00:00	0.0
```

> **Note**
> 
> A credit balance that keeps hitting zero is a clear signal. Either switch to unlimited mode for short bursts, or move the job to a fixed performance type like c7i or m7i if it runs hot for hours.

---

## 6. Rightsizing: Measure First, Then Change

Rightsizing means picking the smallest type that still meets your performance needs. It is a loop, not a one time guess.

![Rightsizing loop in two rows. Top row from left to right: the CloudWatch agent adds memory metrics. Watch 14 days of CPU, memory and network. AWS Compute Optimizer reports whether each instance is over or under sized, highlighted in yellow. Bottom row from left to right: pick a new type and test it on one instance first, highlighted in yellow. Stop, change the type and start, or roll out a new launch template version. The result, shown in black, is the right size: a lower bill with the same latency.](../images/aws-ec2-instance-types/1796033240079-3869998.png)

*Change one thing at a time and compare before and after.*

EC2 does not report memory usage by itself, because it cannot see inside your operating system. Install the CloudWatch agent to publish `mem_used_percent`. Without it, you will only ever see CPU and will keep missing memory bound workloads like Harsh's API.

AWS Compute Optimizer, once you opt in, analyses the last 14 days of metrics and suggests types.

```bash
aws compute-optimizer get-ec2-instance-recommendations \
  --query 'instanceRecommendations[].[currentInstanceType,finding,recommendationOptions[0].instanceType]' \
  --output text
```

```plaintext
c5.2xlarge	Overprovisioned	r7g.xlarge
m5.xlarge	Underprovisioned	r7g.xlarge
t3.large	Underprovisioned	c7i.xlarge
```

Changing the type of an EBS backed instance needs a stop, so do it in a maintenance window or roll it through an Auto Scaling group.

```bash
aws ec2 stop-instances --instance-ids i-0b7c1d2e3f4a5b6c7
aws ec2 wait instance-stopped --instance-ids i-0b7c1d2e3f4a5b6c7
aws ec2 modify-instance-attribute --instance-id i-0b7c1d2e3f4a5b6c7 \
  --instance-type Value=c7i.xlarge
aws ec2 start-instances --instance-ids i-0b7c1d2e3f4a5b6c7
```

---

## 7. Harsh's Fleet, Fixed

Over three weeks Harsh made changes one workload at a time, each tested on a single instance first.

1. **Measure properly:** installed the CloudWatch agent on every server and waited two weeks for memory data.
2. **API servers:** moved from eight `c5.2xlarge` (8 vCPU, 16 GiB) to eight `r7g.xlarge` (4 vCPU, 32 GiB) after building an arm64 image and running the load tests. Memory dropped to about 45% and GC pauses vanished.
3. **Redis cache:** moved to an `r7g.xlarge` with twice the memory. Evictions stopped.
4. **Payroll batch:** moved from `t3.large` to `c7i.xlarge`, started by a schedule only for the batch window. The job finished in under two hours.
5. **Lock it in:** updated the launch templates so new instances use the new types.

The April invoice for EC2 came to about ₹3.1 lakh, and payslips went out on time.

> 💡 **The real lesson**
> 
> Harsh did not buy fewer servers. The count stayed almost the same. Each workload simply got the shape it needed: more memory for the API and cache, steady CPU for the batch. Measuring memory was the step that made it possible.

---

## 8. Common Myths

**✅ Pros**

- Reality: a bigger size in the wrong family wastes money; match the CPU to memory ratio first.
- Reality: T types are great for low average load, but sustained CPU work belongs on fixed performance types.
- Reality: Graviton works for most Linux workloads, after you build and test arm64 images.
- Reality: memory metrics need the CloudWatch agent, because EC2 cannot see inside the OS.

**❌ Cons**

- Myth: when an app is slow, just go one size bigger.
- Myth: T instances are always the cheapest choice.
- Myth: switching to Graviton is a one click change with no testing.
- Myth: CloudWatch already shows how much memory my instance uses.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sizing only by CPU graphs | Memory bound apps stay slow on bigger CPUs | Install the CloudWatch agent and check memory |
| Running long batch jobs on T standard mode | Credits run out and the job crawls at baseline | Use unlimited mode or a c or m type |
| Changing x86 to Graviton in place | The instance will not boot an x86 AMI on Arm | Build an arm64 AMI and launch fresh instances |
| Staying on old generations | You pay more for less performance | Test the newest generation on every review |
| Assuming a type exists in every AZ | Launches fail in one zone | Check describe-instance-type-offerings first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you read m7g.2xlarge? | Family, generation, attribute, size, and what each part means |
| When would you choose c over r? | CPU to memory ratio, workload profile backed by metrics |
| How do T instances work? | Baseline, CPU credits, standard versus unlimited mode |
| How do you rightsize a fleet? | CloudWatch agent for memory, Compute Optimizer, test one, roll out |
| What are the risks of moving to Graviton? | arm64 builds, native libraries, AMI architecture, load testing |

#### A weak answer and a strong one

> I would pick a bigger instance if the application is slow, maybe something from the m family.

> I first look at two weeks of CPU and memory, with the CloudWatch agent for memory. If memory is the limit with low CPU, I move to the r family; if CPU is pegged with spare memory, to c. I try the newest generation and Graviton when we have arm64 builds, test on one instance, then update the launch template. On a payroll fleet this cut the EC2 bill by about a third without adding servers.

---

## 11. Try This Today

Everything here is free: describe calls and CloudWatch basic metrics cost nothing.

- **Compare:** run the describe-instance-types command from section 4 for `t3.micro m7i.large c7i.large r7i.large` and note the memory per vCPU.
- **Find offerings:** check which Availability Zones in ap-south-1 offer `c7g.large`.
- **Watch credits:** on a free tier eligible T instance, run `yes > /dev/null` for 10 minutes and watch CPUCreditBalance in CloudWatch, then stop the command with Ctrl+C.
- **Clean up:** terminate any instance you launched for the exercise.

---

## 12. Key Takeaways

- An instance type is a fixed profile of vCPUs, memory, network and optional disks or accelerators.
- Names read as family, generation, attributes and size, for example m7g.2xlarge.
- General purpose m, compute c and memory r differ mainly in memory per vCPU: about 4, 2 and 8 GiB.
- T types run on CPU credits; standard mode throttles to baseline when credits run out.
- Rightsize with real metrics, including memory from the CloudWatch agent, and test before rolling out.
- Next up is **AMI**, which explains the machine images instances boot from and how to build your own.
