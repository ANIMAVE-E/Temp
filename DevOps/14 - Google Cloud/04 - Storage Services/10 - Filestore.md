# Filestore

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-filestore

Imagine you are running a video rendering farm where fifty Compute Engine VMs all need to read and write the same set of project files at once. A single Persistent Disk cannot help here since it can only attach to one VM in READ_WRITE mode at a time in the common case.

This is exactly the gap Filestore fills. It is a fully managed NFS file server that many VMs or GKE pods can mount at the same time over the network each seeing the same shared directory tree with the same files updated live as any client writes to it.

Once you understand that Filestore speaks the standard NFS protocol and simply shows up as a mounted directory rather than a raw block device you can decide when a shared file system beats a database or object storage for a given workload.

![Multiple VMs mount the same Filestore instance over NFS and see the same files](../images/gcp-filestore/1786813959391-485583130.png)

*Multiple VMs mount the same Filestore instance over NFS and see the same files*

## 1. Core Concepts

### What Is Filestore

Filestore is a managed network attached file storage service for Compute Engine and GKE. It exposes a file share over the NFSv3 or NFSv4 protocol that any number of clients can mount concurrently and it removes the operational burden of running your own NFS server on a VM.

### File Storage Versus Block And Object Storage

Persistent Disk gives one VM at a time a raw block device. Cloud Storage gives you objects addressed by key over HTTP. Filestore sits between the two by giving many clients at once a real POSIX compliant file system tree with directories permissions and file locking that behaves like a traditional network file share.

### Instances And Shares

A Filestore instance is the managed server resource you create and it contains one or more file shares which are the actual mountable directories. Basic tier instances support exactly one share while newer Enterprise tier instances support multiple shares on a single instance.

### Service Tiers

Filestore offers Basic HDD Basic SSD Zonal and Enterprise tiers. Basic HDD suits low performance archival style shares. Basic SSD suits general purpose workloads needing better throughput. Zonal and Enterprise tiers add higher performance and features like snapshots and multi zone availability for production critical shared storage.

### Capacity And Scaling

Each Filestore tier has a minimum and maximum capacity you provision upfront in gibibytes and performance generally scales with the capacity you provision similar to how Persistent Disk throughput scales with size. You resize by changing the capacity rather than by adding more instances for most tiers.

### NFS Protocol Basics

NFS lets a remote directory tree be mounted locally so applications interact with it using normal file system calls like open read write and close with no code changes needed. Filestore supports the same mount options and semantics that engineers already know from on premises NFS servers.

### Access Modes

Filestore shares support ReadWriteMany access where every mounted client can both read and write concurrently. This is the key property that lets it back workloads Persistent Disk cannot serve since Persistent Disk in the common case only allows one writer at a time.

### Encryption Basics

Filestore encrypts data at rest by default using Google managed keys with no setup required. Higher tiers also support Customer Managed Encryption Keys through Cloud KMS for teams with stricter key control requirements.

### Regional Versus Zonal Instances

Basic and older tiers place an instance in a single zone while Zonal and Enterprise tiers can place instances with a regional footprint spanning zones. Choosing regional placement is the main lever for surviving a zone outage without switching to a completely different storage service.

### Share Naming Conventions

Name shares after the workload and environment they serve such as render-farm-prod-data rather than a generic name like share1. Clear naming matters even more for Filestore than for disks since a share is often mounted by dozens of clients that all need to agree on the same mount path convention.

| Concept | What It Means |
|---|---|
| Instance | the managed Filestore server resource |
| Share | a mountable directory tree within an instance |
| Basic tier | single share fixed performance profile |
| Zonal Enterprise tier | higher performance multi share multi zone options |
| NFS | the network protocol clients use to mount and access files |

## 2. How It Works

> 💡 **Mounting And Using A Filestore Share**
> 
> Create a Filestore instance in a chosen zone or region with a tier and capacityNote the instance's IP address on your VPC networkOn each client VM install the NFS client packageMount the Filestore share at a local path using the instance IPApplications on every mounted VM now read and write the same underlying files

### Concurrent Access Semantics

