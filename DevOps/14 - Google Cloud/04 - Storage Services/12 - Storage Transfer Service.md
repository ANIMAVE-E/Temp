# Storage Transfer Service

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-storage-transfer-service

Imagine you are migrating a company off Amazon S3 onto Google Cloud Storage and the S3 bucket holds forty terabytes of images built up over eight years. Writing a script to copy that with a laptop and the AWS CLI would take days and would fail halfway through the moment your network hiccups.

Storage Transfer Service is built exactly for this problem. It is a fully managed service that moves data into or between Cloud Storage buckets from sources like Amazon S3 Azure Blob Storage other Cloud Storage buckets on premises file systems and any HTTP or HTTPS accessible URL list without you managing any transfer infrastructure yourself.

Once you understand that it runs as a scheduled or one time managed job rather than a real time streaming pipeline you can use it correctly for the batch style bulk data movement it was designed for from a one time migration to a recurring nightly sync.

![Storage Transfer Service moves data from many source types into Cloud Storage as a managed job](../images/gcp-storage-transfer-service/1786814883061-625141466.png)

*Storage Transfer Service moves data from many source types into Cloud Storage as a managed job*

## 1. Core Concepts

### What Is Storage Transfer Service

Storage Transfer Service is a managed data movement service for copying or syncing large amounts of data into Cloud Storage without you writing or hosting your own copy scripts. It handles retries parallelism and progress tracking under the hood.

### Transfer Jobs

A transfer job is the core resource you create describing a source a destination bucket and either a one time run or a repeating schedule. Each run of a job produces a transfer operation you can inspect for progress bytes copied and any errors encountered.

### Supported Source Types

Sources include Amazon S3 buckets Azure Blob Storage containers other Google Cloud Storage buckets a list of HTTP or HTTPS URLs and on premises file systems reached through a transfer agent you install locally. This range covers most real world migration and sync scenarios.

### Batch Not Streaming

Storage Transfer Service is built for bulk batch data movement not for real time event driven pipelines. If you need to react to individual file uploads as they happen a service like Eventarc combined with Cloud Functions is the right tool instead.

### Sync Versus One Time Copy

A job can run once for a single migration or on a repeating schedule that keeps the destination synchronized with the source going forward including options to delete destination objects that no longer exist at the source. This sync mode is what makes it suitable for ongoing hybrid cloud workflows not just one time moves.

### The On Premises Transfer Agent

For on premises sources you install a lightweight containerized agent inside your own network that reads local files and pushes them to Cloud Storage under the service's orchestration. Multiple agent instances can run together as an agent pool for higher throughput.

### Manifest File Transfers

Instead of listing an entire source you can point a job at a CSV manifest file naming exactly which objects to move. This is useful when you only need a curated subset of a very large bucket rather than everything in it.

### Event Driven Transfer Triggers

Storage Transfer Service jobs can also be triggered by a Pub/Sub notification from the source such as an S3 event notification which lets near real time style pipelines built on batch transfer primitives react faster than waiting for the next scheduled run.

### Transfer Appliance For Offline Migration

For datasets so large that network transfer would take weeks Google also offers Transfer Appliance which is a physical device you fill locally and ship back. Storage Transfer Service itself is the online network based path and is the right choice for the vast majority of migrations that do not need offline hardware.

| Concept | What It Means |
|---|---|
| Transfer job | the configured source destination and schedule |
| Transfer operation | one actual run of a job with its own progress |
| Agent pool | group of on prem agents working together |
| Sync mode | keep destination matching source over time |
| One time copy | single run migration style transfer |

## 2. How It Works

> 💡 **Life Of A Transfer Job**
> 
> Define a transfer job with a source a destination bucket and a scheduleStorage Transfer Service lists objects at the source and compares against the destinationIt copies new or changed objects in parallel using many workers behind the scenesProgress and any per object errors are recorded on the transfer operationOn a repeating schedule the job runs again automatically at the configured interval

### Parallel And Resumable By Default

