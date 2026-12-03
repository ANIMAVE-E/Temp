# High Availability Configuration

*Google Cloud › Database Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-high-availability-configuration

Imagine a single hardware fault takes down the zone hosting your primary production database at three in the afternoon on a normal Tuesday. Without a high availability configuration in place your application goes fully offline until someone manually spins up a replacement and points traffic at it.

High availability configuration is what turns that scenario from a customer facing outage into a brief automatic failover most users never notice. Every major GCP database service offers a managed way to keep a standby ready and switch to it automatically the moment the primary becomes unhealthy.

Once you understand the shared pattern behind these features across Cloud SQL AlloyDB and Spanner you can make deliberate choices about which workloads truly need this protection and configure it correctly rather than guessing at defaults.

```mermaid
graph LR
  APP[Application] --> ENDPOINT[Stable Connection Endpoint]
  ENDPOINT --> PRIMARY[Primary Zone A]
  PRIMARY -.automatic failover.-> STANDBY[Standby Zone B]
  ENDPOINT -.repoints on failure.-> STANDBY
```

*A stable endpoint repoints automatically from a failed primary to its standby*

## 1. Core Concepts

### What High Availability Configuration Means

High availability configuration means running your database with a standby copy ready to take over automatically the moment the active instance fails so an infrastructure failure becomes a brief interruption rather than a full outage requiring manual recovery.

### Zonal Versus Regional High Availability

Zonal high availability protects against a single zone failure by keeping a standby in a different zone within the same region. Regional or multi region high availability goes further protecting against a full region failure at the cost of higher latency and cost.

### RPO And RTO Basics

Recovery point objective describes how much data you can afford to lose measured in time while recovery time objective describes how long you can tolerate being down. High availability configuration is chosen specifically to hit target numbers for both.

### Health Checks And Failover Triggers

The managed service continuously health checks the active instance and triggers a failover automatically once it detects a sustained failure rather than a brief transient blip which avoids unnecessary failovers from momentary hiccups.

### Multi Region HA Tradeoffs

Going from zonal to regional and then to multi region high availability buys progressively stronger protection against larger failure domains at the cost of progressively more write latency and infrastructure spend so match the tier to a real business requirement.

### Application Side Retry Logic

Even with automatic failover an application should implement connection retry logic with backoff since the brief window during promotion will surface as connection errors that a well written client handles gracefully rather than surfacing directly to the end user.

### High Availability Versus Disaster Recovery

High availability handles a component failure automatically within minutes while disaster recovery covers a larger scale event like a full region loss and often involves a documented manual or semi automated recovery process rather than a fully automatic one.

| Concept | What It Means |
|---|---|
| Standby | the ready to promote backup copy |
| Zonal HA | protects against a single zone failure |
| Regional HA | protects against a full region failure |
| RPO | how much data loss is acceptable |
| RTO | how much downtime is acceptable |

## 2. How It Works

> 💡 **Life Of An Automatic Failover**
> 
> The primary instance stops responding to health checksThe managed control plane confirms the failure is real not transientThe standby is promoted to become the new active instanceThe stable connection endpoint repoints to the newly promoted instanceApplication connections reconnect and traffic resumes with minimal manual work

### Synchronous Replication For HA

Unlike read replicas which usually replicate asynchronously an HA standby typically uses synchronous replication so a write is only acknowledged once the standby also has it which guarantees zero data loss on a clean failover.

### Connection String Stability

The stable connection name or IP your application uses does not change during a failover which is what makes the whole process largely invisible to application code as long as your client handles a brief reconnect gracefully.

### Avoiding Split Brain Scenarios

A split brain scenario happens when both the old primary and the newly promoted standby think they are the active instance simultaneously. Managed HA implementations specifically design their promotion protocol to prevent this dangerous double write scenario.

## 3. Architecture

```mermaid
graph TB
  subgraph ZoneA[Zone A]
    PRIMARY[Active Instance]
  end
  subgraph ZoneB[Zone B]
    STANDBY[Standby Instance]
  end
  PRIMARY -->|synchronous replication| STANDBY
  DNSNAME[Stable Endpoint] --> PRIMARY
  DNSNAME -.failover.-> STANDBY
```

*The standby sits in a separate zone receiving synchronous updates ready for immediate promotion*

### Witness And Quorum Concepts

Some services use a lightweight witness participant purely to help decide which side should become primary during a split brain risk scenario without that witness holding a full copy of the data itself.

### How HA Differs Across Services

Cloud SQL calls this Standard tier or regional availability type. AlloyDB uses an automatic standby within its cluster. Spanner achieves availability inherently through its multi replica Paxos design rather than a distinct HA toggle you configure separately.