NFS handles concurrent access from multiple clients using standard file locking so two clients writing to different files never conflict and writes to the same file are serialized by the protocol. This is what makes Filestore safe for shared workloads like a content management system with many web server front ends.

### Client Side Caching Behavior

NFS clients cache file attributes and data briefly to reduce network round trips which is great for performance but means a write from one client may take a moment to become visible on another client depending on mount options. Workloads needing strict immediate consistency across clients should tune mount options accordingly.

### Share Export Options

Each share can define export options that control which client IP ranges may mount it and whether they get read only or read write access at the NFS export level. This is a second layer of access control below the VPC firewall that many teams forget to configure deliberately.

### Mount Options Tuning

Options like rsize wsize and actimeo control read and write buffer sizes and how long attribute caching lasts. Increasing buffer sizes generally improves throughput for large sequential files while lowering actimeo trades some performance for faster visibility of changes made by other clients.

## 3. Architecture

![Filestore sits on your VPC network and is reachable by any client that can route to it](../images/gcp-filestore/1786813959906-195099635.png)

*Filestore sits on your VPC network and is reachable by any client that can route to it*

### Network Placement

A Filestore instance is provisioned into a specific VPC network and either a zone or a region depending on tier and gets a private IP address on that network. Any client that can route to that IP including GKE pods and VMs in peered VPCs can mount the share.

### High Availability In Higher Tiers

Zonal and Enterprise tier instances can be configured with standby capacity or multi zone replication so a single zone failure does not take down the file share. Basic tier instances are single zone only and do not offer this built in resilience.

### Backups And Snapshots

Filestore supports backups that capture the full state of a share to a durable backup resource you can restore into a new instance. Some tiers also support instant snapshots for fast point in time recovery without a full backup restore cycle.

### Data Path Versus Control Path

The control path handles instance creation resizing and configuration through the Filestore API while the data path is the raw NFS traffic between clients and the instance. Control path operations can take a few minutes while data path reads and writes happen at normal network speed once a share is mounted.

### VPC Service Controls

For organizations with strict data exfiltration requirements Filestore can sit inside a VPC Service Controls perimeter that limits which networks and identities can reach the management API. This does not replace VPC firewall rules for the NFS data path but adds a control plane layer of protection.

### Multiple Shares On Enterprise Tier

Enterprise tier instances can host several independent shares each with their own capacity carve out of the total instance capacity. This lets one instance serve multiple teams or environments with logical isolation instead of provisioning a separate instance for every use case.

## 4. Key Features

- Fully managed NFSv3 and NFSv4 file shares with no server to patch
- Concurrent mount support from many VMs and GKE pods at once
- Multiple performance tiers from archival HDD to high performance SSD
- Backups and snapshots for point in time recovery
- Native integration with GKE through the Filestore CSI driver
- IAM controlled instance management separate from POSIX file permissions

### GKE Integration

The Filestore CSI driver lets Kubernetes pods claim a Filestore backed PersistentVolume using the standard Kubernetes storage API. This is the common pattern for stateful workloads on GKE that need ReadWriteMany access which Persistent Disk backed volumes cannot provide.

### When To Choose Filestore

| Need | Best Choice |
|---|---|
| Single VM block device | Persistent Disk |
| Object storage for web assets or backups | Cloud Storage |
| Shared POSIX file system across many clients | Filestore |
| Extreme low latency scratch space on one VM | Local SSD |

### Quota And Limits

| Tier | Typical Min Max Capacity |
|---|---|
| Basic HDD | 1TB minimum up to 63.9TB |
| Basic SSD | 2.5TB minimum up to 63.9TB |
| Zonal | 1TB minimum with per instance scale up |
| Enterprise | 1TB minimum with multi share carve outs |

### Snapshot Details

A Filestore snapshot captures the share at a point in time and can be used to create a new share or restore data without waiting for a full backup restore cycle. Snapshots are billed based on the incremental data they retain similar to Persistent Disk snapshots.

## 5. Hands-on / CLI

### Create A Filestore Instance

```bash
gcloud filestore instances create render-shared-storage \
  --zone=asia-south1-a \
  --tier=BASIC_SSD \
  --file-share=name="data",capacity=2TB \
  --network=name="default"
```