The service automatically parallelizes object copies across many workers and resumes from where it left off if a run is interrupted rather than restarting the whole transfer from scratch. This is the main reason it beats a hand rolled script for anything beyond a small dataset.

### Filtering What Transfers

You can scope a job with include and exclude prefixes and filters on object modification time so a job only moves the subset of data you truly need rather than an entire bucket every single run.

### Checksums And Verification

Every copied object is verified against its checksum from the source so a silently corrupted copy during transfer is caught and retried rather than landing in the destination bucket unnoticed. This integrity check runs automatically with no configuration needed.

## 3. Architecture

![The on premises agent only needs outbound connectivity to reach Storage Transfer Service](../images/gcp-storage-transfer-service/1786814883545-490409063.png)

*The on premises agent only needs outbound connectivity to reach Storage Transfer Service*

### Agent Needs Only Outbound Access

The on premises agent initiates outbound connections to Google's servers and does not require any inbound firewall rule opened on your network. This makes it far simpler to deploy inside a locked down corporate network than a service expecting inbound traffic.

### Cloud To Cloud Transfer Path

For cloud to cloud transfers such as S3 to Cloud Storage the service reads directly from the source cloud provider's API using credentials you supply and writes directly into your destination bucket with no data passing through your own infrastructure at all.

### Scheduling Model

A recurring job's schedule is defined with a start date an optional end date and a repeat interval measured in days. This simple daily style cadence covers the common case of nightly or weekly sync jobs between environments.

### Destination Bucket Requirements

The destination bucket must already exist before a transfer job can write to it and the service account running the transfer needs write permission on that bucket. Storage Transfer Service never creates a destination bucket on your behalf.

### Azure Blob Storage Transfer Path

Transfers from Azure Blob Storage work the same way as S3 transfers with the service authenticating to Azure using credentials you supply and reading blob data directly into the destination Cloud Storage bucket over the network.

## 4. Key Features

- Managed parallel copying with automatic retries on transient failures
- Support for Amazon S3 Azure Blob on prem file systems and URL lists as sources
- Scheduled recurring sync jobs alongside one time migration jobs
- Object filtering by prefix and modification time
- Optional deletion of destination objects that no longer exist at the source
- Detailed per run logs and metrics for auditing transfer history

### POSIX File System Transfers

Beyond cloud sources the agent based path supports any POSIX compliant file system reachable from your network which covers traditional NAS and file server migrations in addition to cloud provider migrations.

### When To Use It Versus Alternatives

| Need | Best Choice |
|---|---|
| Bulk one time or scheduled bucket sync | Storage Transfer Service |
| React instantly to new object uploads | Eventarc plus Cloud Functions |
| Move data between BigQuery datasets | BigQuery Data Transfer Service |
| Copy a handful of files interactively | gsutil or gcloud storage cp |

### Metadata Preservation

Object metadata such as content type and custom key value pairs is preserved during a transfer wherever the source and destination systems both support it. This matters for workloads that depend on content type headers for correct browser rendering after a migration.

### Delete From Source After Transfer

A job can optionally delete objects from the source once they are safely copied which is useful for a true migration where you want the old location emptied out rather than left as a lingering duplicate copy costing money.

## 5. Hands-on / CLI

### Create A One Time Transfer Job From S3

```bash
gcloud transfer jobs create \
  s3://legacy-app-assets \
  gs://new-app-assets \
  --source-creds-file=aws-creds.json
```

### Create A Recurring Sync Job

```bash
gcloud transfer jobs create \
  s3://legacy-app-assets \
  gs://new-app-assets \
  --source-creds-file=aws-creds.json \
  --schedule-repeats-every=1d \
  --schedule-starts=2026-08-16
```

### Check Job And Operation Status

```bash
gcloud transfer jobs list

gcloud transfer operations list --job-names=transferJobs/123456789
```

### Install The On Prem Transfer Agent

```bash
gcloud transfer agents install \
  --pool=onprem-nas-pool \
  --creds-file=agent-creds.json
```

### Create A Job From Azure Blob Storage

