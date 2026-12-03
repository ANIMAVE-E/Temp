# Multi-AZ

*AWS › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-multi-az

Charvi was an SRE at a digital lending company in Gurugram. On the 5th of every month, about 1.2 lakh customers had EMIs auto debited, and the job that ran it read and wrote to one Amazon RDS for PostgreSQL instance called `loans-db`. It was a Single AZ instance in `ap-south-1a`. Multi AZ had been switched off two years earlier to save money.

On the 5th at 9:12 AM, the hardware under `loans-db` failed. RDS noticed and started recovering the instance on a new host, but the database was unavailable for 1 hour 48 minutes. Around 7,800 auto debits missed their bank window, and the company waived bounce charges worth ₹4.6 lakh and spent a week explaining itself to two lending partners. The data was safe. The problem was that one machine in one building was the only thing standing between customers and their loans. Charvi's job was to make sure the next hardware failure became a one minute blip.

![Map of this topic. A black header node, Multi-AZ on RDS, points to six parts in a dashed box. Synchronous standby: a copy in another AZ. Turn on and test: force a failover. How failover works: DNS moves to the standby. Apps that survive it: DNS TTL and retries. Instance versus cluster, and Aurora. And interview questions, with Charvi's EMI morning.](../images/aws-multi-az/1796033946583-241978220.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-AZ Means

> 💡 **In one line**
> 
> Multi-AZ is an RDS deployment option that keeps a synchronous standby copy of your database in a second Availability Zone and automatically fails over to it, behind the same endpoint, when the primary's host, storage or whole AZ fails.

An **Availability Zone** is one or more data centres with their own power, cooling and networking, a few kilometres away from the other AZs in the same region. The Mumbai region, `ap-south-1`, has three. Problems like a failed host, a storage fault or a power issue usually hit one AZ, not all of them. Multi-AZ uses that fact.

Multi-AZ is about **availability**: keeping the database reachable. It does not add read capacity, and it does not protect you from bad data, because every write, including a wrong one, is copied to the standby.

> Read replicas help you scale. Multi-AZ helps you survive. Backups help you undo.

---

## 2. How a Multi-AZ DB Instance Works

![Multi-AZ DB instance layout in two rows. Top row: app servers sending reads and writes connect to the DB endpoint, one DNS name, shown in black, which points to the primary in ap-south-1a, highlighted in yellow. An arrow labelled synchronous write goes from the primary to the bottom row: the standby in ap-south-1b, and from it the backups, which are taken from the standby.](../images/aws-multi-az/1796033947891-773407065.png)

*One endpoint, two copies in two AZs. Only the primary serves traffic.*

- **Synchronous replication:** a write is acknowledged to your app only after it is safely stored in both AZs. Committed data is never lost in a failover.
- **Standby is passive:** in the classic Multi-AZ DB instance deployment, you cannot connect to the standby or read from it.
- **One endpoint:** your app uses the same DNS name before and after a failover. RDS changes where it points.
- **Backups from the standby:** for MySQL, MariaDB, PostgreSQL and Oracle, snapshots are taken from the standby, so the primary avoids the I/O pause.
- **Cost:** you pay for the standby instance and its storage, roughly double a Single AZ instance. Replication traffic between the AZs is not charged.

Synchronous commits add a little write latency, usually a few milliseconds, because each write waits for the second AZ. For most apps this is invisible. For a chatty app doing thousands of tiny writes per request, measure it.

---

## 3. What Happens During a Failover

RDS monitors the primary all the time. When it decides the primary is unhealthy, it fails over without anyone pressing a button.

![Failover steps in two rows. Top row: a failure is detected in the host, storage or AZ. The standby is promoted, highlighted in yellow because it already has every commit. DNS is updated so the endpoint points to ap-south-1b. Bottom row: apps reconnect using the same hostname, which now resolves to a new IP, and then RDS builds a new standby, shown in black, so the database is back in two AZs.](../images/aws-multi-az/1796033948944-654755160.png)

*Failover is a DNS change plus a promotion. Your app must reconnect to finish the job.*

RDS fails over automatically when any of these happen:

- The AZ of the primary has an outage or loses network connectivity.
- The primary's host or its storage fails.
- You change the instance class, or RDS applies operating system patches in a maintenance window.
- You reboot with `--force-failover`, which is how you test it.

For a Multi-AZ DB instance, failover usually completes in 60 to 120 seconds. Large transactions in flight or very busy instances can take longer. When it finishes, the old primary's AZ becomes the home of the new standby once RDS has rebuilt it.

> **Note**
> 
> Engine version upgrades are different. On a Multi-AZ DB instance, RDS upgrades the primary and standby at the same time, so an engine upgrade still causes downtime. Plan it in a quiet window.

---

## 4. Turning It On and Testing It

Converting an existing instance needs no downtime. RDS takes a snapshot, builds the standby in another AZ from it and starts syncing. Writes can be a little slower while that happens, so Charvi ran it on a quiet Sunday afternoon.

```bash
aws rds modify-db-instance \
  --db-instance-identifier loans-db \
  --multi-az \
  --apply-immediately
aws rds wait db-instance-available --db-instance-identifier loans-db
```

*Without --apply-immediately, the change waits for the next maintenance window.*

```bash
aws rds describe-db-instances \
  --db-instance-identifier loans-db \
  --query 'DBInstances[0].{MultiAZ:MultiAZ,Primary:AvailabilityZone,Standby:SecondaryAvailabilityZone}'
```

In the Mumbai region the output looks like this:

```plaintext
{
    "MultiAZ": true,
    "Primary": "ap-south-1a",
    "Standby": "ap-south-1b"
}
```

In Terraform it is one argument. The DB subnet group must have subnets in at least two AZs, or RDS has nowhere to put the standby.

```hcl
resource "aws_db_instance" "loans" {
  identifier                  = "loans-db"
  engine                      = "postgres"
  engine_version              = "17"
  instance_class              = "db.m7g.xlarge"
  allocated_storage           = 200
  storage_type                = "gp3"
  storage_encrypted           = true
  username                    = "dbadmin"
  manage_master_user_password = true
  multi_az                    = true
  db_subnet_group_name        = "loans-private-3az"
  backup_retention_period     = 14
  deletion_protection         = true
  final_snapshot_identifier   = "loans-db-final"
}
```

#### Force a failover on purpose

A failover you have never seen is a failover you cannot trust. Charvi scheduled a drill and watched the app while it ran.

```bash
aws rds reboot-db-instance --db-instance-identifier loans-db --force-failover
aws rds describe-events \
  --source-type db-instance \
  --source-identifier loans-db \
  --duration 30 \
  --query 'Events[].[Date,Message]' \
  --output text
```

The event log after the drill looked like this; exact message wording can vary by engine.

```plaintext
2026-11-22T09:31:04.112000+00:00	Multi-AZ instance failover started.
2026-11-22T09:31:11.845000+00:00	DB instance restarted
2026-11-22T09:32:09.377000+00:00	Multi-AZ instance failover completed.
```

RDS finished in 65 seconds. Charvi's app took 6 minutes to recover. That gap is the most common Multi-AZ surprise.

---

## 5. Making Apps Survive the Switch

After a failover, the endpoint name resolves to a new IP address. Old TCP connections to the dead primary do not close cleanly; they just hang. So the app must notice quickly, look the name up again and reconnect.

1. **Respect DNS changes:** some JVM setups cache DNS answers for a long time. Set the JVM's DNS cache to a few seconds.
2. **Fail fast on dead connections:** set connect timeouts and keepalives so the pool drops broken connections in seconds, not minutes.
3. **Retry with backoff:** retry failed reads, and retry writes only when they are safe to repeat.
4. **Consider RDS Proxy:** it keeps client connections open and sends them to the new primary itself, so apps do not wait on DNS.

```plaintext
networkaddress.cache.ttl=5
networkaddress.cache.negative.ttl=3
```

*Two lines in the JVM's java.security file. Java now looks up the RDS endpoint again every 5 seconds.*

```python
import time

import psycopg

DSN = (
    "host=loans-db.cx7f2k9p1abc.ap-south-1.rds.amazonaws.com "
    "dbname=loans user=app sslmode=require connect_timeout=5"
)


def fetch_with_retry(sql, params, attempts=8):
    for attempt in range(attempts):
        try:
            with psycopg.connect(DSN) as conn:
                return conn.execute(sql, params).fetchall()
        except psycopg.OperationalError:
            if attempt == attempts - 1:
                raise
            time.sleep(min(2 ** attempt, 20))
```

*A read that keeps retrying for about 70 seconds, long enough to ride out a normal failover. The password comes from the PGPASSWORD environment variable.*

> 💡 **Why the drill mattered**
> 
> RDS did its part in about a minute. The extra five minutes came from the app holding dead connections and old DNS answers. Without a planned drill, Charvi would have found that out on the next EMI day.

---

## 6. Single-AZ, Multi-AZ Instance, Multi-AZ Cluster and Aurora

|  | Single AZ | Multi-AZ DB instance | Multi-AZ DB cluster | Aurora with replicas |
|---|---|---|---|---|
| Copies of the instance | 1 | Primary plus 1 standby | Writer plus 2 readable standbys | Writer plus up to 15 replicas |
| Replication | None | Synchronous | Semisynchronous | Shared storage, 6 copies in 3 AZs |
| Read from standby? | No standby | No | Yes, reader endpoint | Yes, reader endpoint |
| Typical failover | Host recovery, can be long | 60 to 120 seconds | Typically under 35 seconds | Typically around 30 seconds |
| Engines | All RDS engines | All RDS engines | MySQL and PostgreSQL | Aurora MySQL and PostgreSQL |
| Good for | Dev and test | Most production databases | Faster failover plus some read scale | High scale, fast failover |

The Multi-AZ DB cluster spreads three instances across three AZs. A write commits once at least one reader has it, which is why it is called semisynchronous. Charvi stayed on the Multi-AZ DB instance, because the database did not need read scaling and the team already knew how to run it.

---

## 7. Charvi's Next EMI Morning

Four months later, on the 5th at 9:40 AM, the primary in `ap-south-1a` lost its storage path. RDS failed over to `ap-south-1b` in 71 seconds. The auto debit job saw a burst of connection errors, retried, and carried on. Total failed debits: zero. The only sign of the incident was a CloudWatch graph with a one minute dip and an RDS event email. The standby added about ₹25,000 a month, a small fraction of what the first outage had cost in waived charges alone.

---

## 8. Common Myths

**✅ Pros**

- Reality: Multi-AZ copies a bad DELETE to the standby too; only backups can undo it.
- Reality: the classic standby cannot serve reads; use read replicas or a Multi-AZ DB cluster for that.
- Reality: failover takes about a minute or two, and apps must reconnect.
- Reality: engine upgrades still need downtime on a Multi-AZ DB instance.

**❌ Cons**

- Myth: Multi-AZ is a backup, so snapshots are optional.
- Myth: the standby doubles your read capacity for free.
- Myth: failover is instant and invisible to the app.
- Myth: with Multi-AZ, maintenance never causes downtime.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Never testing failover | App recovery time is unknown until a real outage | Run reboot --force-failover in a planned drill |
| Connecting by IP address | After failover the app keeps calling the dead primary | Always use the RDS endpoint name |
| Long DNS caching in the app | Minutes of errors after a one minute failover | Short JVM DNS TTL, or RDS Proxy |
| Subnet group in one AZ | RDS cannot place a standby | Use private subnets in at least two AZs |
| Turning Multi-AZ off to save money in prod | One host failure becomes hours of downtime | Keep it on in prod and save on dev and test instead |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does Multi-AZ protect against? | Host, storage and AZ failure; not bad data, not read load |
| Multi-AZ vs read replica? | Sync standby with automatic failover versus async readable copy |
| What happens in a failover? | Standby promoted, endpoint DNS updated, apps reconnect, new standby built |
| Why did the app take 6 minutes to recover after a 1 minute failover? | DNS caching and dead pooled connections; fix TTL, timeouts, retries |
| Multi-AZ DB instance vs Multi-AZ DB cluster? | One passive standby versus two readable standbys and faster failover |

#### A weak answer and a strong one

> Multi-AZ keeps a copy of the database in another zone so we never have downtime and never lose data.

> Multi-AZ keeps a synchronous standby in a second AZ. If the primary's host, storage or AZ fails, RDS promotes the standby and points the same endpoint at it, usually in 60 to 120 seconds, with no committed data lost. It does not protect against bad writes, so we still keep backups, and it does not scale reads. We drill failovers with a forced reboot, and we found our real recovery time depended on the app's DNS caching and connection pool, so we fixed those too.

The strong answer gives the timing, separates availability from backups and read scaling, and shows that the candidate has watched a real failover from the app side.

---

## 11. Try This Today

About 40 minutes. Use a `db.t4g.micro` PostgreSQL or MySQL instance. Multi-AZ doubles the instance hours, so check what your free tier or credits cover and delete everything at the end.

1. Create a Single AZ instance in a subnet group that has subnets in two AZs.
2. Run `modify-db-instance --multi-az --apply-immediately` and wait for it to be available.
3. Check `AvailabilityZone` and `SecondaryAvailabilityZone` with `describe-db-instances`.
4. Start a loop that runs `SELECT now()` every second from your laptop or an EC2 instance.
5. Run `reboot-db-instance --force-failover` and count how many seconds the loop fails.
6. Check the AZs again, read `describe-events`, then delete the instance.

---

## 12. Key Takeaways

- Multi-AZ keeps a synchronous standby in another AZ and fails over automatically behind the same endpoint.
- A Multi-AZ DB instance usually fails over in 60 to 120 seconds with no committed data lost.
- The standby is not readable and Multi-AZ is not a backup. It is only for availability.
- Test failover with a forced reboot and fix app side DNS caching, timeouts and retries.
- Multi-AZ DB clusters and Aurora fail over faster and also give you readable standbys.
- Next up is **Sharding**, which splits data across several databases when one primary can no longer handle all the writes.
