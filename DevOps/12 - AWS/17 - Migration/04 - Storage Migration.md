# Storage Migration

*AWS › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-storage-migration

Arnav was a DevOps engineer at an online learning company in Chennai. Ten years of recorded lectures, course PDFs and practice files lived on an old NAS in the server room, shared over NFS to the video servers and over SMB to the content team. The NAS held 180 TB of real data. Its support contract ended in 8 weeks, and the renewal quote was ₹38 lakh.

The CTO wanted everything in AWS instead. An intern had already tried the simple way: one Linux VM running `aws s3 sync` against the NFS share. It crawled along at about 140 Mbps, and after two days the progress numbers said the copy would finish in roughly 4 months. Meanwhile teachers kept uploading new lectures, so the copy was already out of date. Arnav had 8 weeks, a 1 Gbps office link that 200 staff also used, and no idea yet whether this was even possible over the network.

![Map of this topic. A black header node, Storage Migration, points to six parts in a dashed box. Bandwidth math: days before tools. S3, EFS or FSx: picking the target. How DataSync works: agent, locations, tasks. Arnav's 180 TB: final sync and switch. A real DataSync task: filters, limits, schedule. And interview questions: what they really ask.](../images/aws-storage-migration/1796024134411-314945484.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Storage Migration Means

> 💡 **In one line**
> 
> Storage migration is moving files and objects from on premises storage or another cloud into AWS storage such as Amazon S3, Amazon EFS or Amazon FSx, keeping them in sync while people still use the old system, and then switching over with a short final copy.

The previous two topics moved servers and databases. Storage is different again. There is no binlog or block replication to lean on. There are millions of files, some huge, many tiny, with permissions and timestamps that matter. Two decisions shape everything: **where the data should land**, and **how it travels**, over the network or physically.

For network transfers the main AWS tool is **AWS DataSync**. It copies between NFS shares, SMB shares, HDFS, other object stores and AWS storage, checks data integrity, and runs as a repeatable task that only copies what changed.

---

## 2. Do the Bandwidth Math First

Before choosing any tool, Arnav worked out how long the data would take to move at all. A link rarely gives you its full rated speed for days on end, so the script assumes 80% use.

```python
def transfer_days(terabytes, link_mbps, utilisation=0.8):
    bits = terabytes * 1e12 * 8
    seconds = bits / (link_mbps * 1e6 * utilisation)
    return seconds / 86400


for tb, mbps in [(180, 1000), (180, 500), (6, 500), (180, 10000)]:
    print(f"{tb:>4} TB over {mbps:>5} Mbps: {transfer_days(tb, mbps):6.1f} days")
```

*transfer_days.py: data size times 8 gives bits, divided by usable bits per second.*

```plaintext
 180 TB over  1000 Mbps:   20.8 days
 180 TB over   500 Mbps:   41.7 days
   6 TB over   500 Mbps:    1.4 days
 180 TB over 10000 Mbps:    2.1 days
```

This is the real output of the script. About 21 days at full speed, or 42 days if the copy only gets half the link. Both fit in 8 weeks, so the network was an option. The intern's single stream at 140 Mbps would have needed about 119 days, which explains the 4 month estimate.

> 💡 **The rule of thumb**
> 
> If the math says weeks and you have months, copy over the network. If it says months or years, you need a faster link such as AWS Direct Connect or an offline transfer. The tool can only use the bandwidth you have.

---

## 3. How AWS DataSync Works

![DataSync architecture in two rows. Top row from left: the on site NAS with an NFS or SMB share, then the DataSync agent, a VM in your data centre, highlighted in yellow, then the DataSync service reached over TLS on port 443. Bottom row: the service writes to Amazon S3, objects with a storage class, and to EFS or FSx, shared file systems, both shown in black.](../images/aws-storage-migration/1796024135491-901490904.png)

*The agent reads your share locally and sends data to AWS, which writes it to the storage you chose.*

- **Agent:** a VM you deploy next to the source storage, on VMware ESXi, KVM or Hyper V, or as an EC2 instance for cloud sources. You activate it once, and it talks to AWS outbound on port 443.
- **Locations:** the source and the destination, such as an NFS export, an SMB share, an S3 bucket with a storage class, an EFS file system or an FSx file system.
- **Task:** which source goes to which destination, with options like verification, bandwidth limit, filters and a schedule.
- **Task execution:** one run of the task. The first run copies everything; later runs copy only new and changed files.

DataSync runs many parallel streams and handles retries, checksums and metadata such as timestamps and permissions. That is why it is much faster than one `aws s3 sync` process on one VM. DataSync charges per GB copied, so 180 TB is a real cost, but it was far smaller than the ₹38 lakh renewal.

---

## 4. Setting Up a Real DataSync Task

After deploying and activating the agent, Arnav created the two locations and the task from the CLI.

```bash
aws datasync create-location-nfs \
  --server-hostname 10.10.5.20 \
  --subdirectory /export/lectures \
  --on-prem-config AgentArns=arn:aws:datasync:ap-south-1:111122223333:agent/agent-0b1c2d3e4f5a6b7c8

aws datasync create-location-s3 \
  --s3-bucket-arn arn:aws:s3:::lectures-archive-prod \
  --subdirectory /lectures \
  --s3-storage-class INTELLIGENT_TIERING \
  --s3-config BucketAccessRoleArn=arn:aws:iam::111122223333:role/DataSyncS3Access
```

*The source is the NFS export read through the agent. The destination is a prefix in S3, written with an IAM role DataSync assumes.*

```bash
aws datasync create-task \
  --name nas-to-s3-lectures \
  --source-location-arn "$NAS_LOC" \
  --destination-location-arn "$S3_LOC" \
  --options VerifyMode=ONLY_FILES_TRANSFERRED,TransferMode=CHANGED,OverwriteMode=ALWAYS,PreserveDeletedFiles=PRESERVE,BytesPerSecond=62500000 \
  --excludes FilterType=SIMPLE_PATTERN,Value='*/.snapshot|*/tmp' \
  --schedule ScheduleExpression="cron(0 20 * * ? *)"
```

- **VerifyMode=ONLY_FILES_TRANSFERRED:** checksums every file copied in that run. POINT_IN_TIME_CONSISTENT checks the whole destination, which is slower but useful for the final run.
- **TransferMode=CHANGED:** only copies files that are new or different, which makes repeat runs fast.
- **BytesPerSecond=62500000:** caps the task at 500 Mbps, since 62,500,000 bytes times 8 is 500 million bits per second.
- **Excludes:** skip the NAS's hidden `.snapshot` folders and temp files. Without this, snapshot copies can multiply your data.
- **Schedule:** cron in UTC. 20:00 UTC is 1:30 AM in India, after the content team goes home.

You can raise the limit on a running copy over the weekend, then check progress.

```bash
aws datasync update-task-execution --task-execution-arn "$EXEC_ARN" --options BytesPerSecond=-1
aws datasync describe-task-execution --task-execution-arn "$EXEC_ARN"
```

*-1 removes the bandwidth limit for this execution.*

```plaintext
{
    "TaskExecutionArn": "arn:aws:datasync:ap-south-1:111122223333:task/task-0a1b2c3d4e5f67890/execution/exec-0f1e2d3c4b5a69788",
    "Status": "TRANSFERRING",
    "EstimatedFilesToTransfer": 1843220,
    "EstimatedBytesToTransfer": 180112469120000,
    "FilesTransferred": 612408,
    "BytesTransferred": 60037489706666,
    "BytesWritten": 60037489706666
}
```

That trimmed output came on day 9 of Arnav's first run: about a third of the bytes and files done, which matched the plan. Your counts will differ.

---

## 5. Picking the Target: S3, EFS or FSx

The right target depends on how applications read the data after the move, not on where it sat before.

| Target | How apps use it | Good fit |
|---|---|---|
| Amazon S3 | Objects over HTTPS and the S3 API | Videos, PDFs, backups, data lakes, anything served through CloudFront |
| Amazon EFS | NFS mount for Linux, shared by many EC2 or EKS clients | Apps that need a real shared file system |
| FSx for Windows File Server | SMB shares with Active Directory permissions | Windows file shares used by staff |
| FSx for NetApp ONTAP | NFS and SMB with NetApp features like SnapMirror | Teams already running NetApp on premises |
| FSx for Lustre | Very fast parallel file system | HPC, media rendering, machine learning training |

Arnav split the data: lecture videos and PDFs went to S3, because students already streamed them through a CDN. The content team's 6 TB SMB share went to FSx for Windows File Server, so their Windows permissions and mapped drives kept working.

---

## 6. Other Ways to Move Data

| Option | When it fits | Limits |
|---|---|---|
| aws s3 sync | A few TB, a one time copy, or quick scripts | Single machine, no built in scheduling or verification report |
| AWS DataSync | TB to PB online, repeated syncs, NFS, SMB, HDFS, other clouds | Per GB charge, needs an agent for on site sources |
| S3 File Gateway (Storage Gateway) | Keep a local NFS or SMB mount while data lands in S3 | A hybrid setup, not a one time move |
| AWS Transfer Family | Partners send files over SFTP, FTPS or AS2 into S3 or EFS | Built for ongoing exchange, not bulk migration |
| AWS Direct Connect | When the math says the internet link is too slow | Takes weeks to provision |
| Offline transfer | When even a fast link would take months | Check current options in your account |

> **Note**
> 
> AWS has been retiring its Snow devices. Snowmobile and Snowcone are gone, and Snowball Edge is limited to existing customers. For a truly offline move today, check what your account can order, look at AWS Data Transfer Terminal locations, or ask an AWS partner.

---

## 7. Arnav's Cutover, Done Properly

![Cutover flow in two rows. Top row: the initial full copy runs for weeks, then a nightly incremental copies only changed files, highlighted in yellow, then writes are frozen and the share made read only. Bottom row: a final sync copies and verifies, highlighted in yellow, then the apps are switched to S3 and FSx, shown in black.](../images/aws-storage-migration/1796024136490-40839163.png)

*The long copy happens while people keep working. The freeze only covers the last night's changes.*

1. **Plan:** ran the bandwidth math, found the hidden `.snapshot` folders and excluded them.
2. **Deploy:** installed the DataSync agent as a VM next to the NAS and activated it in ap-south-1.
3. **Copy:** started the task with a 500 Mbps cap on weekdays and no cap at weekends. The first full run took 26 days.
4. **Keep in sync:** the 1:30 AM schedule copied each day's new lectures, usually in under 40 minutes.
5. **Freeze:** on a Saturday evening, made the NFS and SMB shares read only and ran a final execution with POINT_IN_TIME_CONSISTENT verification.
6. **Switch:** pointed the video servers and the CDN at S3, mapped staff drives to FSx, and kept the NAS read only for two weeks.

The shares were read only for 55 minutes on a Saturday night. Nobody filed a ticket. The NAS was switched off before the contract ended, and the ₹38 lakh renewal was never paid.

---

## 8. Common Myths

**✅ Pros**

- Reality: a little arithmetic tells you whether the network can do it before you try.
- Reality: parallel transfer tools use far more of a link than one copy command.
- Reality: incremental syncs keep the copy fresh, so the final freeze is short.
- Reality: S3 is not a file system; apps needing file locks want EFS or FSx.

**❌ Cons**

- Myth: you only find out how long a copy takes by starting it.
- Myth: aws s3 sync on one VM is as fast as any migration tool.
- Myth: you must stop users for the whole copy so files do not change.
- Myth: every file share should simply become an S3 bucket.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping the bandwidth math | Weeks lost on a copy that can never finish in time | Calculate days first, then pick the method |
| Copying NAS snapshot folders | Data size and cost multiply | Exclude .snapshot and similar folders |
| No bandwidth limit in office hours | Video calls and VPN crawl for 200 staff | Cap the task by day, lift the cap at night |
| One big copy, no final sync | Files changed during the copy are stale or missing | Run incrementals, freeze, then a verified final sync |
| Tiny files straight into archive classes | Per object overheads and slow restores | Use Standard or Intelligent Tiering, archive later with lifecycle rules |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you move 200 TB from a NAS to AWS? | Bandwidth math, DataSync with an agent, throttling, incrementals, final sync |
| Online or offline transfer? | Compare transfer days with the deadline; Direct Connect or offline when the link is too slow |
| S3, EFS or FSx? | How apps read data: objects, Linux NFS, Windows SMB, NetApp, HPC |
| How do you keep downtime low? | Copy while live, nightly changed only runs, short read only freeze |
| How do you know nothing was lost? | DataSync verification, file counts, sample checks by app owners |

#### A weak answer and a strong one

> I would use aws s3 sync or DataSync to copy the files to S3.

> First I do the math: 180 TB over a 1 Gbps link at 80% is about 21 days. If that fits, I deploy a DataSync agent next to the NAS, exclude snapshot folders, cap bandwidth in office hours and schedule nightly changed only runs. At cutover I make the share read only, run a final verified sync and switch apps to S3, EFS or FSx depending on how they read data. Our last move had a 55 minute freeze.

---

## 11. Try This Today

This takes about 30 minutes and stays inside the S3 free tier if you use a few hundred MB.

- **Do the math:** run `transfer_days.py` with your own office link speed and a made up data size, and note the answer.
- **Make test data:** create a `lectures` folder with a few subfolders, some files, and a `.tmp` file.
- **Dry run:** `aws s3 sync ./lectures s3://my-migration-lab-2026/lectures --exclude "*.tmp" --storage-class INTELLIGENT_TIERING --dryrun`, using your own bucket name.
- **Copy and repeat:** run it without `--dryrun`, change one file, run it again and see that only that file is uploaded.
- **Clean up:** delete the objects and the bucket.

---

## 12. Key Takeaways

- Storage migration starts with bandwidth math; it tells you online or offline before any tool does.
- AWS DataSync uses an agent, locations and tasks to copy in parallel with verification and changed only runs.
- Choose the target by how apps read data: S3 for objects, EFS for Linux shares, FSx for Windows, NetApp or HPC.
- Exclude snapshot folders, cap bandwidth in office hours and schedule nightly incrementals.
- Cut over with a short read only freeze and a final verified sync.
- Next up is **Lift and Shift**, which looks at when moving workloads to AWS unchanged is the right call and what to fix after the move.