```bash
gcloud transfer jobs create \
  https://legacyassets.blob.core.windows.net/media \
  gs://new-app-assets \
  --source-creds-file=azure-creds.json
```

### Set A Pub/Sub Notification Topic

```bash
gcloud transfer jobs update transferJobs/123456789 \
  --notification-pubsub-topic=projects/my-project/topics/transfer-done \
  --notification-event-types=SUCCESS,FAILED
```

### Pause Or Delete A Job

```bash
gcloud transfer jobs update transferJobs/123456789 --status=disabled

gcloud transfer jobs delete transferJobs/123456789
```

## 6. IAM & Security

### IAM Roles For Transfers

The roles/storagetransfer.admin and roles/storagetransfer.user roles control who can create and manage transfer jobs. The service also needs write access to the destination bucket which is granted through standard Cloud Storage IAM roles on that bucket.

### Source Credentials Handling

Credentials for external sources like an AWS access key are stored securely by the service and used only to read from that source during transfer runs. Treat these credentials with the same care as any long lived secret and rotate them on a schedule.

- Grant roles/storagetransfer.user only to the automation or team that truly needs to run transfers
- Use least privilege source credentials that can only read the specific bucket being migrated
- Rotate source cloud provider credentials on a regular schedule for long running sync jobs
- Review Cloud Audit Logs for transfer job creation and deletion events

### Cross Project Transfers

A transfer job can move data between a source and destination that live in different GCP projects as long as the transfer service's identity has the needed read and write roles in each project. This supports common patterns like consolidating data from many team projects into one central analytics project.

### VPC Service Controls For Transfers

Destination buckets protected by a VPC Service Controls perimeter can still receive transfers as long as the transfer job's identity is included in the perimeter's access level. This lets regulated organizations use Storage Transfer Service without weakening their data exfiltration protections.

## 7. Networking

### No VPN Required For Cloud To Cloud

Cloud to cloud transfers like S3 to Cloud Storage do not need a VPN or interconnect since both ends are reached over the public internet through each provider's storage API using authenticated requests.

### On Premises Network Requirements

The on prem agent needs outbound HTTPS access to Google's endpoints and needs to reach whatever local file system it is reading from. No special firewall opening is required beyond normal outbound internet access for the agent host.

### Regional Considerations

Transferring into a destination bucket located far from the source adds latency to each request though the service parallelizes enough that overall throughput usually still stays high. Where possible pick a destination region close to the source for the fastest large migrations.

### Private Google Access For The Agent

If the agent runs inside a VPC without a public IP Private Google Access lets it reach Google's API endpoints over Google's private network path instead of the public internet which is a common setup for security conscious enterprise deployments.

## 8. Scaling & Availability

### Scaling Agent Pools

For very large on premises datasets you can run multiple agent instances in the same pool to increase transfer throughput since the service distributes work across all healthy agents in that pool. Add more agent instances if a large migration is taking longer than your window allows.

### Automatic Retry Resilience

Individual object copy failures are retried automatically and a transient network blip does not fail the whole job the way a naive script might. Persistent per object failures are reported clearly in the operation's error summary for follow up.

### Realistic Throughput Expectations

Actual transfer throughput depends on the source system's own rate limits your destination bucket's write capacity and how many parallel workers the job can use. For a very large migration run a small pilot transfer first to measure real throughput before committing to a tight migration deadline.

### Handling Very Large Individual Objects

Objects in the hundreds of gigabytes or larger are automatically split into parallel chunk uploads at the destination so a single huge file does not become the bottleneck for an entire transfer job. This chunking is transparent and needs no special configuration.

## 9. Pricing & Cost Optimization

### How Transfers Are Billed

Storage Transfer Service itself charges no separate fee for cloud to cloud transfers though you still pay standard Cloud Storage storage costs at the destination and any egress fees the source cloud provider charges for data leaving their platform. On prem transfers may incur a per GB charge depending on volume.

### Minimizing Transfer Cost

The biggest cost lever is usually the source cloud provider's egress fee rather than anything Google charges so plan large migrations during any egress fee waiver windows a source provider might offer and use filters to avoid re-transferring data that has not changed.

