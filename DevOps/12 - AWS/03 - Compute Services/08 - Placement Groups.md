# Placement Groups

*AWS › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-placement-groups

Saanvi was a DevOps engineer at an online stockbroking company in Mumbai. Customer holdings and order history lived in a nine node Cassandra cluster on EC2, with a replication factor of 3. To avoid cross zone data charges, all nine nodes ran in ap-south-1a. Cassandra believed every node sat in the same rack, because nobody had ever told it otherwise.

At 10:20 AM on a Tuesday, with the market open, three nodes went down together. The AWS Health Dashboard showed a hardware issue affecting all three at once; they had been running on the same underlying rack. For some token ranges, all three replicas lived on exactly those nodes. For 34 minutes, about 41,000 users opened the app and saw an error instead of their portfolio. In the same month, the nightly risk simulation, which ran across eight instances and talked constantly between them, had crept up to 2 hours 50 minutes, dangerously close to the pre market deadline. Saanvi found that one EC2 feature, used in two different ways, would fix both problems.

![Map of this topic. At the top is a black header node, Placement Groups, pointing to six parts. What they control, where instances land. Partition for Cassandra, racks that fail alone. Three strategies, cluster, partition and spread. Limits and errors, 7 per AZ and capacity. Hands on with the CLI, create, launch and move. And interview questions, what they really ask.](../images/aws-placement-groups/1796033464819-962408500.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Placement Group Actually Is

> 💡 **In one line**
> 
> A placement group is a free EC2 setting that tells AWS how to place a set of instances on its physical hardware: packed close together for low latency, split into partitions that do not share racks, or spread so every instance sits on its own rack.

Normally you pick a Region, an Availability Zone and an instance type, and AWS decides which physical host and rack your instance lands on. Most of the time that is perfect. AWS already tries to spread your instances to limit correlated failures, but it gives no promise about it.

A placement group turns that hidden decision into something you control. You create the group with a **strategy**, then launch instances into it. There is no extra charge for the group itself; you pay only for the instances, as usual.

---

## 2. The Three Strategies

![A black node, choose a strategy when you create the group, splits into three yellow strategies. Cluster, packed close in one AZ, used for low latency jobs such as HPC and risk simulations. Partition, groups of instances on separate racks, used for big replicated systems such as Cassandra, Kafka and HDFS. Spread, every instance on its own rack, used for a few critical nodes, at most 7 per AZ.](../images/aws-placement-groups/1796033466134-464265836.png)

*Cluster trades safety for speed. Partition and spread trade a little speed for safety.*

|  | Cluster | Partition | Spread |
|---|---|---|---|
| Placement | Close together inside one AZ | Logical partitions that do not share racks | Each instance on a distinct rack |
| Spans AZs? | No, one AZ only | Yes, within one Region | Yes, within one Region |
| Main limit | Capacity in that AZ | Up to 7 partitions per AZ | Up to 7 running instances per AZ per group |
| Best for | Tightly coupled HPC, low latency trading and simulation jobs | Cassandra, Kafka, HDFS, HBase | A handful of critical servers |
| Failure risk | Higher: one hardware problem can hit many instances | One rack failure hits only one partition | One rack failure hits only one instance |

Cluster groups give the lowest latency and highest throughput between instances, including higher bandwidth for a single network flow than you get outside the group. That only helps when the job really talks a lot over the network.

---

## 3. Creating the Groups With the CLI

Saanvi created one group of each kind. The command is the same; only the strategy changes.

```bash
aws ec2 create-placement-group --group-name risk-cpg --strategy cluster

aws ec2 create-placement-group --group-name cass-ppg --strategy partition \
  --partition-count 3

aws ec2 create-placement-group --group-name coord-spread --strategy spread

aws ec2 describe-placement-groups \
  --query 'PlacementGroups[].[GroupName,Strategy,PartitionCount,State]' \
  --output table
```

*Create a cluster, a partition and a spread group, then list them.*

In ap-south-1 the listing looks like this. Cluster and spread groups have no partition count, so the CLI prints None.

```plaintext
-------------------------------------------------------
|               DescribePlacementGroups               |
+----------------+-------------+--------+-------------+
|  risk-cpg      |  cluster    |  None  |  available  |
|  cass-ppg      |  partition  |  3     |  available  |
|  coord-spread  |  spread     |  None  |  available  |
+----------------+-------------+--------+-------------+
```

#### Launching into a group

```bash
aws ec2 run-instances --image-id ami-0f58b397bc5c1f2e8 \
  --instance-type c7i.8xlarge --count 8 \
  --subnet-id subnet-0a1b2c3d4e5f60718 \
  --placement GroupName=risk-cpg

aws ec2 run-instances --launch-template LaunchTemplateName=cassandra-node,Version=4 \
  --count 3 --subnet-id subnet-0a1b2c3d4e5f60718 \
  --placement GroupName=cass-ppg,PartitionNumber=1
```

*Eight identical instances in one request for the cluster group, then three Cassandra nodes pinned to partition 1.*

- **One request, one type:** for a cluster group, launch all instances in a single request with the same instance type. Adding more later can fail with `InsufficientInstanceCapacity` because there may be no room left close to the others.
- **Partition number:** optional. Leave it out and AWS spreads instances across partitions for you. Set it when your software needs to know exactly where each node lives.
- **Instance types:** cluster groups need instances with enhanced networking; burstable T instances are not supported there.

---

## 4. Partition Groups and Cassandra Racks

A partition group only protects you if the database knows about it. Cassandra places replicas in different *racks*, so Saanvi made each partition a Cassandra rack. Every instance can read its partition number from the instance metadata service.

```bash
#!/usr/bin/env bash
set -euo pipefail

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300")

md() {
  curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
    "http://169.254.169.254/latest/meta-data/$1"
}

PARTITION=$(md placement/partition-number)
REGION=$(md placement/region)

printf 'dc=%s\nrack=partition-%s\n' "$REGION" "$PARTITION" |
  sudo tee /etc/cassandra/cassandra-rackdc.properties
```

*Runs at boot before Cassandra starts. It uses IMDSv2 to read the partition and writes the rack file.*

On node cass-5 the script prints this:

```plaintext
dc=ap-south-1
rack=partition-2
```

With `endpoint_snitch: GossipingPropertyFileSnitch` in `cassandra.yaml`, Cassandra now reads that rack and keeps the three replicas of every row in three different partitions.

![Three rows. Row one shows three white boxes: partition 1 with cass-1 to cass-3, partition 2 with cass-4 to cass-6, and partition 3 with cass-7 to cass-9. They feed row two, where the snitch reads the rack, shown in yellow, because rack equals partition, so each row of data gets three replicas, one in each partition. Row three: one rack fails, shown in grey, so one partition goes down, and QUORUM still works, shown in black, because two replicas are left.](../images/aws-placement-groups/1796033467146-222427573.png)

*Partitions only help when the database maps them to racks.*

#### Checking where everything landed

```bash
aws ec2 describe-instances \
  --filters Name=placement-group-name,Values=cass-ppg \
  --query "Reservations[].Instances[].[Tags[?Key=='Name']|[0].Value,Placement.AvailabilityZone,Placement.PartitionNumber]" \
  --output text | sort
```

*List each Cassandra node with its zone and partition.*

```plaintext
cass-1	ap-south-1a	1
cass-2	ap-south-1a	1
cass-3	ap-south-1a	1
cass-4	ap-south-1a	2
cass-5	ap-south-1a	2
cass-6	ap-south-1a	2
cass-7	ap-south-1a	3
cass-8	ap-south-1a	3
cass-9	ap-south-1a	3
```

---

## 5. Moving an Existing Instance Into a Group

Saanvi's nine nodes already existed, so the team moved them one at a time during a quiet window. An instance must be stopped before its placement can change.

```bash
aws ec2 stop-instances --instance-ids i-0c4d5e6f708192a3b
aws ec2 wait instance-stopped --instance-ids i-0c4d5e6f708192a3b

aws ec2 modify-instance-placement --instance-id i-0c4d5e6f708192a3b \
  --group-name cass-ppg --partition-number 2

aws ec2 start-instances --instance-ids i-0c4d5e6f708192a3b
```

*Stop, move to partition 2, start. Repeat node by node and let Cassandra settle in between.*

```plaintext
{
    "Return": true
}
```

> **Note**
> 
> The modify call only succeeds while the instance is stopped. An instance belongs to at most one placement group, and you cannot merge two groups into one.

---

## 6. The Same Setup in Terraform

```hcl
resource "aws_placement_group" "cass" {
  name            = "cass-ppg"
  strategy        = "partition"
  partition_count = 3
}

resource "aws_instance" "cass" {
  count                      = 9
  ami                        = var.ami_id
  instance_type              = "r7i.2xlarge"
  subnet_id                  = var.subnet_id
  placement_group            = aws_placement_group.cass.name
  placement_partition_number = (count.index % 3) + 1

  tags = {
    Name = "cass-${count.index + 1}"
  }
}
```

*Nine nodes, three per partition. The modulo spreads them 1, 2, 3, 1, 2, 3 and so on.*

With this formula cass-1 lands in partition 1 and cass-2 in partition 2. The naming differs from the CLI example, but what matters is that each partition gets three nodes and Cassandra knows which is which.

---

## 7. Saanvi's Fix, Done Properly

1. **Partition group for Cassandra:** created `cass-ppg` with three partitions and moved three nodes into each, one node at a time.
2. **Racks that mean something:** the boot script wrote `rack=partition-N` and the snitch was switched to GossipingPropertyFileSnitch.
3. **Rebalance:** ran repairs so every row had one replica per partition.
4. **Cluster group for the risk job:** the eight simulation instances now launch together each night into `risk-cpg` with one request and one instance type.
5. **Spread group for coordinators:** the three small coordinator nodes moved into `coord-spread`, so no two share a rack.
6. **Prove it:** stopped all three nodes of partition 2 in staging; QUORUM reads and writes kept working.

> 💡 **What changed**
> 
> The hardware did not get more reliable. What changed is that a single rack failure can now take out only one copy of the data, and the database knows it. Meanwhile the risk run, with its nodes packed close together, dropped from 2 hours 50 minutes to about 1 hour 55 minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: placement groups are free; you pay only for the instances.
- Reality: a cluster group helps only jobs that send a lot of traffic between instances.
- Reality: a cluster group raises the risk of correlated failure, so it is a speed choice, not a safety choice.
- Reality: partition groups can hold many instances; the 7 per AZ cap applies to spread groups.

**❌ Cons**

- Myth: placement groups are a premium feature with an hourly charge.
- Myth: putting any app in a cluster group makes it faster.
- Myth: cluster groups improve availability because instances are close.
- Myth: every placement group is limited to 7 instances.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Growing a cluster group a few instances at a time | Later launches fail with InsufficientInstanceCapacity | Launch all instances in one request, or use a Capacity Reservation |
| Mixing instance types in a cluster group | Higher chance of capacity errors | Use one instance type per cluster group |
| Using a partition group but no rack config | The database still puts replicas in one partition | Map partition numbers to database racks |
| Launching an 8th instance into a spread group in one AZ | The launch fails at the limit of 7 | Spread across more AZs or use a partition group |
| Trying to move a running instance | modify-instance-placement is rejected | Stop the instance first, then move it |
| Using a cluster group for high availability | One hardware fault can hit the whole group | Use spread or partition for safety |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the three placement strategies? | Cluster, partition, spread, and the trade off between latency and failure isolation |
| How would you run Cassandra or Kafka on EC2 safely? | Partition group, partitions mapped to racks, replicas across partitions or AZs |
| What is the limit on a spread group? | 7 running instances per AZ per group, can span AZs |
| Why do cluster group launches fail and how do you avoid it? | Capacity in one AZ, single request, same type, Capacity Reservations |
| Can you move an existing instance into a group? | Yes, stop it, then modify-instance-placement |

#### A weak answer and a strong one

> Placement groups are used to put instances close together for better performance.

> There are three strategies. Cluster packs instances close in one AZ for low latency, which suits HPC but increases correlated failure risk. Partition splits instances into up to 7 partitions per AZ that never share racks, which is what I use for Cassandra, mapping each partition to a Cassandra rack through instance metadata. Spread puts every instance on its own rack, with a limit of 7 running instances per AZ, for a few critical nodes. All of them are free.

The weak answer describes only one of the three. The strong answer names the trade off, the limits and a real use, which is exactly what follow up questions test.

---

## 11. Try This Today

This takes about 20 minutes, and placement groups themselves cost nothing.

- **Create:** one group of each strategy with `aws ec2 create-placement-group` in your free tier account, then list them with `describe-placement-groups`.
- **Launch:** one free tier eligible instance into the partition group with `--placement GroupName=...,PartitionNumber=2`.
- **Read metadata:** SSH in and fetch `placement/partition-number` and `placement/group-name` using the IMDSv2 token method shown above.
- **Move it:** stop the instance and use `modify-instance-placement` to put it in partition 1, then start it and check again.
- **Clean up:** terminate the instance, then delete the groups with `aws ec2 delete-placement-group --group-name ...`.

---

## 12. Key Takeaways

- A placement group controls how EC2 instances are placed on AWS hardware, and it is free.
- Cluster means low latency in one AZ, at the cost of shared failure risk.
- Partition means up to 7 partitions per AZ that never share racks; map them to racks in Cassandra, Kafka or HDFS.
- Spread means each instance on its own rack, at most 7 running instances per AZ per group.
- Launch cluster groups in one request with one instance type, and stop an instance before moving it.
- Next up is **Elastic IP**, which shows how to give an instance a public IPv4 address that stays the same across stops, starts and replacements.
