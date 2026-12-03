# Cloud SQL

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-sql

Manav was the only DevOps engineer at an online test prep company in Pune with about 1.2 lakh students. The main PostgreSQL database ran on a single Compute Engine VM that Manav had set up two years earlier. A cron job ran `pg_dump` at 1 AM every night and copied the file to a Cloud Storage bucket. Nobody had ever tested a restore.

Then, on a mock test result day, a developer ran an `UPDATE` on the results table at 11:40 AM without a `WHERE` clause. In under a second, 38,000 students had the same score. The only backup was from 1 AM, so restoring it meant losing almost eleven hours of submissions and payments. Manav spent the next six hours rebuilding rows from application logs while support handled more than 900 angry messages. The CTO asked one question in the review: *why are we running a database by hand when Google will run it for us?* That question is what this topic answers.

![Map of this topic. At the top is Cloud SQL. Below it are six parts: what Cloud SQL is, managed MySQL, PostgreSQL and SQL Server. Editions and HA, a primary plus a standby. Creating an instance, with gcloud and Terraform. Backups and PITR, to undo a bad query. Connecting safely, with private IP and the Auth Proxy. And interview questions, what they really ask.](../images/gcp-cloud-sql/1796026545496-878562175.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud SQL Actually Is

> 💡 **In one line**
> 
> Cloud SQL is Google Cloud's fully managed relational database service for MySQL, PostgreSQL and SQL Server, where Google runs the servers, patching, backups, replication and failover while you keep control of schemas, users and queries.

With Cloud SQL you still get a normal database. Your app uses the same PostgreSQL or MySQL driver as before. What changes is who looks after the machine underneath. You do not SSH into a Cloud SQL instance, you do not install packages on it, and you do not get root on the operating system.

In exchange, a lot of boring and risky work disappears from your plate: OS and minor version patches, daily backups, point in time recovery, storage growth, a standby in another zone, read replicas and monitoring.

| Task | Postgres on your own VM | Cloud SQL |
|---|---|---|
| OS and minor version patches | You, at night, by hand | Google, inside your maintenance window |
| Daily backups | Your cron script | Automated, retention you choose |
| Restore to any second | Only if you set up WAL archiving | One flag: point in time recovery |
| Standby in another zone | You build and test replication | One setting: availability type regional |
| Disk getting full | 3 AM alert, resize by hand | Storage can grow automatically |
| Root access to the server | Yes | No, only database level access |

---

## 2. Editions, Machine Types and High Availability

Cloud SQL comes in two editions. **Enterprise** is the general purpose option. **Enterprise Plus** adds faster machine families, a higher availability SLA, longer point in time recovery retention and near zero downtime planned maintenance.

|  | Enterprise | Enterprise Plus |
|---|---|---|
| Engines | MySQL, PostgreSQL, SQL Server | MySQL, PostgreSQL, SQL Server |
| Availability SLA with HA | 99.95% | 99.99%, including maintenance |
| Point in time recovery logs | Up to 7 days | Up to 35 days |
| Planned maintenance downtime | A short restart, often under a minute | Usually under a second |
| Machine tiers | Shared core and db-custom tiers | Performance optimised tiers such as db-perf-optimized-N-4 |
| Typical fit | Most apps, dev and test | Revenue critical, high traffic systems |

High availability is a separate switch called the **availability type**. A *zonal* instance lives in one zone. A *regional* instance has a primary in one zone and a standby in a second zone of the same region. Every write is replicated synchronously to the standby, so a committed transaction is not lost if the primary's zone fails. When Cloud SQL detects that the primary is unhealthy, it fails over to the standby and the instance keeps the same IP address and connection name. Apps must reconnect.

> **Note**
> 
> The standby in a regional instance is not a read replica. You cannot send queries to it. It exists only to take over. For extra read capacity you create read replicas, which use asynchronous replication and can sit in the same or another region.

---

## 3. Creating a Production Instance

Here is the instance Manav created to replace the VM, in the Mumbai region with a standby, private IP only, and point in time recovery turned on. The backup start time is in UTC, so 20:30 UTC is 2 AM in India.

```bash
gcloud sql instances create results-db \
  --database-version=POSTGRES_16 \
  --edition=ENTERPRISE \
  --tier=db-custom-2-8192 \
  --region=asia-south1 \
  --availability-type=REGIONAL \
  --storage-type=SSD \
  --storage-size=100 \
  --storage-auto-increase \
  --backup-start-time=20:30 \
  --retained-backups-count=14 \
  --enable-point-in-time-recovery \
  --retained-transaction-log-days=7 \
  --maintenance-window-day=SUN \
  --maintenance-window-hour=21 \
  --network=projects/prep-prod/global/networks/prod-vpc \
  --no-assign-ip \
  --deletion-protection
```

*`db-custom-2-8192` means 2 vCPUs and 8192 MB of RAM. `--no-assign-ip` skips the public IP, and `--deletion-protection` blocks accidental deletes.*

The `--network` flag needs **private services access** set up once on the VPC, which reserves an IP range and peers it with Google's service network. Creation then takes several minutes. Afterwards, add a database and an application user.

```bash
gcloud sql databases create results --instance=results-db
gcloud sql users create app_user --instance=results-db \
  --password="$(gcloud secrets versions access latest --secret=results-db-password)"
gcloud sql instances list
```

```plaintext
Creating Cloud SQL database...done.
Created database [results].
Creating Cloud SQL user...done.
Created user [app_user].
NAME        DATABASE_VERSION  LOCATION       TIER              PRIMARY_ADDRESS  PRIVATE_ADDRESS  STATUS
results-db  POSTGRES_16       asia-south1-a  db-custom-2-8192  -                10.20.0.3        RUNNABLE
```

This is the output trimmed to the key lines, from a project with private IP only; your names and addresses will differ. A dash under `PRIMARY_ADDRESS` confirms there is no public IP. The same instance in Terraform:

```hcl
resource "google_sql_database_instance" "results" {
  name                = "results-db"
  database_version    = "POSTGRES_16"
  region              = "asia-south1"
  deletion_protection = true

  settings {
    edition           = "ENTERPRISE"
    tier              = "db-custom-2-8192"
    availability_type = "REGIONAL"
    disk_type         = "PD_SSD"
    disk_size         = 100
    disk_autoresize   = true

    backup_configuration {
      enabled                        = true
      start_time                     = "20:30"
      point_in_time_recovery_enabled = true
      transaction_log_retention_days = 7

      backup_retention_settings {
        retained_backups = 14
      }
    }

    ip_configuration {
      ipv4_enabled    = false
      private_network = "projects/prep-prod/global/networks/prod-vpc"
    }

    maintenance_window {
      day  = 7
      hour = 21
    }
  }
}
```

*In Terraform, maintenance day 7 means Sunday. `deletion_protection` here stops Terraform itself from destroying the instance.*

---

## 4. Connecting Safely: Private IP, Auth Proxy and IAM

There are two network paths into a Cloud SQL instance. A **public IP** is reachable from the internet but only from addresses you list as authorised networks. A **private IP** lives inside your VPC and is reachable only from inside it or from connected networks. For production, private IP is the safer default.

On top of the network path, Google recommends the **Cloud SQL Auth Proxy** or one of the Cloud SQL language connectors. The proxy runs next to your app, checks that its service account has the `roles/cloudsql.client` role, and opens an encrypted TLS tunnel to the instance. Your app simply connects to `127.0.0.1`, so you do not manage SSL certificates or IP allowlists by hand.

![Connection and high availability path from top to bottom. App pods on GKE talk to localhost port 5432. The Cloud SQL Auth Proxy runs as a sidecar, checks IAM and uses TLS, highlighted in yellow. It reaches the private IP 10.20.0.3 inside the VPC. Inside a dashed box, the primary in asia-south1-a, in yellow, replicates synchronously to the standby in asia-south1-b. The primary also writes daily backups and WAL logs, shown in black.](../images/gcp-cloud-sql/1796026546189-717213130.png)

*The app only sees localhost. The proxy, the private IP and the standby do the hard work.*

On GKE the proxy usually runs as a sidecar. Here it is a native sidecar, an init container with `restartPolicy: Always`, so it starts before the app and stops after it. The pod uses Workload Identity, so no key file is mounted.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      serviceAccountName: results-api
      initContainers:
        - name: cloud-sql-proxy
          image: gcr.io/cloud-sql-connectors/cloud-sql-proxy:2.14.0
          restartPolicy: Always
          args:
            - "--private-ip"
            - "--structured-logs"
            - "--port=5432"
            - "prep-prod:asia-south1:results-db"
          securityContext:
            runAsNonRoot: true
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
      containers:
        - name: api
          image: asia-south1-docker.pkg.dev/prep-prod/apps/results-api:1.8.2
          env:
            - name: DB_HOST
              value: "127.0.0.1"
            - name: DB_PORT
              value: "5432"
          ports:
            - containerPort: 8080
```

*The last proxy argument is the instance connection name: `PROJECT:REGION:INSTANCE`.*

With **IAM database authentication** (the `cloudsql.iam_authentication` flag plus the proxy's `--auto-iam-authn`), the app logs in as its service account with no password at all.

---

## 5. Backups and Point in Time Recovery

Cloud SQL takes an automated backup every day inside your chosen window, and you can take on demand backups before risky changes.

**Point in time recovery** (PITR) is the feature Manav needed on result day. With it on, Cloud SQL keeps the transaction logs (write ahead logs in PostgreSQL, binary logs in MySQL) on top of the backups. You can then restore to any moment inside the retention window. The restore does not overwrite your instance; it creates a **new instance** as a clone at that moment.

```bash
gcloud sql backups create --instance=results-db --description="before results migration"
gcloud sql backups list --instance=results-db --limit=3 \
  --format="table(id,windowStartTime,type,status)"
```

```plaintext
ID             WINDOW_START_TIME              TYPE       STATUS
1764498612345  2026-11-30T10:30:12.345+00:00  ON_DEMAND  SUCCESSFUL
1764448200000  2026-11-29T20:30:00.000+00:00  AUTOMATED  SUCCESSFUL
1764361800000  2026-11-28T20:30:00.000+00:00  AUTOMATED  SUCCESSFUL
```

IDs and times in your project will differ. For a bad query at 11:40 AM IST, which is 06:10 UTC, you clone to one minute before.

```bash
gcloud sql instances clone results-db results-db-1139 \
  --point-in-time="2026-11-30T06:09:00Z"
```

*The point in time is always given in UTC, in RFC 3339 format.*

![Recovery flow in two rows. First row: at 11:40 a bad UPDATE changes 38,000 rows, shown in grey. Then pick a time, 11:39, just before. Then clone to that time, which creates a new instance and leaves the old one untouched, in yellow. Second row: verify the clone by counting and comparing rows. Then copy the good rows back, so results are fixed and no data is lost, shown in black.](../images/gcp-cloud-sql/1796026547049-379548694.png)

*PITR never rewrites the live database. It hands you a correct copy to repair from.*

---

## 6. Day Two Operations

These are the commands Manav uses every week.

```bash
gcloud sql instances describe results-db \
  --format="value(state,settings.availabilityType,settings.tier,gceZone,secondaryGceZone)"
gcloud sql instances patch results-db --database-flags=max_connections=400,log_min_duration_statement=500
gcloud sql instances failover results-db
```

```plaintext
RUNNABLE	REGIONAL	db-custom-2-8192	asia-south1-a	asia-south1-b
```

- **describe:** shows state, HA type, tier and both zones. After a failover, the two zones swap.
- **patch with database flags:** changes engine settings. Some flags need a restart, and setting `--database-flags` replaces the whole list, so always pass every flag you want to keep.
- **failover:** forces the standby to take over. Run it in a quiet hour once, so the team knows how the app behaves during the short disconnect.

Connection limits catch many teams. Each PostgreSQL connection uses memory, so large app pools can exhaust a small instance. Keep app pool sizes modest, and use a pooler such as PgBouncer when you run many pods.

---

## 7. Manav's Result Day, Replayed Properly

Three months after the move, a different developer ran almost the same bad `UPDATE`. This time the story was short.

1. **11:42:** an alert fires on a spike in updated rows. Manav notes the time of the bad query from the audit log: 11:40 IST.
2. **11:44:** Manav runs `gcloud sql instances clone` to 06:09 UTC, one minute before the mistake.
3. **11:56:** the clone is `RUNNABLE`. Manav connects through the proxy and checks the 38,000 affected rows.
4. **12:03:** a small script copies the correct scores from the clone back into the live table in batches.
5. **12:10:** support confirms scores look right. No submission made after 11:40 was lost.
6. **Next day:** the clone is deleted to stop paying for it, and the team adds a review step so ad hoc production writes need a second pair of eyes.

> 💡 **What changed**
> 
> The database engine was the same PostgreSQL. What changed was that the safety net was built in: continuous logs, a clone in minutes and a standby in another zone. Six hours of manual repair became under thirty minutes of calm work.

---

## 8. Common Myths

**✅ Pros**

- Reality: it is the same MySQL, PostgreSQL or SQL Server, so drivers, SQL and most extensions work as before.
- Reality: HA protects against zone failure, not against your own bad queries; you still need backups and PITR.
- Reality: private IP plus the Auth Proxy keeps the database off the internet entirely.
- Reality: you still own schema design, indexes, query tuning and connection limits.

**❌ Cons**

- Myth: Cloud SQL is a special Google database with its own query language.
- Myth: a regional HA instance means you never need to restore anything.
- Myth: every Cloud SQL instance is exposed to the public internet.
- Myth: managed means the database tunes itself and slow queries are Google's problem.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving PITR off to save storage | You can only restore to last night's backup | Turn on PITR for every production instance |
| Using public IP with 0.0.0.0/0 allowed | The database is open to scanners worldwide | Use private IP, or the Auth Proxy with no authorised networks |
| Choosing a zonal instance for production | One zone problem takes the app down | Set availability type to regional |
| Passing only one flag in a patch | Earlier database flags get wiped | Always pass the full list of flags |
| Never testing failover | The app hangs on stale connections in a real failover | Run a planned failover and fix reconnect logic |
| Deleting the instance to fix a mistake | Automated backups go with it unless retained | Keep deletion protection on and clone instead |

---

## 10. Interview Questions on This Topic

Cloud SQL questions often mix with security and disaster recovery.

| Question | What a strong answer includes |
|---|---|
| What is Cloud SQL? | Managed MySQL, PostgreSQL and SQL Server; Google handles patching, backups and failover |
| How does Cloud SQL HA work? | Primary and standby in two zones, synchronous replication, same IP after failover |
| Standby vs read replica? | Standby cannot serve reads and is for failover; replicas are async and serve reads |
| How do you undo a bad DELETE? | PITR clone to just before the query, verify, copy rows back |
| How should a GKE app connect? | Private IP, Auth Proxy sidecar or connector, Workload Identity, IAM auth |
| When would you not pick Cloud SQL? | Global writes or huge scale point to Spanner; heavy Postgres analytics may suit AlloyDB |

#### A weak answer and a strong one

> Cloud SQL is Google's database. It is managed so it is highly available and you do not need backups.

> Cloud SQL is managed MySQL, PostgreSQL or SQL Server. For production I use a regional instance so a standby in a second zone takes over, private IP with the Auth Proxy so nothing is public, and PITR because HA does not protect against bad queries. In one incident I cloned the instance to a minute before a broken UPDATE and copied 38,000 rows back in under half an hour.

The strong answer separates HA from backups, the point most weak answers miss.

---

## 11. Try This Today

You can practise in about 40 minutes with a new Google Cloud account's free trial credit. Delete everything at the end.

- **Create:** a small zonal PostgreSQL instance with `--tier=db-f1-micro --edition=ENTERPRISE` and PITR turned on.
- **Connect:** from Cloud Shell with `gcloud sql connect INSTANCE --user=postgres`, create a table and insert 100 rows.
- **Break it:** note the UTC time, then run `DELETE FROM` the table.
- **Recover:** clone the instance to one minute before the delete and check that all 100 rows are back.
- **Clean up:** delete both instances with `gcloud sql instances delete` so the credit is not used up.

---

## 12. Key Takeaways

- Cloud SQL runs MySQL, PostgreSQL and SQL Server for you, without OS access.
- Regional availability puts a synchronous standby in a second zone; it is for failover, not reads.
- PITR restores to any second in the retention window by cloning to a new instance.
- Use private IP, the Auth Proxy or a connector, and IAM auth instead of open public IPs.
- You still own queries, indexes, connection pools and failover testing.
- Next up is **Cloud Spanner**, which explains Google's globally distributed relational database for when one Cloud SQL primary is no longer enough.
