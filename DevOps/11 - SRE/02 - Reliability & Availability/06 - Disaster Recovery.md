# Disaster Recovery

*SRE › Reliability & Availability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-disaster-recovery

Yuvan was the lead DevOps engineer at a health tech startup in Jaipur. Its app booked appointments for about 600 clinics across Rajasthan, and everything ran in AWS Mumbai on one RDS PostgreSQL instance with a Multi AZ standby. When anyone asked about disaster recovery, the answer was always the same: we are Multi AZ, we are fine.

One Friday at 7:40 PM a developer ran `terraform destroy` to clean up what they thought was the staging workspace. It was production. The RDS module had been copied from staging, so `skip_final_snapshot` was true and deletion protection was off. The instance, its standby and its automated backups were all gone in minutes. The only surviving copy was a manual snapshot from six days earlier. Restoring it took 3 hours and 20 minutes, and six days of data, about 41,000 appointments, had to be rebuilt by hand from clinic registers and SMS logs over the next week. Refunds, overtime and lost clinics cost around ₹18 lakh. Multi AZ had protected them from a failed disk. Nothing had protected them from themselves.

![Map of this topic. A black header node says Disaster Recovery and points to six parts. What DR is, recovering from the big one. RPO and RTO, the two numbers. Four DR strategies, from backup to active active. Backups that survive, locked, copied and restorable. The DR drill, Yuvan's deleted database. And interview questions, what they really ask.](../images/sre-disaster-recovery/1796026987309-545467384.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Disaster Recovery Actually Means

> 💡 **In one line**
> 
> Disaster recovery is the plan, tooling and practice for bringing a system and its data back after an event so large that normal redundancy and fault tolerance cannot absorb it.

High availability handles small, frequent failures automatically: a dead instance, a lost zone. Disaster recovery handles rare, large events that take out the redundant copies too, such as deleted data, ransomware, a broken account or a whole region in trouble. DR is usually slower and partly manual, and that is fine, as long as it is planned and tested.

|  | High availability | Backups | Disaster recovery |
|---|---|---|---|
| Protects against | Instance or zone failure | Data loss | Losing the whole system or its data |
| Speed | Seconds, automatic | Depends on restore | Minutes to hours, planned |
| Copies deletes and corruption? | Yes, instantly | No, if older copies exist | No, if done properly |
| Example | RDS Multi AZ standby | Daily snapshot | Restore in another region from a locked vault |

The third row is the lesson Yuvan learned. A Multi AZ standby or a replica copies every change, including a deletion or a bad `UPDATE` without a `WHERE`. Only point in time backups let you go back.

---

## 2. What Counts as a Disaster

People picture earthquakes and floods. In practice most disasters are caused by humans and software.

| Disaster | Real example | What survives it |
|---|---|---|
| Accidental deletion | terraform destroy on the wrong workspace | Backups outside the deleted resource |
| Data corruption | A migration overwrites a column | Point in time recovery to before the bug |
| Ransomware or attacker | Stolen admin keys delete backups too | Locked backups in a separate account |
| Region outage | A large service event in one region | Copies and a plan in a second region |
| Provider or account loss | Account suspended or locked out | Backups held in a separate account |

---

## 3. RPO and RTO: The Two Numbers

- **RPO, recovery point objective:** how much data you can afford to lose, measured in time. An RPO of 5 minutes means losing at most the last 5 minutes of writes.
- **RTO, recovery time objective:** how long the service can be down before it must be back.

Yuvan's real RPO that Friday was six days and the real RTO was 3 hours 20 minutes. Nobody had chosen those numbers; they were simply what the setup happened to give. After the incident, the business agreed on targets per service: 5 minutes RPO and 1 hour RTO for bookings, 24 hours RPO and 8 hours RTO for analytics.

> **Note**
> 
> Set RPO and RTO with the business, not alone. Lower numbers cost more, and only the business can say whether an hour of downtime is worth ₹50,000 a month in extra infrastructure.

---

## 4. The Four DR Strategies

AWS documents four standard strategies, and the same ideas apply on Azure, GCP and on premise.

| Strategy | What runs in the DR site | Typical RTO | Typical RPO | Cost |
|---|---|---|---|---|
| Backup and restore | Nothing, only backups | Hours | Hours | Lowest |
| Pilot light | Data replicated, servers off | Tens of minutes | Minutes | Low |
| Warm standby | A small working copy | Minutes | Seconds to minutes | Medium |
| Multi site active active | Full copy serving traffic | Near zero | Near zero | Highest |

For a 600 clinic booking app, Yuvan chose **backup and restore** with point in time recovery for everyday disasters, plus locked copies in a second region. A one hour RTO did not justify paying for a warm standby.

---

## 5. First, Make Deletion Hard

The cheapest DR is the disaster that never happens. These Terraform settings would have stopped Yuvan's incident.

```hcl
resource "aws_db_instance" "clinic" {
  identifier                  = "clinic-prod"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = "db.m6g.large"
  allocated_storage           = 200
  username                    = "clinic_admin"
  manage_master_user_password = true
  multi_az                    = true
  backup_retention_period     = 14
  deletion_protection         = true
  skip_final_snapshot         = false
  final_snapshot_identifier   = "clinic-prod-final"
  delete_automated_backups    = false
  copy_tags_to_snapshot       = true

  tags = {
    backup = "prod"
  }

  lifecycle {
    prevent_destroy = true
  }
}
```

*Four separate safety nets on one resource.*

- **prevent_destroy:** Terraform refuses any plan that would destroy this resource.
- **deletion_protection:** AWS itself rejects a delete call until someone turns it off.
- **skip_final_snapshot = false:** a final snapshot is taken if the instance is ever deleted.
- **delete_automated_backups = false:** automated backups are kept after deletion. The Terraform default is true, which is exactly what bit Yuvan.

```bash
aws rds describe-db-instances --db-instance-identifier clinic-prod --query 'DBInstances[0].[DeletionProtection,BackupRetentionPeriod,LatestRestorableTime]'
```

*A read only check worth running on every production database.*

With the AWS CLI v2 default JSON output, it looks like this; times will differ.

```plaintext
[
    true,
    14,
    "2026-11-30T05:40:12+00:00"
]
```

`LatestRestorableTime` is usually within about five minutes of now, which tells you the real RPO for in region recovery.

---

## 6. Backups That Survive the Disaster

Backups inside the same account and region share its fate. Yuvan used AWS Backup to keep continuous backups in Mumbai and copy them every hour to a locked vault in the Hyderabad region, ap-south-2.

```hcl
provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "hyderabad"
  region = "ap-south-2"
}

variable "backup_role_arn" {
  type = string
}

resource "aws_backup_vault" "primary" {
  name = "clinic-prod-vault"
}

resource "aws_backup_vault" "dr" {
  provider = aws.hyderabad
  name     = "clinic-dr-vault"
}

resource "aws_backup_vault_lock_configuration" "dr" {
  provider            = aws.hyderabad
  backup_vault_name   = aws_backup_vault.dr.name
  min_retention_days  = 7
  max_retention_days  = 120
  changeable_for_days = 3
}

resource "aws_backup_plan" "prod" {
  name = "clinic-prod-plan"

  rule {
    rule_name                = "continuous-and-hourly"
    target_vault_name        = aws_backup_vault.primary.name
    schedule                 = "cron(0 * * * ? *)"
    enable_continuous_backup = true
    start_window             = 60
    completion_window        = 180

    lifecycle {
      delete_after = 35
    }

    copy_action {
      destination_vault_arn = aws_backup_vault.dr.arn

      lifecycle {
        delete_after = 35
      }
    }
  }
}

resource "aws_backup_selection" "prod" {
  name         = "tagged-prod"
  plan_id      = aws_backup_plan.prod.id
  iam_role_arn = var.backup_role_arn

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "backup"
    value = "prod"
  }
}
```

*Any resource tagged backup = prod is protected, copied across regions, and the copy cannot be deleted early.*

- **enable_continuous_backup:** allows point in time restore for RDS for up to 35 days.
- **copy_action:** sends each backup to the Hyderabad vault, so losing Mumbai does not lose the data.
- **Vault Lock:** after the 3 day grace period, the lock is permanent: nobody, not even the root user, can delete backups before 7 days or change the rule.

![Backup flow from top to bottom. A white node, RDS PostgreSQL clinic-prod in Mumbai, feeds a yellow node, the backup vault in Mumbai with continuous backups and 5 minute point in time recovery. An arrow labelled hourly copy goes to a black node, the locked vault in Hyderabad, ap-south-2, which nobody can delete. A dashed arrow labelled deleted or corrupted data goes from the Mumbai vault to restore in Mumbai to any point in 35 days. A dashed arrow labelled region lost goes from the Hyderabad vault to restore in Hyderabad from the latest copy.](../images/sre-disaster-recovery/1796026988760-822583537.png)

*Two recovery paths: point in time in the same region for mistakes, locked copies in another region for bigger disasters.*

#### Kubernetes state with Velero

For workloads on Kubernetes, Velero backs up cluster objects and persistent volumes to object storage such as S3.

```bash
velero schedule create clinic-daily --schedule="30 1 * * *" --include-namespaces clinic --ttl 720h0m0s
velero backup get
```

```plaintext
NAME                          STATUS      ERRORS   WARNINGS   CREATED                         EXPIRES   STORAGE LOCATION   SELECTOR
clinic-daily-20261130013012   Completed   0        0          2026-11-30 01:30:12 +0530 IST   29d       default            <none>
clinic-daily-20261129013005   Completed   0        0          2026-11-29 01:30:05 +0530 IST   28d       default            <none>
```

---

## 7. Restoring: Point in Time Recovery

A restore in RDS always creates a **new** instance. You never restore over the broken one.

```bash
aws rds restore-db-instance-to-point-in-time --source-db-instance-identifier clinic-prod --target-db-instance-identifier clinic-prod-restored --restore-time 2026-11-30T05:35:00Z --db-instance-class db.m6g.large --multi-az --query 'DBInstance.[DBInstanceIdentifier,DBInstanceStatus]'
aws rds wait db-instance-available --db-instance-identifier clinic-prod-restored
```

*Restore to a moment just before the damage, then wait until the new instance is ready.*

```plaintext
[
    "clinic-prod-restored",
    "creating"
]
```

If the source instance has been deleted but its automated backups were retained, use `--source-dbi-resource-id` instead of the instance name. Then point the app at the new endpoint, through a config change or a DNS record you control.

---

## 8. The DR Drill

A DR plan that has never been run is a guess. Two months after the incident, Yuvan ran a drill on a Saturday morning with a written runbook and a stopwatch.

![DR runbook in two rows. First row, left to right: a black node, declare, with one incident lead. Then a yellow node, restore the database as a new instance. Then deploy the app with Terraform and Argo CD. Second row: switch traffic by updating DNS and secrets, then a black node, verify and record the real RPO and RTO.](../images/sre-disaster-recovery/1796026989556-245186019.png)

*The same five steps every time, written down before anyone needs them.*

1. **Declare:** one person becomes incident lead and starts the clock.
2. **Restore:** restore the latest hourly copy of clinic-prod from the locked vault in Hyderabad.
3. **Deploy:** run the same Terraform with a DR variables file, then let Argo CD sync the app.
4. **Switch:** update the database endpoint in the app secret and the public DNS record.
5. **Verify:** book a test appointment, check row counts against the last known numbers, and record the times.

The first drill took 2 hours 10 minutes, mostly because the DR region was missing two secrets and an ECR image. Yuvan fixed both and ran it again a month later: 52 minutes end to end, with data up to the last hourly copy. For an in region mistake, a point in time restore now brings bookings back with under 5 minutes of data lost.

> 💡 **The real lesson**
> 
> Yuvan's team did not lack backups because they were careless. They lacked them because nobody had ever tried to restore. The drill finds every missing secret, image and permission while there is time to fix it.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: replicas copy deletions and corruption instantly.
- Reality: a backup only counts once a restore has been tested.
- Reality: most disasters are human mistakes, not floods.
- Reality: DR covers people, DNS, secrets and images, not just data.

**❌ Cons**

- Myth: Multi AZ means we have disaster recovery.
- Myth: the backup job is green, so we are safe.
- Myth: DR is only for natural disasters and region outages.
- Myth: if the data is safe, recovery is easy.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Backups in the same account | One stolen key deletes everything | Copy to a locked vault or separate account |
| Never testing restores | Restore fails on the worst day | Drill at least every quarter |
| Copying dev modules to prod | Unsafe defaults like skip_final_snapshot | Separate, reviewed prod settings |
| DR region missing pieces | Secrets, images or quotas absent | Build the DR region from the same code |
| No agreed RPO and RTO | Nobody knows what good enough means | Set targets per service with the business |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| DR versus high availability? | Rare large events versus small frequent failures; replicas copy mistakes |
| Explain RPO and RTO. | Data loss in time versus downtime, set per service with the business |
| Name the four DR strategies. | Backup and restore, pilot light, warm standby, active active, with trade offs |
| How do you protect backups from attackers? | Separate account, Vault Lock or object lock, least privilege |
| How do you know DR works? | Timed drills that measure real RPO and RTO |

#### A weak answer and a strong one

> We take daily backups of the database and we use Multi AZ, so we have disaster recovery covered.

> DR starts from agreed RPO and RTO per service. For our booking service that is 5 minutes and 1 hour, so we use backup and restore: continuous backups for point in time recovery, hourly copies to a locked vault in another region, and deletion protection on the database. Multi AZ is HA, not DR, because it copies a bad delete. We run a timed drill every quarter; the last one took 52 minutes.

The strong answer starts with the business numbers, picks a strategy to match, separates HA from DR and proves it with a measured drill.

---

## 11. Try This Today

Practise a restore for free in about 40 minutes with Docker and PostgreSQL.

- **Start a database:** run `docker run -d --name pg -e POSTGRES_PASSWORD=lab -p 5432:5432 postgres:16` and create a table with a few rows.
- **Back it up:** run `docker exec pg pg_dump -U postgres -Fc postgres` and redirect the output to a file on your laptop.
- **Cause a disaster:** delete the table with `DROP TABLE`, or remove the whole container.
- **Recover and time it:** start a fresh container, restore with `pg_restore`, and write down your RPO and RTO.

---

## 12. Key Takeaways

- Disaster recovery brings back the system and data after events that redundancy cannot absorb.
- Replicas and Multi AZ copy mistakes; only point in time backups let you go back.
- Agree RPO and RTO per service, then pick a strategy from backup and restore to active active.
- Make deletion hard, and keep locked backup copies in another region or account.
- Only a timed drill tells you your real RPO and RTO.
- Next up is **MTBF**, which measures how long a system runs on average between failures and how to use that number honestly.