### Get The Mount IP

```bash
gcloud filestore instances describe render-shared-storage \
  --zone=asia-south1-a \
  --format="value(networks[0].ipAddresses[0])"
```

### Mount The Share On A VM

```bash
sudo apt-get install -y nfs-common
sudo mkdir -p /mnt/render-data
sudo mount 10.0.0.5:/data /mnt/render-data
```

### List Instances And Check Usage

```bash
gcloud filestore instances list

df -h /mnt/render-data
```

### Resize Capacity

```bash
gcloud filestore instances update render-shared-storage \
  --zone=asia-south1-a \
  --file-share=name="data",capacity=4TB
```

### Create A Snapshot

```bash
gcloud filestore snapshots create render-data-snap-2026-08-15 \
  --instance=render-shared-storage \
  --zone=asia-south1-a \
  --file-share=data
```

### Restore A Share From Backup

```bash
gcloud filestore instances create render-shared-storage-restored \
  --zone=asia-south1-a \
  --tier=BASIC_SSD \
  --file-share=name="data",capacity=2TB,source-backup=render-data-backup-2026-08-14 \
  --network=name="default"
```

### Delete An Instance

```bash
gcloud filestore instances delete render-shared-storage \
  --zone=asia-south1-a --quiet
```

## 6. IAM & Security

### IAM Versus POSIX Permissions

IAM roles like roles/file.editor control who can create modify or delete a Filestore instance at the GCP project level. Once a share is mounted actual file and directory access is governed by standard POSIX permissions and ownership just like any Linux file system.

### Network Level Access Control

Filestore instances have no built in authentication for the NFS protocol itself so access control depends entirely on VPC firewall rules and which subnets can route to the instance IP. Treat the network boundary as the primary security control for a Filestore share.

- Restrict firewall rules so only the specific subnets that need the share can reach it
- Use root squash settings to prevent client root users from having root access on the share
- Enable Filestore backups on a schedule for any share holding important data
- Avoid exposing a Filestore instance to a shared VPC without reviewing which projects can route to it

### IAM Conditions For Filestore

IAM conditions let you grant Filestore roles that only apply to instances matching a resource name pattern or within a specific time window. This is useful for temporary elevated access such as a contractor who needs to manage one specific instance for a limited project.

### Audit Logging For Filestore

Cloud Audit Logs records every create update and delete call against a Filestore instance along with the calling identity. Route these logs into a sink so instance level changes are traceable even though file level access inside the share is not captured by Cloud Audit Logs.

## 7. Networking

### VPC And Peering Reach

A Filestore instance lives on one VPC network and is reachable from that network plus any network peered to it as long as routes and firewall rules allow the traffic. Cross region access works too though latency rises the further clients are from the instance.

### Private Services Access Requirement

Filestore uses Private Services Access to reserve an IP range inside your VPC for the managed service similar to how Cloud SQL private IP works. This must be configured on the VPC before you can create instances that use private connectivity.

### DNS For Filestore

Filestore instances are addressed by IP rather than a friendly hostname by default. Many teams register a private DNS record pointing at the instance IP so mount commands and fstab entries survive an instance recreation without editing every client.

### Cross Region Latency Considerations

Mounting a Filestore share from a VM in a different region than the instance works but every read and write pays the cross region round trip latency. Keep compute and Filestore in the same region whenever the workload is latency sensitive.

## 8. Scaling & Availability

### Resizing A Share

You can grow the capacity of most Filestore tiers without downtime by issuing an update command and performance generally improves as capacity grows since throughput scales with provisioned size. Shrinking capacity is more limited and tier dependent so plan growth headroom rather than over provisioning immediately.

### Throughput And IOPS Limits

Each tier publishes maximum read and write throughput numbers and these limits apply per instance regardless of how many clients are mounted. A render farm with many nodes hammering one Filestore instance can hit the instance ceiling well before any single client feels a slowdown.

### Vertical Scaling Versus Adding Instances

Filestore scales vertically by growing the capacity of a single instance rather than horizontally by adding more instances behind a load balancer. When one instance's throughput ceiling is not enough the usual pattern is to split workloads across multiple separate Filestore instances by team or use case.