### Reads During A Failover Window

During the brief window while a failover completes reads and writes both fail until the new active instance is ready which is typically a matter of seconds to under a minute depending on the specific service and configuration.

### The Control Plane's Role

The managed control plane orchestrates the entire failover sequence including health check evaluation promotion and endpoint repointing which is precisely the operational burden a self managed database setup would otherwise put entirely on your own team.

### Promotion Mechanics

Promotion updates internal routing metadata to mark the standby as the new primary rather than physically moving any data since the standby already holds a synchronously replicated copy which is why promotion completes so quickly.

## 4. Key Features

- Automatic detection and promotion with no manual intervention required
- Synchronous replication guaranteeing zero data loss on a clean failover
- Stable connection endpoints that repoint automatically
- Zonal and regional configuration options across supported services
- Health check tuning to balance failover speed against false positive risk
- Built in integration with each service's own monitoring and alerting

### Planned Versus Unplanned Failover

Beyond automatic failover during a real failure most services let you trigger a manual planned failover which is useful for testing your failover readiness or for deliberately moving the active role during planned maintenance.

| Service | HA Mechanism |
|---|---|
| Cloud SQL | regional availability type with automatic failover |
| AlloyDB | automatic standby with fast recovery |
| Spanner | inherent multi replica availability |
| Bigtable | multi cluster replication for availability |

### Maintenance Behavior With HA Enabled

An HA configured instance can apply routine maintenance to the standby first then failover and patch the former primary which lets Google apply required updates with far less visible disruption than patching a single non HA instance directly.

### SLA Guarantees

Google publishes specific uptime service level agreements for HA configured instances that are meaningfully higher than the SLA for a single zone non HA instance which gives you a concrete contractual number to weigh against the added cost.

## 5. Hands-on / CLI

### Enable HA On Cloud SQL

```bash
gcloud sql instances patch orders-db \
  --availability-type=REGIONAL
```

### Trigger A Manual Failover

```bash
gcloud sql instances failover orders-db
```

### Check HA Status

```bash
gcloud sql instances describe orders-db \
  --format='value(availabilityType,state)'
```

### Confirm AlloyDB Automatic Standby

```bash
gcloud alloydb instances describe orders-primary \
  --cluster=orders-cluster \
  --region=asia-south1 \
  --format='value(availabilityType)'
```

### Check Spanner Instance Configuration

```bash
gcloud spanner instances describe ledger-instance \
  --format='value(config)'
```

### Check The Last Failover Timestamp

```bash
gcloud logging read 'resource.type="cloudsql_database" AND protoPayload.methodName="cloudsql.instances.failover"' \
  --limit=5
```

### Simulate A Failover Test

```bash
gcloud sql instances failover orders-db-staging
gcloud sql instances describe orders-db-staging --format='value(state)'
```

## 6. IAM & Security

### IAM For HA Configuration Changes

Enabling or disabling high availability and triggering a manual failover both require the same admin level roles used for other instance configuration changes so scope these permissions to a small trusted group in production.

### Standby Security Parity

A standby instance must have identical security configuration to the primary since it can become the active instance at any moment which means encryption network rules and IAM policy all need to match exactly rather than being an afterthought.

- Restrict manual failover triggering permissions to a small trusted group
- Verify standby security configuration matches the primary exactly
- Enable Customer Managed Encryption Keys consistently across primary and standby
- Review Cloud Audit Logs for every HA configuration change and failover event

### Auditing Failover Events

Route failover event logs into a dedicated log sink so you have a durable independent record of exactly when every failover happened which supports both incident postmortems and periodic reliability reviews.

### Change Approval For HA Settings

Disabling high availability on a production database is a meaningfully risky change so route it through the same change approval process you would use for any other significant production infrastructure decision rather than a routine self service toggle.

## 7. Networking

### Network Path During Failover

The standby lives on the same VPC and private connectivity setup as the primary so a failover does not require any application side network reconfiguration beyond the automatic endpoint repoint the service handles for you.

### Cross Region HA Latency Tradeoff

Regional or multi region high availability configurations add write latency proportional to the distance between zones or regions since a write must reach the standby before committing so weigh this against how much protection a given workload truly needs.

### VPN And Interconnect Interaction

On premises clients reaching a database over Cloud VPN or Interconnect experience the same automatic endpoint repoint during a failover as cloud native clients so no separate hybrid specific reconfiguration is needed during a recovery event.

### Cross Zone Latency Is Usually Negligible

