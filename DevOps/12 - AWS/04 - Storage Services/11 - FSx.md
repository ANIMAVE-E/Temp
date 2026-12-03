# FSx

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-fsx

Charvi was the only DevOps engineer at an architecture and interiors firm in Pune with 140 designers. The firm's billing app and website already ran on AWS in Mumbai. One thing was still stuck in a cupboard in the office: a Windows Server 2012 R2 file server holding 7 TB of AutoCAD and Revit drawings. Every project had its own folder, and NTFS permissions decided which client team could open which drawings.

In March the server's RAID controller died. The P: drive vanished for 6 hours, 140 designers sat idle, and the founders worked out that the firm lost about ₹4 lakh of billable time. The hardware vendor quoted ₹6 lakh for a new server. Charvi's first idea was Amazon EFS, until the docs made clear that EFS does not support Windows clients. The second idea, a Windows EC2 instance with EBS volumes, meant Charvi would own patching, backups and failover alone. Charvi needed a real Windows file share that someone else kept alive.

![Map of this topic. A black header node, Amazon FSx, points to six parts in a dashed box. Four file systems: Windows, Lustre, ONTAP and ZFS. Creating FSx Windows: CLI, AD and Multi AZ. Picking the right one: protocol and workload. Charvi's file server: moved without downtime. FSx vs EFS and EBS: who shares what. And interview questions: what they really ask.](../images/aws-fsx/1796032762476-460465510.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Amazon FSx Is

> 💡 **In one line**
> 
> Amazon FSx is a family of fully managed file systems that run well known file system software for you, namely Windows File Server, Lustre, NetApp ONTAP and OpenZFS, so applications keep the protocols and features they already depend on while AWS handles the hardware, patching, replication and backups.

EFS, covered earlier, is an AWS built NFS file system for Linux. FSx takes a different approach. Instead of inventing a new file system, it gives you the exact one your workload already speaks: real SMB with Active Directory, real Lustre for supercomputing style jobs, real ONTAP with SnapMirror, real ZFS with snapshots and clones.

You choose the storage size, the storage type (SSD or HDD where offered), the throughput capacity and whether it runs in one Availability Zone or two. AWS runs the file servers inside your VPC, and your clients connect to a DNS name using the normal protocol. You never log in to the servers themselves.

---

## 2. The Four FSx File Systems

| File system | Protocols | Built for | Stand out features |
|---|---|---|---|
| FSx for Windows File Server | SMB 2.0 to 3.1.1 | Windows home folders, team shares, .NET and SQL Server apps | Active Directory, NTFS ACLs, shadow copies, deduplication, DFS namespaces |
| FSx for Lustre | Lustre client (POSIX) | HPC, ML training, media rendering, genomics | Hundreds of GB/s throughput, link to an S3 bucket, scratch or persistent |
| FSx for NetApp ONTAP | NFS, SMB, iSCSI, NVMe/TCP | Teams moving NetApp workloads, mixed Windows and Linux | SnapMirror, FlexClone, storage efficiency, automatic tiering to a capacity pool |
| FSx for OpenZFS | NFS v3, v4.0, v4.1, v4.2 | Linux apps moving off ZFS or a fast NAS | Snapshots, instant clones, compression, very low latency |

A quick way to decide is to ask three questions in order.

![Decision chain from top to bottom. First question: Windows apps, SMB and Active Directory? Yes leads to FSx for Windows File Server, in black. No leads to the second question: HPC or ML jobs needing huge throughput? Yes leads to FSx for Lustre linked to S3, in black. No leads to the third question: already on NetApp or need iSCSI? Yes leads to FSx for NetApp ONTAP with NFS, SMB and iSCSI, in black. No leads to FSx for OpenZFS, fast NFS for Linux, highlighted in yellow.](../images/aws-fsx/1796032763253-920971372.png)

*Start from the protocol and the workload, not from the price list.*

---

## 3. FSx Compared With EBS, EFS and S3

| Service | Type | Who can use it at once | Typical DevOps use |
|---|---|---|---|
| Amazon EBS | Block volume | One instance (Multi Attach is a special case) | Boot disks, databases on EC2 |
| Amazon EFS | NFS file system | Thousands of Linux clients | Shared uploads, CMS content, EKS volumes |
| Amazon FSx | Managed third party file systems | Many clients over SMB, NFS, Lustre or iSCSI | Windows shares, HPC scratch, NetApp and ZFS moves |
| Amazon S3 | Object store | Anyone with permission, over HTTPS | Backups, static files, data lakes |

The key line for interviews: **EFS is Linux NFS only, FSx for Windows is the managed answer for SMB**. Windows clients cannot mount EFS, which is exactly where Charvi got stuck.

---

## 4. Creating FSx for Windows File Server

FSx for Windows must join an Active Directory. Charvi created AWS Managed Microsoft AD in the same VPC and set up a trust so office logins kept working. Then one CLI call created the file system across two private subnets in different Availability Zones.

```bash
aws fsx create-file-system \
  --file-system-type WINDOWS \
  --storage-type SSD \
  --storage-capacity 8192 \
  --subnet-ids subnet-0a1b2c3d4e5f60718 subnet-0f9e8d7c6b5a40312 \
  --security-group-ids sg-0123456789abcdef0 \
  --windows-configuration "ActiveDirectoryId=d-9f6712ab34,DeploymentType=MULTI_AZ_1,PreferredSubnetId=subnet-0a1b2c3d4e5f60718,ThroughputCapacity=256,AutomaticBackupRetentionDays=14,DailyAutomaticBackupStartTime=19:30,CopyTagsToBackups=true" \
  --tags Key=Name,Value=design-files
```

*Creates a Multi AZ Windows file system with 8 TiB of SSD storage and 256 MB/s of throughput capacity.*

- **--storage-type SSD:** low latency for large CAD files. HDD is cheaper for home folders and archives, with a 2,000 GiB minimum.
- **--storage-capacity 8192:** in GiB. You can grow it later but never shrink it, so leave headroom without overbuying.
- **MULTI_AZ_1:** a preferred file server in one AZ and a standby in another, kept in sync. SINGLE_AZ_2 is cheaper and fine for non critical shares.
- **ThroughputCapacity=256:** MB/s the file server can push. It also sets the server's memory and network, and you can change it later.
- **DailyAutomaticBackupStartTime=19:30:** this is UTC, so 1:00 AM in India. Backups are incremental and kept 14 days here.

```bash
aws fsx describe-file-systems --file-system-ids fs-0a1b2c3d4e5f67890 \
  --query 'FileSystems[0].{State:Lifecycle,DNS:DNSName,Deployment:WindowsConfiguration.DeploymentType,MBps:WindowsConfiguration.ThroughputCapacity,GiB:StorageCapacity}'
```

*Creation takes a while. This shows the state and the DNS name clients will use.*

```plaintext
{
    "State": "AVAILABLE",
    "DNS": "amznfsxq1w2e3r4.corp.example.com",
    "Deployment": "MULTI_AZ_1",
    "MBps": 256,
    "GiB": 8192
}
```

That is what the output looks like once the file system is ready; before that, `State` shows `CREATING`. Your IDs and DNS name will differ.

> **Note**
> 
> The security group must allow TCP 445 (SMB) from client networks and TCP 5985 (WinRM) from admin machines for remote PowerShell. Active Directory also needs its usual ports, such as 53, 88, 389 and 636, between the file system and the domain controllers.

---

## 5. Connecting Clients and Daily Admin

#### Map the drive on a Windows PC

```powershell
net use P: \\amznfsxq1w2e3r4.corp.example.com\share /persistent:yes
```

*Every FSx for Windows file system starts with a default share called share.*

```plaintext
The command completed successfully.
```

Linux machines can mount the same share with `cifs-utils`, and Macs can connect through Finder with `smb://`. Permissions still come from NTFS ACLs and AD groups.

#### Admin tasks with remote PowerShell

There is no RDP into FSx. Instead, you run FSx cmdlets against the file system's remote administration endpoint.

```powershell
$fsxAdmin = "amznfsxz9y8x7w6.corp.example.com"
Invoke-Command -ComputerName $fsxAdmin -ConfigurationName FSxRemoteAdmin -ScriptBlock {
  Set-FsxShadowStorage -Default
  Set-FsxShadowCopySchedule -Default -Confirm:$false
  Enable-FSxDedup
}
```

*Turns on shadow copies with the default storage and schedule, then enables data deduplication.*

- **Shadow copies:** users right click a folder, open Previous Versions and restore a file themselves. No ticket for Charvi.
- **Deduplication:** removes repeated blocks. Drawing revisions that differ slightly often save a large share of space.
- **Backups:** daily automatic backups plus on demand ones, also manageable through AWS Backup with your other resources.

---

## 6. FSx for Lustre in Practice

Charvi's firm also had a small rendering team. Lustre is the FSx flavour for that kind of burst work. You link it to an S3 bucket, files appear in the file system, and data is loaded from S3 the first time a job reads it.

```bash
sudo dnf install -y lustre-client
sudo mkdir -p /fsx
sudo mount -t lustre -o relatime,flock fs-0123456789abcdef0.fsx.ap-south-1.amazonaws.com@tcp:/abcdefgh /fsx
df -h /fsx
```

*On Amazon Linux 2023. The part after tcp:/ is the file system's mount name, shown by describe-file-systems.*

```plaintext
Filesystem                                        Size  Used Avail Use% Mounted on
10.0.12.41@tcp:/abcdefgh                          1.1T  9.6G  1.1T   1% /fsx
```

| Deployment type | Data safety | Use it for |
|---|---|---|
| SCRATCH_2 | No replication, data lost if a server fails | Short jobs where S3 holds the real copy |
| PERSISTENT_2 | Replicated within one AZ, backups supported | Long running training or shared HPC data |

Lustre clients use TCP port 988, so open it in the security group between the instances and the file system.

---

## 7. Charvi's Migration, Done Properly

![Architecture in two rows. Top row from left: designer PCs with the P: drive in Pune, then a Site to Site VPN from the office to the Mumbai VPC, then AWS Managed Microsoft AD, which checks the user and groups. Bottom row: AD leads to the preferred file server serving SMB in AZ a, highlighted in yellow, which keeps a synchronous copy on the standby file server in AZ b, shown in black, ready to take over.](../images/aws-fsx/1796032764129-89156929.png)

*Designers keep the same drive letter. Behind it, two file servers in two Availability Zones.*

1. **Sized it:** 7 TB of data plus growth, so 8 TiB SSD with deduplication planned.
2. **Built the network:** Site to Site VPN from the office, security group rules for 445, 5985 and AD.
3. **Created FSx:** Multi AZ, joined to the domain, 14 days of backups.
4. **Seeded the data:** a full copy with robocopy over three nights, keeping ACLs.
5. **Cut over:** on Saturday a final robocopy pass, then the P: drive mapping pointed at the FSx DNS name through Group Policy.
6. **Tested failover:** raising throughput capacity on a Multi AZ file system makes it fail over and back, so Charvi did that on a quiet evening and watched the share come back.

```powershell
robocopy D:\Projects P:\Projects /E /COPY:DATSO /DCOPY:DAT /SECFIX /B /MT:16 /R:2 /W:5 /LOG:C:\migrate\projects.log
```

*Run from a machine that can reach both shares, as a member of the AWS Delegated FSx Administrators group so /B backup mode works.*

- **/COPY:DATSO:** copies data, attributes, timestamps, NTFS security and owner. Dragging folders in Explorer loses most of this.
- **/SECFIX:** fixes security on files that were already copied in an earlier pass.
- **/MT:16:** 16 threads, which matters a lot with millions of small files.

> 💡 **What changed**
> 
> The firm still has a P: drive and the same folder permissions. What disappeared is the single box in a cupboard. A hardware fault in one AZ now means a short reconnect, and a deleted drawing is a right click away instead of a restore ticket.

Two months later the weekly maintenance window patched the file servers. FSx failed over to the standby and back, and the designers saw only a short pause. The ₹6 lakh server purchase never happened.

---

## 8. Common Myths

**✅ Pros**

- Reality: FSx is four different file systems, each with its own protocols and features.
- Reality: FSx for Windows supports Linux and macOS clients over SMB too.
- Reality: Multi AZ keeps a standby in a second AZ and fails over automatically.
- Reality: Lustre can link to S3, so S3 stays the long term copy and Lustre is the fast layer.

**❌ Cons**

- Myth: FSx is just another name for EFS.
- Myth: FSx for Windows only works with Windows clients.
- Myth: a managed file system cannot survive an Availability Zone failure.
- Myth: you must copy all your S3 data into Lustre before a job can run.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trying to mount EFS on Windows | It is not supported, weeks get wasted | Use FSx for Windows File Server for SMB |
| Copying with Explorer or a plain copy | NTFS permissions and owners are lost | Use robocopy with /COPY:DATSO or AWS DataSync |
| Overbuying storage on day one | Storage can grow but never shrink | Size for real data plus growth, enable dedup |
| Single AZ for a business critical share | One AZ issue takes the share offline | Use MULTI_AZ_1 for shares people depend on |
| Using SCRATCH Lustre as the only copy | A server failure loses data | Keep the source in S3 or use PERSISTENT_2 |
| Forgetting AD and SMB ports | Creation fails or clients cannot connect | Open 445, 5985 and AD ports before creating |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Amazon FSx? | Managed third party file systems: Windows, Lustre, ONTAP, OpenZFS |
| EFS or FSx for a Windows app? | EFS is NFS for Linux, Windows needs SMB, so FSx for Windows with AD |
| When would you pick FSx for Lustre? | HPC or ML needing huge throughput, S3 link, scratch vs persistent |
| How does Multi AZ FSx work? | Preferred and standby servers in two AZs, synchronous copy, automatic failover, same DNS name |
| How do you migrate a Windows share? | Seed with robocopy or DataSync keeping ACLs, final pass, switch the mapping |

#### A weak answer and a strong one

> FSx is a file storage service in AWS that is faster than EFS.

> FSx gives you managed versions of four real file systems. For a Windows app with AD permissions I would use FSx for Windows File Server in Multi AZ, because EFS only speaks NFS to Linux. For ML training I would use FSx for Lustre linked to S3. I once moved a 7 TB Windows share with robocopy keeping NTFS ACLs, and cut over with a final pass on a weekend.

The strong answer names the variants, ties each to a workload and protocol, and ends with real migration steps.

---

## 11. Try This Today

FSx has no free tier, so practise the parts that cost nothing. It takes about 30 minutes.

- **Price it:** in the AWS Pricing Calculator, price 2 TB of FSx for Windows in Mumbai as Single AZ HDD, then as Multi AZ SSD, and note the difference.
- **Read the API:** run `aws fsx create-file-system help` and find DeploymentType and ThroughputCapacity in the Windows options.
- **Practise ACL safe copies:** on a Windows PC create two folders, set different permissions on a subfolder, copy with `robocopy /E /COPY:DATSO`, then compare with `icacls`.
- **Decide:** for three workloads you know, write which FSx flavour or EFS you would pick and why.

---

## 12. Key Takeaways

- FSx runs four real file systems for you: Windows File Server, Lustre, NetApp ONTAP and OpenZFS.
- Pick by protocol and workload: SMB and AD, HPC throughput, NetApp features, or fast Linux NFS.
- EFS is Linux NFS only; Windows shares belong on FSx for Windows File Server.
- Multi AZ keeps a synchronous standby in another AZ and fails over automatically.
- Migrate with tools that keep ACLs, like robocopy /COPY:DATSO or DataSync, and plan a final sync.
- Next up is **Storage Gateway**, which lets on premises servers keep using local NFS, SMB or iSCSI while the data lives in AWS.
