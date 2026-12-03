# Disaster Recovery Planning

*AWS › Real-World Scenarios*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-disaster-recovery-planning

Vanya worked as a platform engineer at an online pharmacy startup in Pune that handled about 40,000 orders a day, all running in the AWS Mumbai region, ap-south-1. The company had a disaster recovery document on Confluence, written in 2023 by someone who had since left. It said, with confidence, that the team could recover in another region within two hours.

Then a large hospital chain wanted to sign a ₹2.4 crore yearly contract, and their audit team asked for proof. Vanya ran the first real DR test the company had ever done. It took 6 hours and 10 minutes. The latest database snapshot existed only in Mumbai. The app AMI had never been copied to Hyderabad, ap-south-2. The KMS key was not shared, so even the copied snapshot could not be restored. The runbook mentioned an IAM role that had been deleted a year earlier. Nobody had lied. The plan had simply never been run.

This lesson follows what Vanya did over the next three weeks: turning a hopeful document into a plan that is measured, scripted and tested.

![Map of this topic. At the top is a black header node, Disaster Recovery Planning, pointing to a dashed box with six parts. RPO and RTO, targets per system, in yellow. The runbook, scripted, owned and versioned, in yellow. Business impact, tiering every system. DR drills, Vanya's 38 minute test. Four strategies, from backup to active active. And interview questions, what they really ask, in grey.](../images/aws-disaster-recovery-planning/1796034009907-773720156.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Disaster Recovery Plan Really Is

> 💡 **In one line**
> 
> A disaster recovery plan is a tested, written agreement about how fast each system must come back (RTO), how much data it may lose (RPO), which AWS setup delivers that, and the exact steps a team runs when a whole Availability Zone, Region, account or dataset is lost.

High availability and disaster recovery are often mixed up. High availability keeps you running through small failures, like one instance or one Availability Zone going down, usually without anyone pressing a button. Disaster recovery is about the big events: a region wide problem, a ransomware attack, a bad migration that corrupts the database, or someone running `terraform destroy` in the wrong account.

Under the AWS shared responsibility model, AWS keeps the infrastructure resilient. Making your workload recoverable is your job. A plan has four parts: the targets, the architecture, the runbook and the proof that it works.

---

## 2. Start With Business Impact, Not Technology

Vanya's first mistake was wanting to make everything recover in 15 minutes. That would have cost more than the contract was worth. The right starting point is a **business impact analysis**: for each system, what does one hour of downtime cost, and what does losing one hour of data cost?

| Tier | Example system at the pharmacy | Cost of 1 hour down | RTO | RPO |
|---|---|---|---|---|
| Tier 0 | Orders API and payments | About ₹6 lakh plus hospital SLA penalties | 30 minutes | 1 minute |
| Tier 1 | Prescription upload and search | Customers wait, support calls spike | 2 hours | 15 minutes |
| Tier 2 | Internal admin and reports | Staff delay work | 8 hours | 4 hours |
| Tier 3 | Analytics warehouse | Dashboards a day late | 48 hours | 24 hours |

- **RTO, Recovery Time Objective:** the longest acceptable time from the disaster until the service works again.
- **RPO, Recovery Point Objective:** the longest acceptable window of lost data, measured back from the moment of the disaster.

Get these numbers signed off by the business owner, not chosen by engineers. They decide how much you spend.

---

## 3. The Four DR Strategies on AWS

AWS describes four standard strategies. Each step up the ladder lowers RTO and RPO and raises the monthly bill.

![A top to bottom ladder of four disaster recovery strategies. Backup and restore, RTO in hours and the lowest cost. Then pilot light, where data is live in the DR region but servers are off. Then warm standby, in yellow, where a small copy is always running. At the bottom, in black, multi site active active, with near zero RTO and the highest cost.](../images/aws-disaster-recovery-planning/1796034011471-194861299.png)

*Pick the lowest rung that still meets the tier's RTO and RPO.*

| Strategy | What runs in the DR region | Typical RTO | Typical RPO | Relative cost |
|---|---|---|---|---|
| Backup and restore | Only backups and AMIs | Hours | Hours, set by backup frequency | Lowest |
| Pilot light | Replicated data, app servers off or at zero | Tens of minutes | Seconds to minutes | Low |
| Warm standby | Full stack at small size, scaled up on failover | Minutes | Seconds | Medium |
| Multi site active active | Full stack serving live traffic | Near zero | Near zero | Highest |

The AWS building blocks are the same across strategies. **AWS Backup** copies snapshots across regions. **RDS cross region read replicas** and **Aurora Global Database** keep databases in sync. **S3 Cross Region Replication** copies objects, and Replication Time Control adds a 15 minute replication SLA. **AWS Elastic Disaster Recovery** continuously replicates servers at block level. **Route 53 failover routing** moves traffic.

---

## 4. Backups That Actually Leave the Region

Vanya's Tier 2 and Tier 3 systems only needed backup and restore, but done properly. Here is an AWS Backup plan that snapshots every four hours and copies each recovery point to a vault in Hyderabad.

```json
{
  "BackupPlanName": "tier1-orders",
  "Rules": [
    {
      "RuleName": "every-4-hours-with-dr-copy",
      "TargetBackupVaultName": "orders-vault",
      "ScheduleExpression": "cron(0 */4 * * ? *)",
      "StartWindowMinutes": 60,
      "CompletionWindowMinutes": 180,
      "Lifecycle": { "DeleteAfterDays": 35 },
      "CopyActions": [
        {
          "DestinationBackupVaultArn": "arn:aws:backup:ap-south-2:111122223333:backup-vault:orders-dr-vault",
          "Lifecycle": { "DeleteAfterDays": 35 }
        }
      ]
    }
  ]
}
```

*dr-plan.json: the CopyActions block is what makes this a DR backup and not just a local one.*

```bash
aws backup create-backup-plan --backup-plan file://dr-plan.json --region ap-south-1
```

*Creates the plan. You then attach resources with a backup selection, for example by tag `dr-tier=1`.*

```plaintext
{
    "BackupPlanId": "8f3c1a2b-4d5e-46f7-9a8b-0c1d2e3f4a5b",
    "BackupPlanArn": "arn:aws:backup:ap-south-1:111122223333:backup-plan:8f3c1a2b-4d5e-46f7-9a8b-0c1d2e3f4a5b",
    "CreationDate": "2026-11-18T10:42:17.512000+05:30",
    "VersionId": "NjQ0ZmE5ZDItMjk3Yi00YjFlLTk0YzctZGQ3ZWU1OGFiYzc0"
}
```

> **Note**
> 
> Encrypted snapshots need a KMS key the destination region can use. Multi region KMS keys, or a key created in the DR region and granted to AWS Backup, solve the exact problem that stopped Vanya's first test. For ransomware protection, add AWS Backup Vault Lock so nobody can delete recovery points early.

---

## 5. Warm Standby for the Tier 0 Orders API

For the orders API, Vanya chose warm standby. A PostgreSQL RDS read replica runs in Hyderabad, and a small Auto Scaling group with one instance sits behind its own Application Load Balancer.

```bash
aws rds create-db-instance-read-replica \
  --region ap-south-2 \
  --db-instance-identifier orders-dr \
  --source-db-instance-identifier arn:aws:rds:ap-south-1:111122223333:db:orders-prod \
  --db-instance-class db.r6g.large \
  --kms-key-id alias/orders-dr
```

*Run against the DR region. A cross region source must be given as an ARN, and an encrypted source needs a KMS key that lives in the DR region.*

Traffic switching uses Route 53 failover records. The primary record carries a health check on the Mumbai load balancer. If it fails, Route 53 answers with the Hyderabad record.

```json
{
  "Comment": "Failover pair for the orders API",
  "Changes": [
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "api.orders.example.com",
        "Type": "CNAME",
        "SetIdentifier": "mumbai-primary",
        "Failover": "PRIMARY",
        "TTL": 60,
        "HealthCheckId": "4b1c2d3e-1111-2222-3333-444455556666",
        "ResourceRecords": [{ "Value": "orders-alb-mum-1402375518.ap-south-1.elb.amazonaws.com" }]
      }
    },
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "api.orders.example.com",
        "Type": "CNAME",
        "SetIdentifier": "hyderabad-secondary",
        "Failover": "SECONDARY",
        "TTL": 60,
        "ResourceRecords": [{ "Value": "orders-alb-hyd-1876234401.ap-south-2.elb.amazonaws.com" }]
      }
    }
  ]
}
```

*failover.json, applied with aws route53 change-resource-record-sets --hosted-zone-id Z0123456789ABCDEFGHIJ --change-batch file://failover.json*

![Failover flow from top to bottom. First row, left to right: the health check fails because the Mumbai endpoint is down, then Route 53 failover answers with the secondary record, in yellow. Second row: the Hyderabad replica is promoted so the database becomes writable, in yellow, then the DR app tier scales from 1 to 4 instances. At the bottom, in black, orders are flowing from ap-south-2.](../images/aws-disaster-recovery-planning/1796034012519-330091433.png)

*DNS moves the users, but the database promotion and scaling are what let the DR side take the load.*

---

## 6. The Runbook as a Script

A runbook that lives only in a wiki drifts. Vanya rewrote the Tier 0 runbook as a script stored in Git, reviewed like any other code. It runs from AWS CloudShell or a Linux bastion, where GNU `date` is available.

```bash
#!/usr/bin/env bash
set -euo pipefail

DR_REGION="ap-south-2"
REPLICA_ID="orders-dr"
HEALTH_CHECK_ID="4b1c2d3e-1111-2222-3333-444455556666"
START=$(date +%s)

echo "Step 1: replica lag in seconds"
aws cloudwatch get-metric-statistics --region "$DR_REGION" \
  --namespace AWS/RDS --metric-name ReplicaLag \
  --dimensions Name=DBInstanceIdentifier,Value="$REPLICA_ID" \
  --start-time "$(date -u -d '-5 minutes' +%Y-%m-%dT%H:%M:%SZ)" \
  --end-time "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --period 60 --statistics Maximum \
  --query 'max(Datapoints[].Maximum)' --output text

echo "Step 2: forcing the Mumbai health check to fail"
aws route53 update-health-check --health-check-id "$HEALTH_CHECK_ID" --inverted >/dev/null

echo "Step 3: promoting the Hyderabad replica"
aws rds promote-read-replica --region "$DR_REGION" --db-instance-identifier "$REPLICA_ID" >/dev/null
sleep 60
aws rds wait db-instance-available --region "$DR_REGION" --db-instance-identifier "$REPLICA_ID"

echo "Step 4: scaling the DR app tier"
aws autoscaling update-auto-scaling-group --region "$DR_REGION" \
  --auto-scaling-group-name orders-api-dr --min-size 4 --desired-capacity 4

echo "Step 5: checking what DNS answers now"
dig +short api.orders.example.com

END=$(date +%s)
echo "Recovery took $(( (END - START) / 60 )) minutes"
```

*dr-drill.sh: the --inverted flag makes Route 53 treat a healthy check as failed, which is a safe way to rehearse failover.*

On the second drill, the output looked like this. Your numbers will differ.

```plaintext
Step 1: replica lag in seconds
2.0
Step 2: forcing the Mumbai health check to fail
Step 3: promoting the Hyderabad replica
Step 4: scaling the DR app tier
Step 5: checking what DNS answers now
orders-alb-hyd-1876234401.ap-south-2.elb.amazonaws.com.
18.60.112.41
Recovery took 38 minutes
```

Promotion of a read replica is one way. After the drill the old Mumbai database is no longer the source, so failing back means building a fresh replica in the other direction. Plan and time that step too.

---

## 7. Running DR Drills That Prove Something

A drill is only useful if it measures RTO and RPO against the targets and produces a list of fixes. Vanya's drill process now looks like this.

1. **Schedule it:** pick a low traffic window, tell support and the hospital partner, and name one incident commander.
2. **Record the start:** note the time and the last committed order ID in Mumbai.
3. **Run the script:** follow the runbook exactly, with no tribal knowledge allowed.
4. **Measure RPO:** compare the last order ID visible in Hyderabad with the one noted at the start.
5. **Measure RTO:** time from start until a real test order succeeds through the public URL.
6. **Fail back:** rebuild replication toward Mumbai and switch traffic back the same way.
7. **Write the report:** what broke, who fixes it and by when, then update the runbook in Git.

For deeper testing, **AWS Fault Injection Service** can inject failures such as stopping instances or disrupting network connectivity, and **AWS Resilience Hub** can assess an application against the RTO and RPO you set for it.

> 💡 **What changed**
> 
> The tools Vanya used in the second drill were mostly the same ones that existed before. What changed was that every assumption in the old document was turned into a command, run on a schedule, and timed with a stopwatch.

---

## 8. Common Myths

**✅ Pros**

- Reality: Multi-AZ protects against a zone failure, not against corruption, deletion or a region problem.
- Reality: a plan proves itself only in a timed drill, ideally every quarter for Tier 0.
- Reality: most systems are fine with backup and restore if the backups leave the region.
- Reality: if the attacker has admin in your only account, the backups in that account can go too.

**❌ Cons**

- Myth: we run Multi-AZ, so we do not need disaster recovery.
- Myth: a detailed document means we can recover.
- Myth: every system needs active active across regions.
- Myth: daily snapshots in the same account are enough protection.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Backups only in the primary region | A region event takes the backups with it | Use AWS Backup copy actions to the DR region |
| Forgetting KMS keys and AMIs | Copied snapshots cannot be restored or launched | Use multi region keys and copy AMIs in the pipeline |
| One RTO for every system | Huge cost or weak protection for critical apps | Tier systems by business impact |
| Never testing failback | You are stuck in the DR region for weeks | Time the return trip in every drill |
| DNS TTL of 3600 seconds | Clients keep hitting the dead region for an hour | Use a TTL of 60 seconds on failover records |
| Same account for prod and backups | Ransomware or a bad script deletes everything | Copy to a separate backup account with Vault Lock |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between RTO and RPO? | Time to recover versus data you can lose, both set per system by the business |
| HA versus DR? | HA handles small failures automatically; DR handles region, account or data loss events |
| Explain pilot light versus warm standby | Pilot light keeps data live with servers off; warm standby runs a small full stack |
| How do you test a DR plan? | Timed drills, measured RPO and RTO, failback, a fix list and a runbook in Git |
| How do you protect backups from ransomware? | Cross account copies, Vault Lock, least privilege, separate credentials |

#### A weak answer and a strong one

> We take daily RDS snapshots and we use Multi-AZ, so we are covered for disasters.

> We tiered every system by business impact. The orders API needs a 30 minute RTO and a 1 minute RPO, so it runs warm standby in ap-south-2 with a cross region read replica and Route 53 failover. Lower tiers use AWS Backup with copies to the DR region. Our quarterly drill is a script in Git, and the last one recovered in 38 minutes with about 2 seconds of replica lag.

The strong answer ties targets to business impact, matches strategy to tier and ends with a measured result.

---

## 11. Try This Today

Practise a small backup and restore drill on the free tier in about 45 minutes.

- **Create:** a t3.micro or t2.micro instance in one region and write a file to it.
- **Back up:** create an EBS snapshot, then copy it to a second region with `aws ec2 copy-snapshot`.
- **Restore:** in the second region create a volume from the copy, attach it to a new instance and check the file is there.
- **Measure:** write down how long each step took. That is your real RTO for this tiny system.
- **Clean up:** delete the instances, volumes and snapshots in both regions so nothing is billed.

Three weeks after the failed test, Vanya walked the hospital's auditors through a live drill. Orders moved to Hyderabad in 38 minutes and less than 5 seconds of data was lost. The contract was signed the following week.

---

## 12. Key Takeaways

- Disaster recovery covers region, account and data loss events; high availability covers smaller failures.
- Start with business impact, then set RTO and RPO per tier with the business owner.
- Backup and restore, pilot light, warm standby and active active trade cost for recovery speed.
- Copy backups, AMIs and KMS access to the DR region, and keep a copy in a separate account.
- A runbook should be a script in Git, proven by timed drills that include failback.
- Next up is **Multi-Account AWS Setup**, which shows how separate accounts for production, backups and security limit the blast radius of mistakes and attacks.