### Managed Service Versus DIY Script Cost

| Approach | Hidden Cost Risk |
|---|---|
| Storage Transfer Service | predictable managed pricing plus destination storage |
| Custom copy script on a VM | VM uptime cost plus engineering time to handle retries and failures |

### Class A Operation Costs At The Destination

Every object written to the destination bucket counts as a Class A write operation under standard Cloud Storage pricing so a migration with millions of small files carries a meaningfully different cost profile than one with a smaller number of large files at the same total byte volume.

## 10. Monitoring & Troubleshooting

### Monitoring Transfer Operations

Each transfer operation reports bytes copied objects copied and objects that failed which you can view in the console or pull through the API for custom dashboards. Cloud Monitoring also exposes transfer metrics for alerting on failed runs.

- Alert on any transfer operation that completes with a nonzero error count
- Track total bytes transferred against expectations to catch a misconfigured filter early
- Monitor on prem agent health so a crashed agent does not silently stall a large migration
- Review per object error details when a sync job repeatedly fails on the same files

> **Common Beginner Mistake**
> 
> Teams sometimes expect a scheduled sync job to behave like real time replication and are surprised new files at the source take up to a day to appear at the destination. Storage Transfer Service sync intervals are measured in days not seconds.

### Common Error Types To Recognize

- Permission denied errors from missing IAM roles on the source or destination
- Object exceeds size limit errors for unsupported extremely large files on some source types
- Precondition failed errors when a destination object changed mid transfer
- Agent unreachable errors indicating a crashed or disconnected on prem agent

### Pub/Sub Notifications For Job Completion

You can configure a transfer job to publish a Pub/Sub message when a run completes which lets downstream automation kick off the next step of a pipeline such as triggering a BigQuery load job right after data lands rather than polling for completion.

## 11. Real-World Use Cases

Media companies migrating archives off Amazon S3 to Cloud Storage use Storage Transfer Service to move tens of terabytes of video assets without writing custom migration scripts.

Enterprises running hybrid data pipelines use scheduled sync jobs to keep an on premises NAS mirrored into Cloud Storage nightly for downstream BigQuery analysis.

Research institutions with datasets published as public HTTP URL lists use the URL list source type to pull large public datasets directly into a Cloud Storage bucket for processing.

Companies consolidating multiple Google Cloud Storage buckets after an internal reorganization use bucket to bucket transfer jobs to merge data with a single managed operation instead of ad hoc scripts.

Retailers migrating their product catalog imagery from an on premises data center to the cloud use the agent based path to move millions of product photos without building a custom uploader.

Analytics teams pulling public government or research datasets published as HTTP URL lists use Storage Transfer Service to land the raw files in Cloud Storage as the first stage of a data pipeline.

Backup and disaster recovery teams use scheduled bucket to bucket transfer jobs to keep a secondary copy of critical data mirrored into a different region for resilience.

Startups acquired by a larger company use Storage Transfer Service during integration to consolidate the acquired team's cloud storage into the parent company's Google Cloud organization.

Universities running large scale research computing use scheduled transfer jobs to move completed experiment output from lab storage into a shared Cloud Storage archive for long term retention.

Healthcare providers migrating imaging archives from legacy on premises storage use the agent based path with strict IAM scoping to move sensitive data while satisfying compliance review requirements.

## 12. Common Mistakes

Storage Transfer Service looks like a simple copy tool at first glance which leads teams to skip planning around cost and scheduling behavior that matters at real scale.

- Assuming sync jobs run in real time instead of on a daily style schedule
- Not accounting for the source cloud provider's egress fees before a large migration
- Forgetting to scope include and exclude filters and re-transferring unchanged data every run
- Running only one on prem agent for a dataset large enough to need a full agent pool
- Skipping a check of per object error details after a job reports partial success
- Granting overly broad transfer roles to automation that only needs a single job's access

Treat Storage Transfer Service as a deliberately configured migration and sync tool rather than a fire and forget copy button and most of these mistakes never happen.
