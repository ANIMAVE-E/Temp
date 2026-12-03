# Storage Gateway

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-storage-gateway

Aarav ran infrastructure for a hospital group in Ahmedabad with 6 hospitals. Every CT scan, MRI and X ray landed on a PACS imaging server, and the PACS software saved those scans to an NFS share on a 40 TB NAS. The NAS was 92% full and growing by about 1.5 TB a month. The vendor's quote for a bigger one was ₹22 lakh.

Backups were worse. Every night the backup software wrote to LTO tapes, and every Friday someone drove the tapes to a vault across the city. When a doctor asked for a patient's scan from two years earlier, finding and restoring the right tape took 3 days. Aarav wanted the data in Amazon S3, but the PACS vendor was firm: the software only writes to an NFS path, and rewriting it for S3 was not on their roadmap.

![Map of this topic. A black header node, Storage Gateway, points to six parts in a dashed box. Hybrid storage idea: local mount, data in AWS. Activate and share: CLI, cache and NFS mount. Three gateway types: file, volume and tape. Aarav's hospitals: full NAS and slow restores. How the cache works: write locally, upload later. And interview questions: what they really ask.](../images/aws-storage-gateway/1796032920123-658184299.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What AWS Storage Gateway Is

> 💡 **In one line**
> 
> AWS Storage Gateway is a hybrid storage service: you run a gateway as a VM in your own data centre (or on EC2), local servers talk to it with familiar protocols like NFS, SMB or iSCSI, and the gateway stores the data in AWS, mainly Amazon S3, while keeping recently used data in a fast local cache.

FSx in the previous topic moved the file server into AWS. Storage Gateway solves a different problem: the applications stay on premises, often because they cannot move yet, but their storage should live in AWS. The app keeps writing to a path it already understands, and it never knows S3 is behind it.

You pay for the S3 storage and requests, plus Storage Gateway charges such as data written through the gateway. There is no new storage hardware to buy, because capacity in S3 grows as you write.

---

## 2. The Gateway Types

| Gateway type | Local protocol | Where data lives | Typical use |
|---|---|---|---|
| S3 File Gateway | NFS v3 and v4.1, SMB | S3 objects, one object per file | App files, backups, archives, data for analytics |
| Volume Gateway, cached | iSCSI block volumes | S3, with hot data cached locally | Grow block storage without new disks |
| Volume Gateway, stored | iSCSI block volumes | Full copy on site, snapshots to AWS | Low latency on site, cloud backup and DR |
| Tape Gateway | iSCSI virtual tape library | Virtual tapes in S3, archived to Glacier | Replace physical tapes for backup software |

> **Note**
> 
> Amazon FSx File Gateway, which cached FSx for Windows shares in branch offices, is no longer available to new customers. New setups use S3 File Gateway, FSx for Windows directly over a VPN or Direct Connect, or DFS based caching.

Gateways run on VMware ESXi, Microsoft Hyper V or Linux KVM, or as an Amazon EC2 instance. AWS publishes minimum sizes; for a file gateway that means 4 vCPUs, 16 GiB of RAM, an 80 GiB root disk and at least 150 GiB of cache disk.

---

## 3. How an S3 File Gateway Works

![S3 File Gateway data flow in two rows. Top row from left: the PACS server writes scans over NFS, then the S3 File Gateway VM on the hospital host, highlighted in yellow, then the local cache disk which keeps recent files for fast reads. Bottom row: the cache feeds an upload over HTTPS on port 443 that runs in the background, which writes to the Amazon S3 bucket, shown in black, with one object per file.](../images/aws-storage-gateway/1796032924013-994061568.png)

*Writes finish at local disk speed. The upload to S3 happens behind the scenes.*

- **Write back cache:** a write is acknowledged once it is safely on the local cache disk. The gateway then uploads it to S3. Data not yet uploaded is called dirty data.
- **Read cache:** recently written or read files stay in the cache. A read for an old file that is not cached is fetched from S3, which is slower but automatic.
- **One file, one object:** a file at `/scans/2024/ct-88123.dcm` becomes an S3 object with the same key. Other tools like Athena or Lambda can read it directly from S3.
- **Outbound only:** the gateway talks to AWS over HTTPS on port 443. Port 80 is only used once, to fetch the activation key.

> 💡 **Size the cache for your working set**
> 
> The cache should hold the data people read often plus at least a day or two of new writes. If uploads fall behind and the cache fills with dirty data, new writes slow down until uploads catch up.

---

## 4. Deploying and Activating a Gateway

Aarav deployed the S3 File Gateway OVA on the hospital's VMware host, gave it a static IP and attached a 2 TiB SSD as the cache disk. Activation comes next. From a machine on the same network, the gateway hands out a one time key.

```bash
curl -s "http://10.20.1.50/?activationRegion=ap-south-1&no_redirect"
```

*Asks the gateway at 10.20.1.50 for an activation key for the Mumbai Region.*

```plaintext
7KQ2M-A1B3C-9DLFP-0TQRS-HX4E2
```

```bash
aws storagegateway activate-gateway \
  --activation-key 7KQ2M-A1B3C-9DLFP-0TQRS-HX4E2 \
  --gateway-name ahd-pacs-gw \
  --gateway-timezone GMT+5:30 \
  --gateway-region ap-south-1 \
  --gateway-type FILE_S3
```

*Registers the VM with your account as an S3 File Gateway. Other types are CACHED, STORED and VTL.*

```plaintext
{
    "GatewayARN": "arn:aws:storagegateway:ap-south-1:111122223333:gateway/sgw-3A1F9C27"
}
```

Now tell the gateway which local disk to use as cache.

```bash
GW=arn:aws:storagegateway:ap-south-1:111122223333:gateway/sgw-3A1F9C27
aws storagegateway list-local-disks --gateway-arn "$GW" \
  --query 'Disks[].{Id:DiskId,Node:DiskNode,Bytes:DiskSizeInBytes,Status:DiskAllocationType}'
aws storagegateway add-cache --gateway-arn "$GW" --disk-ids pci-0000:03:00.0-scsi-0:0:1:0
```

*First list the disks, then hand the 2 TiB disk to the cache.*

```plaintext
[
    {
        "Id": "pci-0000:03:00.0-scsi-0:0:1:0",
        "Node": "/dev/sdb",
        "Bytes": 2199023255552,
        "Status": "AVAILABLE"
    }
]
```

The size is in bytes: 2199023255552 bytes is exactly 2 TiB. Your disk IDs will differ.

---

## 5. Creating an NFS File Share and Mounting It

```bash
aws storagegateway create-nfs-file-share \
  --client-token pacs-share-001 \
  --gateway-arn "$GW" \
  --role arn:aws:iam::111122223333:role/StorageGatewayPacsBucket \
  --location-arn arn:aws:s3:::ahd-pacs-scans \
  --default-storage-class S3_INTELLIGENT_TIERING \
  --client-list 10.20.0.0/16 \
  --squash RootSquash
```

*Creates an NFS share backed by the ahd-pacs-scans bucket.*

- **--role:** an IAM role the gateway assumes to read and write the bucket. Keep it scoped to that one bucket.
- **--default-storage-class:** the S3 class for new objects. Intelligent Tiering moves scans nobody opens to cheaper tiers on its own.
- **--client-list:** only these networks may mount the share. Never leave it open to 0.0.0.0/0.
- **--squash RootSquash:** maps the client's root user to an unprivileged user, the safe default.

On the PACS server, a Linux machine, mount the share. The export name is the bucket name.

```bash
sudo mkdir -p /mnt/pacs
sudo mount -t nfs -o nolock,hard 10.20.1.50:/ahd-pacs-scans /mnt/pacs
df -h /mnt/pacs
```

*nolock and hard are the mount options AWS recommends for file gateway NFS shares.*

```plaintext
Filesystem                   Size  Used Avail Use% Mounted on
10.20.1.50:/ahd-pacs-scans   8.0E   37T  8.0E   1% /mnt/pacs
```

This is the shape of output you see on a Linux client; the size shows 8.0E (exabytes) because S3 has no practical limit. Used reflects what is in the bucket.

#### When something else writes to the bucket

If another tool uploads straight to S3, the gateway does not see those files until its cache metadata refreshes. You can set an automatic refresh interval on the share, or refresh on demand.

```bash
aws storagegateway refresh-cache --file-share-arn arn:aws:storagegateway:ap-south-1:111122223333:share/share-5D7E2B10
```

---

## 6. Volume and Tape Gateway in Practice

|  | Cached volumes | Stored volumes | Tape Gateway |
|---|---|---|---|
| Primary copy | In S3 | On site | Virtual tapes in S3 |
| Local disk holds | Hot data cache | All the data | Cache for tapes being written |
| Per item size | Up to 32 TiB per volume | Up to 16 TiB per volume | Virtual tapes from 100 GiB |
| Backups | EBS snapshots of volumes | EBS snapshots of volumes | Archive tapes to S3 Glacier Flexible Retrieval or Deep Archive |
| Restore path | Snapshot to a new volume or an EBS volume | Same, also good for DR on EC2 | Retrieve tape, backup software restores |

Aarav used a Tape Gateway as well. The backup software saw a tape library over iSCSI, kept its existing jobs, and wrote to virtual tapes. Archived tapes went to Glacier Deep Archive, so the Friday drive to the vault stopped.

---

## 7. Aarav's Hospitals, Done Properly

![Rollout plan in two rows. Top row from left: deploy the VM on ESXi with 4 vCPU and 16 GiB, then activate with a key from port 80, then add a cache disk of 2 TiB local SSD, highlighted in yellow. Bottom row: create the NFS file share with bucket, role and client list, then the PACS server points here and the old NAS is retired, shown in black.](../images/aws-storage-gateway/1796032930640-760988781.png)

*Five steps, and the PACS software only sees a new NFS path.*

1. **Copied the history first:** 37 TB of old scans went to the bucket with AWS DataSync over three weeks, outside clinic hours.
2. **Deployed and activated** the S3 File Gateway VM with a 2 TiB cache, enough for about a month of new scans.
3. **Created the NFS share** on the same bucket, with Intelligent Tiering and a client list limited to the PACS subnet.
4. **Switched PACS** to the new mount during a Sunday night window, after a final DataSync pass.
5. **Set CloudWatch alarms** on `CachePercentDirty` above 60% and on gateway health, so a slow internet link shows up before writes slow down.
6. **Added a Tape Gateway** for the backup software and retired the physical tape run.

The old NAS was kept read only for a month, then retired. The ₹22 lakh purchase was cancelled. When a doctor asked for a two year old MRI in November, it came back from S3 through the same PACS screen in a few minutes instead of 3 days.

---

## 8. Common Myths

**✅ Pros**

- Reality: the gateway is software you run on your own hypervisor or on EC2.
- Reality: writes land in the local cache first, so the app sees local speed.
- Reality: files are stored as normal S3 objects that other AWS tools can read.
- Reality: it is for hybrid access; for a one time bulk move, DataSync is the better tool.

**❌ Cons**

- Myth: Storage Gateway is a box you must buy from AWS.
- Myth: every write waits for the upload to S3, so it is slow.
- Myth: data inside the gateway is in a closed format you cannot use.
- Myth: Storage Gateway is the main tool for migrating huge datasets.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Tiny cache disk | Dirty data fills it and writes crawl | Size for working set plus days of writes, watch CachePercentDirty |
| Writing to the bucket from other tools | The share does not show new files | Enable automatic cache refresh or call refresh-cache |
| Open client list on the NFS share | Any host on the network can mount it | Limit --client-list to the app subnets |
| Using the gateway for a 40 TB one time copy | Slow, and the cache becomes the bottleneck | Seed with DataSync, use the gateway for ongoing access |
| Ignoring internet bandwidth | Uploads cannot keep up with daily writes | Compare daily write volume with the real upload rate |
| Treating stored volumes as the only backup | A site disaster still needs restores tested | Schedule snapshots and test a restore on EC2 |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Storage Gateway? | Hybrid service, on site VM, NFS, SMB or iSCSI locally, data in S3, local cache |
| File vs Volume vs Tape Gateway? | Files as S3 objects, iSCSI block volumes with snapshots, virtual tape library for backup software |
| Cached vs stored volumes? | Cached keeps primary data in S3 and hot data local; stored keeps all data local and backs up to AWS |
| Why can a file share miss new S3 objects? | Cache metadata is stale, use automatic refresh or refresh-cache |
| Storage Gateway or DataSync? | Gateway for ongoing hybrid access, DataSync for bulk or scheduled transfers |

#### A weak answer and a strong one

> Storage Gateway connects your data centre to AWS storage.

> Storage Gateway is a VM that sits on premises and exposes NFS, SMB or iSCSI to local apps while storing the data in S3. S3 File Gateway keeps one object per file with a write back cache, Volume Gateway gives iSCSI volumes with EBS snapshots, and Tape Gateway replaces a physical tape library. I used a file gateway to move a PACS system's storage to S3 without changing the app, after seeding history with DataSync.

The strong answer explains the mechanism, names all three types correctly and separates ongoing access from bulk migration.

---

## 11. Try This Today

A running gateway costs money, so practise the pieces that are free. It takes about 40 minutes.

- **Practise the client side:** launch a free Ubuntu VM with Multipass, install `nfs-kernel-server`, export a folder and mount it from a second VM with `mount -t nfs -o nolock,hard`.
- **Read the API:** run `aws storagegateway create-nfs-file-share help` and list every option that controls security.
- **Do the bandwidth math:** for 1.5 TB of new data a month, work out the average upload rate in Mbps and compare it with your office link.
- **Price it:** in the AWS Pricing Calculator, compare 40 TB in S3 Intelligent Tiering with the cost of a new NAS.

---

## 12. Key Takeaways

- Storage Gateway keeps apps on premises while their storage lives in AWS.
- S3 File Gateway gives NFS or SMB shares backed by S3, one object per file.
- Volume Gateway serves iSCSI volumes, cached or stored, with EBS snapshots; Tape Gateway replaces physical tapes.
- Writes land in a local cache and upload over HTTPS, so size the cache and watch CachePercentDirty.
- Use DataSync for the big one time copy and the gateway for ongoing access.
- Next up is **RDS**, which starts the database module with managed MySQL, PostgreSQL and other engines on AWS.
