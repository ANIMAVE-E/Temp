# EFS

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-efs

Kartik worked on the platform team of an edtech startup in Chennai that ran coding courses for engineering students. The web app ran on four EC2 instances in an Auto Scaling group behind an Application Load Balancer. Students uploaded assignment PDFs and profile photos, and the app saved them to `/var/www/uploads` on whichever server handled the request.

That worked with one server. With four, it fell apart. A student uploaded an assignment to server 2, the mentor's request went to server 3, and the mentor got a 404. About 8% of file requests failed. The team added a cron job that ran `rsync` between servers every five minutes, moving around 60 GB, and it still missed files. Then, during a quiet Sunday night, the Auto Scaling group scaled in and terminated a server. Its local disk went with it, along with 230 assignment submissions from the previous two hours. Kartik spent Monday writing apology emails to students.

What the app needed was one folder that every server could read and write at the same time, and that did not live on any single server.

![Map of this topic. A black header node, EFS, points to six parts in a dashed box. Shared NFS storage: many servers, one folder. Storage classes: Standard, IA and Archive. Mount targets: one per AZ, port 2049. EFS on Kubernetes: CSI driver and access points. Create and mount: CLI, efs-utils and fstab. And interview questions: what they really ask.](../images/aws-efs/1796033799530-599638424.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What EFS Is

> 💡 **In one line**
> 
> Amazon Elastic File System (EFS) is a fully managed NFS file system for Linux that many EC2 instances, containers and Lambda functions can mount at the same time, which grows and shrinks automatically as you add and delete files, and which you pay for by the GB actually stored.

EFS speaks **NFS version 4.0 and 4.1**, the standard Linux network file system protocol. To your app it is just a folder: `open()`, `write()`, `ls` and file locks all work. There is no disk size to pick and no server to patch. You never run out of space because the file system grows with your data, up to petabytes.

EFS is for Linux clients. Windows servers that need SMB shares should use Amazon FSx for Windows File Server, which comes next in this module.

---

## 2. How EFS Works: Mount Targets

An EFS file system is a Regional resource, but your instances reach it through **mount targets**. A mount target is a network interface with a private IP address in one subnet. You create one mount target per Availability Zone, and instances connect to the one in their own zone over TCP port 2049.

![EFS architecture. Top row: three web servers, one each in ap-south-1a, ap-south-1b and ap-south-1c. Each connects over NFS on port 2049 to the mount target below it, shown in yellow on the middle row: a mount target ENI in subnet a, subnet b and subnet c. All three mount targets lead to one EFS file system at the bottom, shown in black: Regional, with data stored in every AZ.](../images/aws-efs/1796033801465-175842878.png)

*Every server talks to the mount target in its own AZ, and all of them see the same files.*

- **Regional file systems:** store data redundantly across multiple AZs, so losing one zone does not lose files. This is the default and the right choice for production.
- **One Zone file systems:** store data in a single AZ for a lower price. Fine for dev environments or data you can rebuild.
- **Security groups:** the mount target's security group must allow TCP 2049 from the clients' security group. A missing rule is the most common reason a mount hangs.
- **DNS name:** each file system gets a name like `fs-0a1b2c3d4e5f60718.efs.ap-south-1.amazonaws.com` that resolves to the mount target in the caller's AZ.

---

## 3. EFS Compared With EBS and S3

|  | EFS | EBS | S3 |
|---|---|---|---|
| Type of storage | Shared file system (NFS) | Block disk | Object storage over HTTPS |
| Who can use it at once | Thousands of clients across AZs | One instance (Multi Attach only for io1 and io2) | Any client with permission |
| Scope | Regional or One Zone | One AZ | Regional |
| Sizing | Grows automatically | You set the size | Unlimited |
| Typical use | Shared uploads, CMS content, home folders, ML data | Boot disks, databases | Backups, static assets, data lakes |
| Rough price per GB month, us-east-1 | $0.30 Standard, much lower in IA and Archive | $0.08 for gp3 | $0.023 for Standard |

EFS Standard costs more per GB than EBS or S3, so it pays off when many machines genuinely need the same files. Lifecycle management, covered below, brings the cost of cold files down sharply.

---

## 4. Creating and Mounting a File System

Kartik built the file system with AWS CLI v2. The outputs below come from that account; your IDs will differ.

```bash
aws efs create-file-system --creation-token uploads-prod \
  --performance-mode generalPurpose --throughput-mode elastic --encrypted \
  --tags Key=Name,Value=uploads-prod --region ap-south-1
```

*General Purpose performance mode and Elastic throughput are the recommended defaults. Encryption at rest can only be chosen at creation time.*

```plaintext
{
    "OwnerId": "123456789012",
    "CreationToken": "uploads-prod",
    "FileSystemId": "fs-0a1b2c3d4e5f60718",
    "FileSystemArn": "arn:aws:elasticfilesystem:ap-south-1:123456789012:file-system/fs-0a1b2c3d4e5f60718",
    "CreationTime": "2026-11-30T11:20:41+05:30",
    "LifeCycleState": "creating",
    "Name": "uploads-prod",
    "NumberOfMountTargets": 0,
    "SizeInBytes": { "Value": 0, "ValueInIA": 0, "ValueInStandard": 0, "ValueInArchive": 0 },
    "PerformanceMode": "generalPurpose",
    "Encrypted": true,
    "KmsKeyId": "arn:aws:kms:ap-south-1:123456789012:key/9c2e71d4-5b8a-4f13-a6e0-3d47b1f82c95",
    "ThroughputMode": "elastic",
    "Tags": [{ "Key": "Name", "Value": "uploads-prod" }],
    "FileSystemProtection": { "ReplicationOverwriteProtection": "ENABLED" }
}
```

```bash
aws ec2 authorize-security-group-ingress --group-id sg-0efs51a2b3c4d5e6f \
  --protocol tcp --port 2049 --source-group sg-0web7d8e9f0a1b2c3

aws efs create-mount-target --file-system-id fs-0a1b2c3d4e5f60718 \
  --subnet-id subnet-0a11b22c33d44e55f --security-groups sg-0efs51a2b3c4d5e6f
```

*Allow NFS from the web servers' security group, then create a mount target. Repeat the second command for the subnets in ap-south-1b and ap-south-1c.*

#### Mount it on each server

On Amazon Linux 2023 install the EFS mount helper, which adds TLS encryption in transit and sensible NFS options.

```bash
sudo dnf install -y amazon-efs-utils
sudo mkdir -p /var/www/uploads
sudo mount -t efs -o tls fs-0a1b2c3d4e5f60718:/ /var/www/uploads
df -hT /var/www/uploads
```

```plaintext
Filesystem     Type  Size  Used Avail Use% Mounted on
127.0.0.1:/    nfs4  8.0E   61G  8.0E   1% /var/www/uploads
```

Two things surprise people here. The source shows `127.0.0.1` because the TLS mount goes through a small local proxy that the helper starts. And the size shows 8.0E, an exabyte figure, because EFS has no fixed size. To mount on every boot, add one line to `/etc/fstab`.

```plaintext
fs-0a1b2c3d4e5f60718:/  /var/www/uploads  efs  _netdev,noresvport,tls  0  0
```

*_netdev waits for the network before mounting. In Kartik's setup this line went into the launch template's user data so every new instance mounts EFS on its own.*

---

## 5. Storage Classes, Lifecycle and Throughput

Most uploaded files are read a lot in their first weeks and almost never after. EFS has three storage classes and moves files between them automatically.

| Storage class | Best for | Notes |
|---|---|---|
| Standard | Active files | Lowest latency, highest price per GB |
| Infrequent Access (IA) | Files read a few times a quarter | Much cheaper per GB, small charge per GB read |
| Archive | Files read a few times a year | Cheapest; needs Elastic throughput and has a 90 day minimum charge |

```bash
aws efs put-lifecycle-configuration --file-system-id fs-0a1b2c3d4e5f60718 \
  --lifecycle-policies '[{"TransitionToIA":"AFTER_30_DAYS"},{"TransitionToArchive":"AFTER_90_DAYS"},{"TransitionToPrimaryStorageClass":"AFTER_1_ACCESS"}]'
```

*Files unread for 30 days go to IA, unread for 90 days go to Archive, and any file that is read again comes back to Standard.*

```plaintext
{
    "LifecyclePolicies": [
        { "TransitionToIA": "AFTER_30_DAYS" },
        { "TransitionToArchive": "AFTER_90_DAYS" },
        { "TransitionToPrimaryStorageClass": "AFTER_1_ACCESS" }
    ]
}
```

Files smaller than 128 KB always stay in Standard, because moving them would not save anything. For throughput, EFS offers three modes.

| Throughput mode | How it works | Pick it when |
|---|---|---|
| Elastic | Scales up and down automatically; you pay per GB read and written | Spiky or unknown traffic, the default for most apps |
| Provisioned | You set a fixed MiB/s and pay for it whether used or not | Steady, predictable high throughput |
| Bursting | Throughput grows with the amount of Standard storage, using burst credits | Older setups with large, steady data sizes |

---

## 6. EFS on Kubernetes With the CSI Driver

A year later Kartik's team moved the app to Amazon EKS. Pods on different nodes still needed the same uploads folder, so EFS came along. The **Amazon EFS CSI driver**, installed as an EKS add on, lets Kubernetes create volumes on EFS. With `provisioningMode: efs-ap` it creates one **access point** per volume, which pins that volume to its own directory and POSIX user.

![EFS with Kubernetes in two rows. Top row: pods, 3 replicas, use a PVC with ReadWriteMany, which points to the StorageClass efs-sc, highlighted in yellow. Bottom row: the EFS CSI driver, highlighted in yellow, makes an access point, which gives each volume its own folder and user, and everything lands on the EFS file system shared by pods, shown in black.](../images/aws-efs/1796033802888-366603125.png)

*Each PVC gets its own access point, so apps share one file system without seeing each other's folders.*

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: efs-sc
provisioner: efs.csi.aws.com
parameters:
  provisioningMode: efs-ap
  fileSystemId: fs-0a1b2c3d4e5f60718
  directoryPerms: "700"
  basePath: /k8s
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: uploads
  namespace: web
spec:
  accessModes:
    - ReadWriteMany
  storageClassName: efs-sc
  resources:
    requests:
      storage: 5Gi
```

*efs-storage.yaml: ReadWriteMany is the point of EFS, since every replica can mount the same claim. The 5Gi request is required by Kubernetes but EFS does not enforce it.*

The Deployment then mounts the claim like any other volume, with `claimName: uploads` under `volumes` and `mountPath: /var/www/uploads` in the container. The node role or the driver's service account needs IAM permissions to create access points.

---

## 7. Kartik's Uploads, Fixed Properly

1. **Create the file system:** Regional, encrypted, General Purpose mode, Elastic throughput.
2. **Add mount targets:** one in each of the three private subnets, with a security group that allows TCP 2049 only from the web tier.
3. **Copy existing files once:** AWS DataSync copied 60 GB from one server into EFS, then a final `rsync` caught the last few changes during a 10 minute maintenance window.
4. **Mount everywhere:** the launch template's user data installs efs-utils and adds the fstab line, so new instances mount on boot.
5. **Turn on lifecycle:** IA after 30 days and Archive after 90 days, with files returning to Standard when read.
6. **Back it up:** AWS Backup takes daily backups, because a shared folder also means one `rm -rf` reaches every server.

> 💡 **The real lesson**
> 
> Kartik's servers were never the problem. Storing state on a server that an Auto Scaling group may delete at any time was the problem. Once uploads lived in EFS, the servers became disposable, which is exactly how an Auto Scaling group expects them to be.

The 404s stopped the same day, the rsync cron job was deleted, and scale in events no longer lost anything. With most old submissions in IA and Archive, the storage bill for 60 GB came to well under what the extra rsync traffic and lost student trust had cost.

---

## 8. Common Myths

**✅ Pros**

- Reality: EFS grows and shrinks on its own; you never set a size.
- Reality: Regional EFS keeps data in multiple AZs and survives a zone failure.
- Reality: lifecycle management moves cold files to IA and Archive, which cost a small fraction of Standard.
- Reality: EFS supports NFS file locking, so apps that lock files behave as they do on a local disk.

**❌ Cons**

- Myth: you must guess and provision the file system size up front.
- Myth: a shared file system is a single point of failure in one zone.
- Myth: EFS is always too expensive for large amounts of data.
- Myth: two servers writing to one folder will always corrupt files.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No inbound rule for port 2049 | The mount command hangs and times out | Allow TCP 2049 from the client security group |
| Mount target in only one AZ | Instances in other AZs cannot reach EFS cheaply or reliably | Create a mount target in every AZ you use |
| Mounting without TLS | Data travels unencrypted inside the VPC | Use efs-utils with the tls option |
| Running a database on EFS | Small random writes are slow over NFS | Use EBS or a managed database for databases |
| Leaving everything in Standard | The bill grows with old files nobody reads | Set IA and Archive lifecycle policies |
| Trying EFS from Windows | Windows clients are not supported | Use FSx for Windows File Server |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| EFS vs EBS? | EFS is shared NFS across AZs and grows automatically; EBS is a block disk for one instance in one AZ |
| What is a mount target? | An ENI with an IP in a subnet, one per AZ, protected by a security group on port 2049 |
| How do you cut EFS cost? | Lifecycle to IA and Archive, One Zone for non critical data, Elastic throughput sized to real use |
| How do pods share storage on EKS? | EFS CSI driver, StorageClass with efs-ap, ReadWriteMany PVC, access points |
| Why did a mount hang? | Missing 2049 rule, no mount target in that AZ, or DNS resolution off in the VPC |

#### A weak answer and a strong one

> EFS is a shared drive in AWS that many servers can use.

> EFS is a managed NFS v4 file system for Linux. I create mount targets in each AZ, open port 2049 from the client security group and mount with efs-utils using TLS. I once used it to fix an Auto Scaling group that stored uploads on local disks and lost files on scale in. For cost I set lifecycle policies to move files to IA after 30 days and Archive after 90, and on EKS I use the CSI driver with access points and ReadWriteMany claims.

---

## 11. Try This Today

A few MB on EFS for an hour costs almost nothing, and free tier allowances or credits on a newer account cover the instances, so this lab is free or close to it if you clean up the same day.

- **Launch two instances:** two free tier Amazon Linux 2023 instances in different AZs of the default VPC.
- **Create a file system:** in the console with the default settings, which creates mount targets in each AZ.
- **Open port 2049:** on the mount targets' security group from the instances' security group.
- **Mount on both:** install `amazon-efs-utils` and mount with `-o tls` at `/mnt/shared`.
- **Prove it is shared:** run `echo hello | sudo tee /mnt/shared/test.txt` on one instance and `cat` it on the other.
- **Clean up:** unmount, delete the file system and terminate both instances.

---

## 12. Key Takeaways

- EFS is managed NFS for Linux that many instances, containers and Lambda functions can mount at once.
- Clients reach it through one mount target per AZ on TCP port 2049.
- It grows automatically and charges by GB stored, with IA and Archive classes for cold files.
- Elastic throughput and General Purpose mode are the right defaults for most workloads.
- On EKS, the EFS CSI driver gives ReadWriteMany volumes backed by access points.
- Next up is **FSx**, which covers managed Windows, Lustre, NetApp ONTAP and OpenZFS file systems for workloads EFS does not fit.