### Enterprise Multi Zone Scaling

Enterprise tier instances can span multiple zones for higher availability which also spreads read load across zone local replicas for some access patterns. This makes Enterprise tier the right choice for production workloads that cannot tolerate a single zone outage taking down shared storage.

## 9. Pricing & Cost Optimization

### How Filestore Is Billed

Filestore bills per GiB of provisioned capacity per month based on the tier chosen regardless of how full the share really is which is similar to Persistent Disk billing. Backups are billed separately based on the data they hold.

### Picking The Right Tier For Cost

Basic HDD is meaningfully cheaper than SSD tiers so use it for archival or low throughput shares and reserve SSD Zonal or Enterprise tiers for workloads that truly need the higher performance since those tiers cost noticeably more per GiB.

### Basic HDD Versus Basic SSD Cost

| Tier | Relative Cost | When To Use |
|---|---|---|
| Basic HDD | lowest | archival cold shared data |
| Basic SSD | moderate | general purpose active workloads |
| Zonal | higher | production needing more IOPS |
| Enterprise | highest | multi share multi zone production |

### Backup Cost Tips

Backups are billed on the data they retain so clean up old backups on a lifecycle policy the same way you would with disk snapshots. A forgotten daily backup schedule with no retention limit will quietly grow the bill over months.

### Enterprise Tier Price Premium

Enterprise tier carries a real price premium over Basic and Zonal tiers in exchange for multi share support and multi zone availability. Only pick it when a workload truly needs those two capabilities rather than defaulting to the top tier for every share.

## 10. Monitoring & Troubleshooting

### Key Metrics To Watch

Cloud Monitoring exposes Filestore metrics for capacity used read and write throughput and server side latency. A share nearing its provisioned capacity or a latency metric trending upward under steady load are the two earliest signs of a problem.

- Alert when used capacity crosses eighty percent of provisioned capacity
- Watch NFS server latency metrics for signs of throughput saturation
- Check client side mount logs for stale file handle errors after instance maintenance
- Verify backup jobs complete successfully on their configured schedule

> **Common Beginner Mistake**
> 
> Teams sometimes assume Filestore automatically load balances across many clients like a CDN would. In reality every client shares the same fixed instance throughput ceiling so a busy fleet can throttle each other even though nothing looks broken.

### Log Based Alerts For Instance Changes

Create a log based metric on Filestore instance update and delete events from Cloud Audit Logs and alert on it so a production share is never resized or deleted without the team noticing immediately. This catches both mistakes and unauthorized changes quickly.

### Automating Capacity Alerts

Set up a Cloud Monitoring alerting policy tied to used capacity so the team gets paged well before a share fills up rather than discovering it when application writes start failing. Pair this with a documented runbook for how to resize capacity quickly.

## 11. Real-World Use Cases

Media and animation studios use Filestore as shared scratch storage for render farms where hundreds of worker nodes read and write the same project assets during a render job.

Life sciences companies running genomics pipelines on Compute Engine use Filestore to share large reference datasets across many parallel analysis jobs without duplicating the data per node.

SaaS platforms running legacy applications originally built for an on premises NFS server migrate to GCP by pointing the same application at a Filestore share with minimal code change.

Machine learning teams use Filestore to serve training datasets to many GPU VMs at once during distributed model training runs.

Financial services firms running shared analyst workstation environments use Filestore backed home directories so any analyst can log into any workstation and see the same files.

## 12. Common Mistakes

Filestore looks like just another disk at first glance which leads teams to apply block storage assumptions that do not hold for a shared network file system.

- Choosing Basic HDD for a performance sensitive shared workload
- Forgetting that NFS access depends on network reachability not IAM alone
- Not sizing capacity with headroom since throughput scales with provisioned size
- Assuming instant consistency across clients without checking mount cache settings
- Skipping backup configuration for a share holding really important data
- Overloading one instance with far more clients than its throughput ceiling supports

Treat Filestore capacity and tier choice as a real performance decision tied to expected concurrent client load rather than a default pick and most of these mistakes go away.
