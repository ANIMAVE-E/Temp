# RDS

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-rds

Saanvi was the backend and DevOps engineer at a direct to consumer fashion brand in Jaipur doing about 18,000 orders a day. The orders database was PostgreSQL on a single EC2 instance that Saanvi had set up two years earlier. A cron job ran `pg_dump` to S3 every night at 3 AM. Nobody had tested a restore.

On the second night of the Diwali sale, at 11:40 PM, the host under that instance failed. The EBS volume came back, but the database would not start cleanly, and the latest dump was 20 hours old. The site was down for 3 hours. About 6,200 orders worth ₹38 lakh had to be rebuilt from payment gateway reports over the next two days. The founders asked one question: how do we make sure this never happens again? Saanvi's answer was Amazon RDS.

![Map of this topic. A black header node, Amazon RDS, points to six parts in a dashed box. Managed databases: what AWS runs for you. Create and connect: CLI, Terraform and psql. Engines and storage: classes, gp3 and ports. Backups and restore: Saanvi's lost orders. Multi AZ and replicas: failover and read scale. And interview questions: what they really ask.](../images/aws-rds/1796033122015-850787003.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Amazon RDS Is

> 💡 **In one line**
> 
> Amazon Relational Database Service (RDS) runs relational database engines such as PostgreSQL, MySQL, MariaDB, Oracle, SQL Server and Db2 for you, handling provisioning, patching, backups, point in time restore, failover and monitoring, while you still own the schema, queries, users and sizing.

With a database on EC2 you are the DBA, the backup operator and the on call engineer for the server underneath. With RDS you choose an engine, an instance class, storage and a few options, and AWS runs the rest. You connect with the same drivers and tools as before, because it is the real engine. You just cannot SSH into the host.

---

## 2. What AWS Manages and What You Still Own

| Task | Database on EC2 | Amazon RDS |
|---|---|---|
| Hardware and OS patching | You | AWS, in your maintenance window |
| Engine minor upgrades | You | AWS, automatic if you allow it |
| Daily backups and log archiving | You write and test scripts | Automatic, kept 1 to 35 days |
| Failover to another AZ | You build replication and scripts | Multi AZ, automatic |
| Schema, indexes, slow queries | You | Still you |
| Users, passwords, network access | You | Still you, with IAM and security groups |
| Choosing size and storage | You | Still you, but easy to change |

RDS removes the undifferentiated work. A slow query from a missing index stays slow on RDS, so database skills still matter.

---

## 3. Engines, Instance Classes and Storage

| Engine | Default port | Notes |
|---|---|---|
| PostgreSQL | 5432 | Popular default for new apps, wide extension support |
| MySQL | 3306 | Huge ecosystem, common with PHP and Java apps |
| MariaDB | 3306 | MySQL fork, community driven |
| SQL Server | 1433 | Express, Web, Standard and Enterprise editions |
| Oracle | 1521 | Bring your own licence or licence included options |
| Db2 | 50000 | IBM Db2, newest engine on RDS |

- **Instance classes:** `db.t4g` burstable for dev and small apps, `db.m7g` general purpose, `db.r7g` memory optimised for large working sets. The g means AWS Graviton.
- **Storage:** gp3 SSD is the usual choice, with IOPS and throughput you can set separately. io2 is for heavy, latency sensitive workloads.
- **Storage autoscaling:** set a maximum and RDS grows storage before it fills. A full disk was one of Saanvi's old fears.
- **Parameter groups:** engine settings like `max_connections` or `log_min_duration_statement`, applied without editing config files.

Amazon Aurora is listed next to these in the console, but it is a different storage design and gets its own topic next.

---

## 4. High Availability: Multi AZ and Read Replicas

![RDS high availability in two rows. Top row from left: app servers use the DNS name of the endpoint, which stays the same after failover, pointing at the primary in AZ a, highlighted in yellow, which handles reads and writes. Bottom row: the primary copies synchronously to the standby in AZ b, shown in black, which is not readable and takes over on failure. The primary also copies asynchronously to a read replica used for reports.](../images/aws-rds/1796033122869-148862310.png)

*Multi AZ is for surviving failures. Read replicas are for spreading reads.*

|  | Multi AZ DB instance | Multi AZ DB cluster | Read replica |
|---|---|---|---|
| Purpose | High availability | High availability plus readable standbys | Scale reads, reporting, DR |
| Replication | Synchronous | Semi synchronous, two standbys | Asynchronous |
| Can you read from standby? | No | Yes, through the reader endpoint | Yes |
| Failover | Automatic, usually one to two minutes | Automatic, usually faster | Manual promotion |
| Engines | All RDS engines | MySQL and PostgreSQL | Most engines, up to 15 replicas for MySQL, MariaDB, PostgreSQL |

On failover, RDS points the same endpoint DNS name at the standby. Apps must reconnect, so make sure connection pools retry and do not cache DNS forever. You can rehearse it any time.

```bash
aws rds reboot-db-instance --db-instance-identifier orders-db --force-failover
```

*Reboots with failover on a Multi AZ instance. Run it in a quiet window and watch the app reconnect.*

---

## 5. Creating an RDS Instance

Saanvi created the new database in private subnets of the Mumbai VPC. The DB subnet group and security group already existed; the security group allows 5432 only from the app servers' security group.

```bash
aws rds create-db-instance \
  --db-instance-identifier orders-db \
  --engine postgres \
  --db-instance-class db.m7g.large \
  --allocated-storage 100 \
  --max-allocated-storage 500 \
  --storage-type gp3 \
  --storage-encrypted \
  --master-username dbadmin \
  --manage-master-user-password \
  --db-name orders \
  --multi-az \
  --db-subnet-group-name orders-private \
  --vpc-security-group-ids sg-0db1234567890abcd \
  --no-publicly-accessible \
  --backup-retention-period 14 \
  --preferred-backup-window 20:00-20:30 \
  --preferred-maintenance-window sun:21:00-sun:21:30 \
  --copy-tags-to-snapshot \
  --deletion-protection \
  --enable-cloudwatch-logs-exports postgresql
```

*Without --engine-version, RDS picks the current default PostgreSQL version.*

- **--manage-master-user-password:** RDS creates the password in AWS Secrets Manager and can rotate it. No password in shell history.
- **--max-allocated-storage 500:** turns on storage autoscaling up to 500 GiB.
- **--backup-retention-period 14:** keeps automated backups and point in time restore for 14 days.
- **Windows:** in UTC, so backups start at 1:30 AM and maintenance at 2:30 AM on Monday in India.
- **--deletion-protection:** blocks delete calls until someone turns it off on purpose.

```bash
aws rds wait db-instance-available --db-instance-identifier orders-db
aws rds describe-db-instances --db-instance-identifier orders-db \
  --query 'DBInstances[0].{Status:DBInstanceStatus,Endpoint:Endpoint.Address,Port:Endpoint.Port,MultiAZ:MultiAZ,Engine:EngineVersion}'
```

```plaintext
{
    "Status": "available",
    "Endpoint": "orders-db.c8x2kq4vzt1m.ap-south-1.rds.amazonaws.com",
    "Port": 5432,
    "MultiAZ": true,
    "Engine": "17.6"
}
```

That is the shape of the output; your endpoint and engine version will differ. Connect from an app server with TLS verification, using the RDS certificate bundle.

```bash
curl -sO https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem
psql "host=orders-db.c8x2kq4vzt1m.ap-south-1.rds.amazonaws.com port=5432 dbname=orders user=dbadmin sslmode=verify-full sslrootcert=global-bundle.pem"
```

#### The same database in Terraform

Saanvi kept the real setup in Terraform so staging and production stay identical.

```hcl
resource "aws_db_instance" "orders" {
  identifier                      = "orders-db"
  engine                          = "postgres"
  engine_version                  = "17"
  instance_class                  = "db.m7g.large"
  allocated_storage               = 100
  max_allocated_storage           = 500
  storage_type                    = "gp3"
  storage_encrypted               = true
  db_name                         = "orders"
  username                        = "dbadmin"
  manage_master_user_password     = true
  multi_az                        = true
  db_subnet_group_name            = "orders-private"
  vpc_security_group_ids          = ["sg-0db1234567890abcd"]
  publicly_accessible             = false
  backup_retention_period         = 14
  backup_window                   = "20:00-20:30"
  maintenance_window              = "sun:21:00-sun:21:30"
  copy_tags_to_snapshot           = true
  deletion_protection             = true
  skip_final_snapshot             = false
  final_snapshot_identifier       = "orders-db-final"
  enabled_cloudwatch_logs_exports = ["postgresql"]
}
```

*engine_version 17 lets RDS choose the minor version and keep it patched.*

---

## 6. Backups, Snapshots and Point in Time Restore

- **Automated backups:** a daily storage snapshot plus transaction logs shipped to S3 about every 5 minutes. Together they allow restore to any second in the retention period, up to roughly the last 5 minutes.
- **Manual snapshots:** taken when you ask, kept until you delete them. Take one before every risky migration.
- **Restores create a new instance:** RDS never overwrites the running database. You restore beside it, check, then switch or copy data back.

![Point in time restore in two rows. Top row from left: a daily snapshot taken in the backup window, then transaction logs shipped to S3 every 5 minutes, then pick a time, 06:40 UTC, highlighted in yellow. Bottom row: RDS builds a new instance called orders-db-restore, then you copy the missing rows back and delete the restore, shown in black.](../images/aws-rds/1796033123632-483450355.png)

*A restore never touches the live database. It builds a new one at the moment you pick.*

```bash
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier orders-db \
  --target-db-instance-identifier orders-db-restore \
  --restore-time 2026-11-12T06:40:00Z \
  --db-subnet-group-name orders-private \
  --vpc-security-group-ids sg-0db1234567890abcd \
  --no-multi-az
```

*Builds a Single AZ copy of orders-db exactly as it was at 06:40 UTC.*

> 💡 **A backup is only real once restored**
> 
> Saanvi's old dumps existed for two years and failed the one time they mattered. On RDS, a restore is one command, so restore drills can become a monthly calendar item instead of a hope.

---

## 7. Saanvi's Orders Database, Done Properly

1. **Built RDS PostgreSQL** Multi AZ with Terraform, 14 day backups, encryption and deletion protection.
2. **Migrated** the data with AWS DMS running full load plus ongoing changes, then switched the app's connection string at 4 AM.
3. **Added a read replica** for the finance team's daily reports, which had been slowing checkout every morning.
4. **Set CloudWatch alarms** on CPU, `FreeStorageSpace`, `DatabaseConnections` and `ReplicaLag`.
5. **Rehearsed failover** with a forced failover reboot; checkout errors lasted about 70 seconds while the app reconnected.
6. **Rehearsed restore** monthly with point in time restore into a temporary instance.

The drills paid off a year later, on 12 November. A buggy script deleted 1,140 order rows at 12:15 PM. Saanvi restored the database to 12:10 PM IST, which is 06:40 UTC, beside production, copied the missing rows back with `pg_dump` and `psql`, and deleted the temporary instance. The whole fix took 40 minutes, with no downtime and no rebuilding orders from gateway reports.

---

## 8. Common Myths

**✅ Pros**

- Reality: the Multi AZ standby is for failover; use read replicas or a Multi AZ DB cluster to serve reads.
- Reality: RDS runs the real engine, so normal drivers, psql and mysql clients work.
- Reality: AWS handles the server, but slow queries and bad indexes are still yours.
- Reality: a restore creates a new instance; the live one is never overwritten.

**❌ Cons**

- Myth: a Multi AZ instance doubles read capacity.
- Myth: RDS needs special AWS drivers and SQL.
- Myth: with RDS you no longer need database skills.
- Myth: point in time restore rewinds the production database in place.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Publicly accessible with 0.0.0.0/0 on 5432 | Bots find and brute force it within hours | Private subnets, security group from app servers only |
| Single AZ for production | One AZ issue means a long outage | Multi AZ for anything customers use |
| Backup retention set to 0 | Automated backups and point in time restore are off | Keep 7 to 35 days and test restores |
| Reports on the primary | Heavy queries slow checkout | Send them to a read replica |
| Password in Terraform or code | It leaks through state, logs or Git | manage_master_user_password with Secrets Manager |
| Apps that never reconnect | Failover finishes but the app stays broken | Retry logic, short DNS caching, test failover |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does RDS manage for you? | Hardware, OS, patching, backups, failover, monitoring; you still own schema and queries |
| Multi AZ vs read replica? | Synchronous standby for HA vs asynchronous copies for reads; standby not readable on a DB instance |
| How does failover work? | Same endpoint repointed to the standby, one to two minutes, apps must reconnect |
| How do you recover a dropped table? | Point in time restore to a new instance, copy data back, delete the restore |
| RDS or a database on EC2? | RDS unless you need OS access or unsupported extensions or engines |

#### A weak answer and a strong one

> RDS is a managed database service and Multi AZ makes it faster.

> RDS runs engines like PostgreSQL and MySQL for me, with patching, backups and failover handled. Multi AZ keeps a synchronous standby in another AZ and repoints the endpoint on failure in a minute or two, but it does not serve reads; for that I add read replicas. When a script deleted rows, I used point in time restore into a new instance and copied the rows back, with no downtime.

The strong answer separates availability from read scaling and shows a real recovery.

---

## 11. Try This Today

Use the free tier, or the credits on a newer AWS account, and delete everything afterwards. It takes about 45 minutes.

- **Create:** an RDS PostgreSQL `db.t4g.micro`, Single AZ, 20 GiB gp3, not publicly accessible, with backup retention of 1 day.
- **Connect:** from an EC2 instance in the same VPC using `psql` with `sslmode=verify-full`, create a table and insert 10 rows.
- **Restore:** note the time, delete 5 rows, then run `restore-db-instance-to-point-in-time` to a minute before and check the rows are back in the new instance.
- **Clean up:** delete both instances and skip the final snapshot for this lab only.

---

## 12. Key Takeaways

- RDS runs real database engines while AWS handles servers, patching, backups and failover.
- Multi AZ is for availability; read replicas are for reads and reporting.
- Keep databases in private subnets and passwords in Secrets Manager.
- Point in time restore always builds a new instance, so practise it regularly.
- Apps must retry and reconnect, or failover will not save them.
- Next up is **Aurora**, which looks like MySQL and PostgreSQL on the outside but uses a distributed storage layer shared across three Availability Zones.
