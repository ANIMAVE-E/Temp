# Vertical Scaling

*AWS › Scalability & Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vertical-scaling

Aditya ran the platform team at an edtech company in Hyderabad that hosted online mock tests for engineering entrance exams. The whole thing ran on one MySQL database on Amazon RDS, a `db.r6g.large` with 2 vCPUs and 16 GiB of memory. On normal days it was fine. Then came the Sunday of the big national mock test, with 1.2 lakh students logging in between 9:55 and 10:05 AM.

At 10:02 the database CPU hit 98% and stayed there. Answer submissions that normally took 80 milliseconds took 9 seconds, and about 14,000 students saw a spinning wheel on the first question. The support inbox filled with angry parents. Someone in the war room said "just make the database bigger", and Aditya realised nobody on the team knew how long that would take, whether it needed downtime, or what it would cost. This lesson answers those three questions.

![Map of this topic. At the top is a black header node, Vertical Scaling, pointing to six parts. What it means, one bigger machine. RDS and EBS, changing the database class and growing volumes. Reading the signals, CPU, memory and CPU credits. Limits and costs, the size ceiling and downtime. Resizing EC2, stop, modify and start. And interview questions, what they really ask.](../images/aws-vertical-scaling/1796023576228-605199127.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Vertical Scaling Actually Is

> 💡 **In one line**
> 
> Vertical scaling, or scaling up, means giving one server more power by moving it to a bigger instance type with more vCPUs, memory, network or disk throughput, instead of adding more servers next to it.

The previous topic covered **horizontal scaling**, where you add more machines and spread the load. Vertical scaling is the other direction. The application, its config and its data stay exactly where they are. Only the size of the box changes.

On AWS this usually means one of three things:

- **EC2:** changing the instance type, for example `m7i.xlarge` to `m7i.2xlarge`.
- **RDS and Aurora:** changing the DB instance class, for example `db.r6g.large` to `db.r6g.2xlarge`.
- **EBS volumes:** growing the size, IOPS or throughput of a disk, which AWS calls Elastic Volumes.

It is often the first lever a team pulls because it needs no code change. A single database, a legacy monolith that keeps sessions in memory, or a build server that needs more RAM all fit this pattern well.

---

## 2. How Instance Sizes Grow

EC2 instance type names follow a pattern: family, generation, optional attributes, then size. In `m7g.2xlarge`, `m` is general purpose, `7` is the generation, `g` means AWS Graviton (ARM), and `2xlarge` is the size. Inside one family, each size step roughly doubles the vCPUs, memory and the On Demand price.

| Instance type | vCPUs | Memory | Good for |
|---|---|---|---|
| m7i.large | 2 | 8 GiB | Small app servers |
| m7i.xlarge | 4 | 16 GiB | Busy API servers |
| m7i.2xlarge | 8 | 32 GiB | Monoliths, CI runners |
| c7i.2xlarge | 8 | 16 GiB | CPU heavy work, less memory |
| r7i.2xlarge | 8 | 64 GiB | Databases and caches, more memory |
| m7i.48xlarge | 192 | 768 GiB | The top of the m7i family |

So vertical scaling is not only "bigger". You can also move sideways to a family that matches the bottleneck. A Java service that is short on memory but idle on CPU may run better on an `r` type of the same vCPU count than on a larger `m` type.

> **Note**
> 
> Moving between x86 types such as m7i and Graviton types such as m7g changes the CPU architecture. The AMI must match, so you cannot simply change the type of an existing x86 instance to Graviton. You launch a new instance from an ARM AMI instead.

---

## 3. Reading the Signals Before You Resize

Resizing blindly wastes money. First confirm what is actually short. The quickest checks on the server itself:

```bash
nproc
free -h
vmstat 5 3
```

*`nproc` counts vCPUs, `free -h` shows memory, `vmstat 5 3` samples CPU, memory and run queue three times, 5 seconds apart.*

On an Ubuntu 24.04 m7i.xlarge under heavy load the output looks like this; your numbers will differ.

```plaintext
4
               total        used        free      shared  buff/cache   available
Mem:            15Gi        13Gi       410Mi       1.1Mi       1.9Gi       1.8Gi
Swap:             0B          0B          0B
procs -----------memory---------- ---swap-- -----io---- -system-- -------cpu-------
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st
 9  0      0 419840  61212 1934208    0    0    12   340 4120 9875 91  6  3  0  0
11  0      0 412004  61220 1934516    0    0     0   402 4388 10211 93  5  2  0  0
10  0      0 409876  61228 1934890    0    0     0   376 4290 10044 92  6  2  0  0
```

The `r` column shows 9 to 11 processes waiting for CPU on a 4 vCPU machine, and `id` (idle) is 2 to 3%. That box is CPU bound. If instead `wa` (waiting for disk) were high, a bigger disk tier would help more than more vCPUs.

From your laptop, CloudWatch gives the same story over days. CPU comes built in. Memory is not a default EC2 metric; you need the CloudWatch agent, which publishes `mem_used_percent`.

```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=i-0a12b34c56d78e901 \
  --start-time 2026-11-23T00:00:00Z --end-time 2026-11-30T00:00:00Z \
  --period 86400 --statistics Average Maximum \
  --query 'sort_by(Datapoints,&Timestamp)[].[Timestamp,Average,Maximum]' --output text
```

*Daily average and peak CPU for one instance over a week.*

```plaintext
2026-11-23T00:00:00+00:00	41.2	72.5
2026-11-24T00:00:00+00:00	44.8	79.1
2026-11-25T00:00:00+00:00	43.9	81.4
2026-11-26T00:00:00+00:00	47.3	88.0
2026-11-27T00:00:00+00:00	52.6	96.7
2026-11-28T00:00:00+00:00	55.1	99.2
2026-11-29T00:00:00+00:00	58.4	99.8
```

Peaks at 99% with the average climbing every day is a clear case for more CPU. For burstable `t3` and `t4g` instances, also check `CPUCreditBalance`. A balance near zero means the instance is being held to its baseline, and moving to a fixed performance type such as `m7i` may be the real fix. **AWS Compute Optimizer** can read these metrics for you and suggest a right sized type once it has enough history.

---

## 4. Resizing an EC2 Instance Step by Step

An EC2 instance runs on a physical host sized for its type, so the type cannot change while it is running. The instance must be EBS backed, and it has to be stopped first.

![Steps to resize an EC2 instance. Top row: stop the instance, the EBS root volume stays. Wait until it is stopped using aws ec2 wait. Modify the instance type, for example m7i.xlarge to m7i.2xlarge, highlighted in yellow. Second row: start the instance, which lands on a new host with the same disk. Finally verify the type, health checks and CPU, shown as the black final node.](../images/aws-vertical-scaling/1796023577342-33519218.png)

*A resize is a stop, a one line change and a start. The disk and the instance ID stay the same.*

```bash
ID=i-0a12b34c56d78e901
aws ec2 stop-instances --instance-ids "$ID"
aws ec2 wait instance-stopped --instance-ids "$ID"
aws ec2 modify-instance-attribute --instance-id "$ID" --instance-type Value=m7i.2xlarge
aws ec2 start-instances --instance-ids "$ID"
aws ec2 wait instance-status-ok --instance-ids "$ID"
aws ec2 describe-instances --instance-ids "$ID" \
  --query 'Reservations[0].Instances[0].[InstanceType,State.Name,PublicIpAddress]' --output text
```

*Stop, wait, change the type, start, wait for both status checks, then confirm.*

```plaintext
m7i.2xlarge	running	13.233.87.41
```

Things that change or can bite you during this stop and start:

- **Public IPv4 address:** an auto assigned public IP is released on stop and a new one comes back on start. Attach an Elastic IP or put the instance behind a load balancer if anything depends on the address.
- **Instance store data:** anything on local NVMe instance store disks is lost on stop. EBS volumes and the private IP stay.
- **Downtime:** usually a few minutes in total. Plan it in a maintenance window or take the server out of the load balancer first.
- **Capacity:** a large type can occasionally be short in one Availability Zone. If start fails with `InsufficientInstanceCapacity`, try again later or pick a sibling type.

In Terraform, the change is one line. The AWS provider stops and starts the instance for you during `apply`.

```hcl
resource "aws_instance" "api" {
  ami           = var.ami_id
  instance_type = "m7i.2xlarge"
  subnet_id     = var.subnet_id

  tags = {
    Name = "exam-api-1"
  }
}
```

*Changing instance_type from m7i.xlarge to m7i.2xlarge is an in place update.*

```plaintext
  # aws_instance.api will be updated in-place
  ~ resource "aws_instance" "api" {
        id            = "i-0a12b34c56d78e901"
      ~ instance_type = "m7i.xlarge" -> "m7i.2xlarge"
        tags          = {
            "Name" = "exam-api-1"
        }
    }

Plan: 0 to add, 1 to change, 0 to destroy.
```

---

## 5. Scaling Up RDS and EBS

#### RDS: change the DB instance class

This was Aditya's real problem. RDS changes the class for you, and with **Multi AZ** it does it in a way that keeps the outage short.

```bash
aws rds modify-db-instance \
  --db-instance-identifier mocktest-db \
  --db-instance-class db.r6g.2xlarge \
  --apply-immediately
aws rds describe-db-instances --db-instance-identifier mocktest-db \
  --query 'DBInstances[0].[DBInstanceClass,DBInstanceStatus,MultiAZ]' --output text
```

*Without `--apply-immediately`, the change waits for the next maintenance window.*

```plaintext
db.r6g.large	modifying	True
```

While the status says `modifying`, the class still shows the old value. When it returns to `available`, it shows `db.r6g.2xlarge`.

![How RDS Multi AZ resizes a database, top to bottom. Modify the DB instance class with apply immediately on a Multi AZ instance, the black start node. The standby is resized first while the primary keeps serving. Then RDS fails over to the standby and the DNS endpoint moves over, highlighted in yellow. The old primary is resized and becomes the new standby. Finally the bigger class is running, with only a short pause during the failover.](../images/aws-vertical-scaling/1796023578514-652676964.png)

*With Multi AZ, users only feel the failover, not the whole resize.*

A Single AZ database is offline for the whole resize, often several minutes or more. With Multi AZ, apps usually see the failover, typically a minute or two, and must reconnect. Make sure your connection pool retries and that your app uses the RDS endpoint name, never a raw IP.

#### EBS: grow a volume without stopping anything

Elastic Volumes let you grow size, IOPS and throughput on a live volume. You can modify a given volume once, then you must wait at least 6 hours before the next change.

```bash
aws ec2 modify-volume --volume-id vol-0f1e2d3c4b5a69788 \
  --size 200 --volume-type gp3 --iops 6000 --throughput 250
lsblk /dev/nvme0n1
sudo growpart /dev/nvme0n1 1
sudo resize2fs /dev/nvme0n1p1
df -h /
```

*Grow the volume, then grow the partition and the ext4 file system inside the OS. On XFS, such as Amazon Linux, use `sudo xfs_growfs -d /` instead of resize2fs.*

```plaintext
NAME         MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
nvme0n1      259:0    0  200G  0 disk
└─nvme0n1p1  259:1    0  100G  0 part /
CHANGED: partition=1 start=2048 old: size=209713119 end=209715167 new: size=419428319 end=419430367
Filesystem      Size  Used Avail Use% Mounted on
/dev/root       194G   88G  107G  46% /
```

Notice the order in the output: the disk already shows 200G while the partition is still 100G. AWS grows the block device, but the OS only uses the new space after `growpart` and the file system resize.

---

## 6. The Limits of Scaling Up

Vertical scaling is simple, but it has a ceiling and a few costs that grow with it.

|  | Vertical scaling | Horizontal scaling |
|---|---|---|
| How | Bigger instance type or DB class | More instances behind a load balancer |
| Code changes | None | App must be stateless or share state |
| Downtime to change | Stop and start, or a failover | None, new instances join the pool |
| Upper limit | Largest type in the family | Practically very high |
| Failure impact | One big box is one big failure | Losing one instance loses a slice |
| Best fit | Databases, legacy monoliths, quick fixes | Web and API tiers, workers |

Most real systems use both. The web tier scales out across many medium instances, and the database scales up until read replicas, caching or sharding become necessary.

---

## 7. Common Myths

**✅ Pros**

- Reality: a resize needs a stop and start on EC2, or a failover on Multi AZ RDS.
- Reality: a bigger box only helps if the bottleneck is CPU, memory or disk on that box.
- Reality: within a family, double the size usually means double the price, every hour.
- Reality: scaling up and scaling out work together in most production systems.

**❌ Cons**

- Myth: you can resize a running EC2 instance with zero downtime.
- Myth: a bigger instance fixes any slow application.
- Myth: going up one size is a small cost change.
- Myth: vertical scaling is outdated and only horizontal scaling counts.

The second myth matters most. If queries are slow because of a missing index, an `r6g.4xlarge` just runs the same full table scan faster for a while. Check the slow query log before you pay for more cores.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Resizing without checking metrics | You pay for CPU when memory was short | Check vmstat, free and CloudWatch first |
| Relying on the auto assigned public IP | Clients break when the IP changes after start | Use an Elastic IP or a load balancer |
| Single AZ database for production | The whole resize is an outage | Enable Multi AZ before you need to resize |
| Forgetting growpart after modify-volume | The disk grows but df shows no new space | Grow the partition, then the file system |
| Never scaling back down | The festival sized bill keeps coming | Right size after the peak with Compute Optimizer data |

---

## 9. Aditya's Fix, Done Properly

After that Sunday, Aditya wrote a runbook and used it before the next national mock test, three weeks later.

1. **Measure:** Performance Insights showed CPU at 98% and the top wait as CPU, with no single slow query dominating.
2. **Make it safe:** Multi AZ was enabled on the RDS instance a week early, in a quiet Tuesday night window.
3. **Scale up ahead of time:** on Saturday night, `modify-db-instance` moved it to `db.r6g.2xlarge` with 8 vCPUs and 64 GiB. The app saw one failover of about 70 seconds.
4. **Watch the test:** peak CPU was 46% and submissions stayed under 120 milliseconds for all 1.2 lakh students.
5. **Scale back down:** on Monday night the class went back to `db.r6g.large`, so the larger class only cost about two days of extra charges.

> 💡 **What changed**
> 
> The database and the code were the same. What changed was doing the resize before the peak, on a Multi AZ instance, with metrics that proved CPU was the real bottleneck.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Vertical vs horizontal scaling? | Bigger box vs more boxes, code changes, downtime, ceiling, failure impact |
| How do you resize an EC2 instance? | EBS backed, stop, modify instance type, start, IP and instance store caveats |
| How does an RDS class change affect users? | Single AZ outage vs Multi AZ standby first then failover |
| Can you grow a disk without downtime? | Elastic Volumes, then growpart and resize2fs or xfs_growfs, 6 hour wait |
| When would you not scale up? | Bottleneck is code or queries, at the size ceiling, or need high availability |

#### A weak answer and a strong one

> Vertical scaling means increasing the instance size. You just change the type in the console.

> Vertical scaling gives one server more CPU or memory by changing the instance type or DB class. On EC2 that means stopping an EBS backed instance, changing the type and starting it, so I plan for a few minutes of downtime and an Elastic IP. On RDS I use Multi AZ so users only see a short failover. I confirm the bottleneck with CloudWatch first, and when we hit the largest size or need resilience, I move to horizontal scaling.

The strong answer covers the mechanism, the downtime, how to reduce it and when to stop scaling up. That shows real experience, not just a definition.

---

## 11. Try This Today

This takes about 30 minutes and stays within the free tier on most accounts. Check which instance types are free tier eligible for your account in the EC2 console first.

- **Launch:** a free tier eligible Ubuntu instance such as `t3.micro` with an 8 GiB gp3 root volume.
- **Resize the instance:** stop it, change the type to another free tier eligible type such as `t3.small` if your account lists it, start it and confirm with `nproc` and `free -h`. Note how the public IP changed.
- **Grow the disk:** run `modify-volume` to 12 GiB, then `growpart` and `resize2fs`, and check `df -h /`.
- **Clean up:** terminate the instance and check that its volume is deleted.

---

## 12. Key Takeaways

- Vertical scaling means a bigger instance type, DB class or volume, with no code changes.
- EC2 resizes need a stop and start; plan for a new public IP and lost instance store data.
- Multi AZ RDS resizes the standby first, so users only feel a short failover.
- EBS volumes grow live, but the OS needs growpart and a file system resize.
- Confirm the bottleneck with metrics first, and scale back down after the peak.
- Next up is **Auto Scaling**, which adds and removes instances automatically so capacity follows real traffic.