Zonal high availability within a single region typically adds only single digit millisecond latency since zones in the same region are connected by extremely fast low latency links which makes zonal HA an easy default for most production workloads.

## 8. Scaling & Availability

### HA Does Not Scale Throughput

A standby instance sits idle serving no traffic under normal conditions so enabling high availability does not add read or write capacity the way a read replica would. These are two entirely different tools solving different problems.

### Testing Failover Readiness

Regularly triggering a manual planned failover in a non production environment verifies your application handles a brief reconnect correctly before you ever need to rely on it during a real unplanned incident.

### HA Cost Versus The Cost Of Downtime

Estimate the real business cost per minute of downtime for a given workload and compare it against the incremental cost of enabling HA. For most customer facing production systems this comparison makes the decision to enable HA an easy one.

### Combining HA With Read Replicas

A common production topology runs one HA standby purely for failover plus separate read replicas purely for read scaling since these solve different problems and combining them gives you both resilience and throughput without either compromising the other.

## 9. Pricing & Cost Optimization

### How High Availability Is Billed

Enabling high availability roughly doubles compute cost for the affected instance since you are running and paying for a full standby continuously even though it serves no traffic under normal conditions.

### Deciding What Truly Needs HA

Not every database needs high availability enabled. A production database backing customer facing transactions almost always needs it while an internal reporting database or a development environment usually does not justify the added cost.

### When Disabling HA Makes Sense

Development and staging environments testing tools and short lived experimental databases rarely need HA since their downtime cost is low and the doubled compute cost is better spent elsewhere across dozens of such environments.

### Comparing HA Tiers By Cost And Protection

| Tier | Relative Cost | Protects Against |
|---|---|---|
| No HA | lowest cost | nothing extra beyond backups |
| Zonal HA | roughly double compute cost | single zone failure |
| Multi region HA | highest cost | full region failure |

## 10. Monitoring & Troubleshooting

### Monitoring HA Health

Cloud Monitoring exposes replication lag to the standby and recent failover events for every HA configured instance. A growing lag to the standby is a warning sign that a future failover might lose more data or take longer than expected.

- Alert on any unplanned failover event immediately regardless of time of day
- Watch replication lag to the standby to catch a degraded HA configuration early
- Test manual failover in staging on a regular schedule to keep the process trustworthy
- Document exactly what application behavior to expect during a failover in your runbook

> **Common Beginner Mistake**
> 
> Teams sometimes enable high availability and assume it also solves read scaling or backup needs. HA solely protects against infrastructure failure and does neither of those other two things which still need their own separate configuration.

### Avoiding Alert Fatigue From Transient Events

Tune your alerting to distinguish a real failover from routine planned maintenance activity so on call engineers do not become desensitized to failover alerts from expected events and miss a truly unplanned one buried in the noise.

### Tracking Failover Time Trends

Log the duration of every real and test failover over time to spot a trend where failovers are getting slower which could indicate a growing dataset size or a configuration drift worth investigating before it becomes a real incident concern.

## 11. Real-World Use Cases

Financial platforms enable regional high availability on their core ledger database since even a brief unplanned outage carries direct financial and regulatory consequences.

E-commerce platforms enable HA on their order processing database ahead of major sale events when traffic and infrastructure risk are both elevated simultaneously.

Healthcare platforms configure high availability on patient record systems to meet uptime requirements tied to clinical operations that cannot tolerate extended downtime.

SaaS companies selectively enable HA only on their production database tier while leaving staging and development instances without it to control overall infrastructure cost.

Airlines running reservation systems configure regional high availability since a database outage directly stops ticket sales and check in operations across their entire network.

Gaming platforms hosting always online multiplayer titles configure HA on player state databases since even a short outage disconnects every active player session simultaneously.

Telecommunications providers configure high availability on subscriber management databases since an outage there can cascade into billing and service provisioning failures across their entire customer base.

Retail point of sale platforms configure zonal high availability during peak shopping seasons when a checkout database outage translates directly into lost in store and online sales.

## 12. Common Mistakes

High availability configuration is simple to enable which sometimes leads teams to treat it as a complete resilience strategy rather than one piece of a broader plan.

- Enabling HA everywhere regardless of whether a workload truly needs it
- Assuming HA also provides read scaling or backup protection
- Never testing a manual failover until a real incident forces the first one
- Forgetting that standby configuration must match the primary's security settings exactly
- Not accounting for the added write latency multi region HA introduces
- Treating HA as a substitute for a real disaster recovery plan covering a full region loss

Configure high availability deliberately for the workloads that truly need it and pair it with tested backups and a real recovery plan for the failure modes it does not cover.
