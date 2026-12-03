# Encryption at Rest

*Security (DevSecOps) › Infrastructure Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-encryption-at-rest

Tejas ran DevOps at a health tech startup in Hyderabad whose telemedicine platform held about 8 lakh patient records. A hospital chain was ready to sign a contract worth ₹1.2 crore a year, and its security questionnaire had one line that made Tejas nervous: *Confirm that all patient data is encrypted at rest using keys under your control, and describe how.*

The honest answer was "mostly". When Tejas checked the AWS account, 11 of 46 EBS volumes were unencrypted because they came from an old launch template. The main PostgreSQL database on Amazon RDS, 1.4 TB of consultations and prescriptions, had been created in 2021 without encryption. Nightly `pg_dump` backups were also being copied to a NAS in the Hyderabad office, in plain form. The hospital wanted an answer in three weeks.

Every server had a firewall and the network was well segmented. None of that helps when a disk, a snapshot or a backup file ends up in the wrong hands. That is the job of encryption at rest, and this lesson follows how Tejas closed every gap in time.

![Map of this topic. A black header node reads Encryption at Rest and points to six parts. What it protects: disks, snapshots and backups. Cloud storage: EBS, S3 and RDS with KMS. Envelope encryption: data keys and master keys. Servers and Kubernetes: LUKS and etcd secrets. Layers of encryption: from disk up to field level. Interview questions: what they really ask.](../images/security-devsecops-encryption-at-rest/1796026971014-531078995.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Encryption at Rest Means

> 💡 **In one line**
> 
> Encryption at rest means data is stored on disks, snapshots and backups only in encrypted form, so anyone who gets the raw storage without the key sees meaningless bytes.

Data has three states. **At rest** is data sitting on storage: database files, EBS volumes, S3 objects, backups. **In transit** is data moving over a network, which the next lesson covers. **In use** is data being processed in memory.

It is just as important to know what encryption at rest does *not* do. When the database is running, it decrypts data for any user or app with valid credentials. A SQL injection attack, a leaked app password or an over permissive IAM role reads plaintext, because the storage layer decrypts transparently for them.

| Threat | Does encryption at rest help? | Why |
|---|---|---|
| Stolen laptop or decommissioned disk | Yes | The bytes are useless without the key |
| Snapshot or backup shared or copied by mistake | Yes, if the key is not shared too | The copy cannot be restored without key access |
| Someone reading raw storage in the provider's data centre | Yes | Only encrypted blocks are on the physical media |
| SQL injection or a leaked app password | No | The running database decrypts data for valid sessions |
| An IAM user with both S3 read and KMS decrypt rights | No | They hold every permission needed to read plaintext |

---

## 2. Envelope Encryption and Key Management

Cloud providers do not encrypt your terabytes directly with one master key. They use **envelope encryption**. A **data key** encrypts the data, and a **KMS key** (the key encryption key) encrypts the data key. The KMS key itself never leaves the key management service, which runs on hardware security modules.

![Envelope encryption in two rows. First row, left to right: a service such as EBS, S3 or RDS writes data. It makes a GenerateDataKey call to KMS, highlighted yellow. KMS returns a plaintext data key that encrypts the data. Second row: the ciphertext and the wrapped, encrypted data key are stored together. To read later, KMS Decrypt unwraps the key, highlighted yellow. In black: the KMS key stays inside KMS and every use is logged in CloudTrail.](../images/security-devsecops-encryption-at-rest/1796026971834-959130154.png)

*The big data is encrypted locally with a data key. Only the small data key ever travels to KMS.*

This design has three practical benefits. Encryption is fast because bulk data never goes to KMS. Every decrypt is a KMS API call, so AWS CloudTrail shows who used the key and when. And revoking access to the KMS key instantly makes all the data it protects unreadable.

| Key option | Who controls it | When to use it |
|---|---|---|
| AWS owned key (SSE-S3, default) | AWS, invisible to you | Baseline for anything; on by default for new S3 objects since January 2023 |
| AWS managed key (aws/ebs, aws/rds) | AWS manages it, you can see its usage | Quick start, but you cannot change its policy or share snapshots across accounts |
| Customer managed KMS key | You: key policy, rotation, disabling | Regulated data, cross account sharing, audit evidence |
| Azure Key Vault and GCP Cloud KMS keys | You, in those clouds | The same idea under the names Azure and GCP use |

The questionnaire said "keys under your control", so Tejas needed a **customer managed key**. With automatic rotation on, KMS creates new key material on schedule (every 365 days by default, configurable from 90 to 2560 days) and keeps the old material so older data still decrypts.

---

## 3. Layers of Encryption at Rest

Encryption can happen at several layers. Lower layers are easier to turn on everywhere. Higher layers protect against more threats but need code changes.

![Layers of encryption at rest from top to bottom. Field level: the app encrypts fields such as an Aadhaar number or diagnosis. Database level: transparent data encryption in SQL Server and Oracle. Storage service: EBS, S3 and RDS encryption, highlighted yellow. Disk level: LUKS, BitLocker or drive hardware, highlighted yellow. At the bottom in black: key management with KMS, Azure Key Vault or Google Cloud KMS, which every layer depends on.](../images/security-devsecops-encryption-at-rest/1796026972752-26837403.png)

*Most teams start with the yellow layers and add field level encryption for the most sensitive fields.*

- **Disk level:** LUKS on Linux or BitLocker on Windows encrypts a whole block device. Good for self managed servers and laptops.
- **Storage service:** EBS, S3, RDS, Azure Storage and GCP disks encrypt for you, usually with one setting. This is where most cloud work happens.
- **Database level:** transparent data encryption (TDE) in SQL Server, Oracle and MySQL encrypts database files. Open source PostgreSQL has no built in TDE, so teams rely on the storage layer.
- **Field level:** the application encrypts specific columns before storing them, so even a database admin or a SQL injection sees ciphertext.

---

## 4. Auditing What Is Not Encrypted

Tejas started with a read only audit script. It needs only describe permissions.

```bash
#!/usr/bin/env bash
set -euo pipefail

REGION="${1:-ap-south-1}"

echo "EBS encryption by default:"
aws ec2 get-ebs-encryption-by-default --region "$REGION" --query EbsEncryptionByDefault --output text

echo "Unencrypted EBS volumes:"
aws ec2 describe-volumes --region "$REGION" \
  --filters Name=encrypted,Values=false \
  --query "Volumes[].[VolumeId,Size,State]" --output text

echo "RDS instances without storage encryption:"
aws rds describe-db-instances --region "$REGION" \
  --query "DBInstances[?StorageEncrypted==\`false\`].[DBInstanceIdentifier,AllocatedStorage]" --output text
```

*audit-encryption.sh. The backticks inside the JMESPath query mark the literal value false.*

The first run in ap-south-1 printed this (shortened). After the fix, the first line says `True` and both lists are empty.

```plaintext
EBS encryption by default:
False
Unencrypted EBS volumes:
vol-0c41e8a2b7d9f3561	100	in-use
vol-07ab3f5e9c2d18f40	50	in-use
vol-0f2e6d4c8b1a97035	200	available
RDS instances without storage encryption:
patients-db	1400
```

---

## 5. Turning It On With Terraform

The fix for new resources is a few lines of Terraform. One customer managed key, EBS encryption by default for the region, and S3 default encryption with that key.

```hcl
resource "aws_kms_key" "patient_data" {
  description             = "Encrypts patient data at rest"
  enable_key_rotation     = true
  rotation_period_in_days = 365
  deletion_window_in_days = 30
}

resource "aws_kms_alias" "patient_data" {
  name          = "alias/patient-data"
  target_key_id = aws_kms_key.patient_data.key_id
}

resource "aws_ebs_encryption_by_default" "on" {
  enabled = true
}

resource "aws_ebs_default_kms_key" "patient_data" {
  key_arn = aws_kms_key.patient_data.arn
}

resource "aws_s3_bucket" "reports" {
  bucket = "patient-reports-prod-ap-south-1"
}

resource "aws_s3_bucket_server_side_encryption_configuration" "reports" {
  bucket = aws_s3_bucket.reports.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.patient_data.arn
    }
    bucket_key_enabled = true
  }
}
```

*`bucket_key_enabled` makes S3 use a short lived bucket level key, which cuts KMS request costs sharply for busy buckets. `deletion_window_in_days` gives you 30 days to cancel an accidental key deletion.*

> **Note**
> 
> EBS encryption by default is a per region setting. It only affects volumes created after you turn it on. Existing unencrypted volumes stay unencrypted until you migrate them.

---

## 6. Migrating Existing Data

You cannot flip an existing EBS volume or RDS instance to encrypted in place. The pattern is always: snapshot, make an encrypted copy, restore from the copy. For RDS it looks like this.

```bash
aws rds create-db-snapshot \
  --db-instance-identifier patients-db \
  --db-snapshot-identifier patients-db-plain-0412

aws rds copy-db-snapshot \
  --source-db-snapshot-identifier patients-db-plain-0412 \
  --target-db-snapshot-identifier patients-db-enc-0412 \
  --kms-key-id alias/patient-data

aws rds restore-db-instance-from-db-snapshot \
  --db-instance-identifier patients-db-enc \
  --db-snapshot-identifier patients-db-enc-0412 \
  --db-subnet-group-name data-subnets
```

*Copying a snapshot with `--kms-key-id` produces an encrypted snapshot, and an instance restored from it is encrypted too. For EBS, `aws ec2 create-volume --snapshot-id ... --encrypted --kms-key-id alias/patient-data` does the same job.*

A 1.4 TB copy takes hours, and new consultations kept arriving meanwhile. So Tejas restored the encrypted instance a few days early, kept it in sync with AWS Database Migration Service, and cut the app over during a 1 AM Sunday window. Writes paused for 9 minutes.

---

## 7. Self Managed Servers and Kubernetes

#### LUKS on a Linux data disk

Outside managed cloud storage, for example on a bare metal server in a colocation rack, Linux uses LUKS through `cryptsetup`. This wipes the disk, so only run it on an empty volume.

```bash
sudo cryptsetup luksFormat --type luks2 /dev/nvme1n1
sudo cryptsetup open /dev/nvme1n1 pgdata
sudo mkfs.ext4 /dev/mapper/pgdata
sudo mount /dev/mapper/pgdata /var/lib/postgresql
lsblk -f /dev/nvme1n1
```

```plaintext
NAME       FSTYPE      FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
nvme1n1    crypto_LUKS 2           3f6c2a9e-8d41-4b7a-9c55-1e2f7a6b0d93
└─pgdata   ext4        1.0         a91d4c37-52e8-4f0b-b6a2-7c3e9d1f8a40   92.5G     1% /var/lib/postgresql
```

#### Kubernetes Secrets in etcd

Kubernetes Secrets are only base64 encoded, and on a self managed cluster etcd stores them unencrypted unless you configure it. Managed services such as EKS, AKS and GKE encrypt this data for you and let you bring your own KMS key. On your own control plane, pass this file to the API server with `--encryption-provider-config`.

```yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources:
      - secrets
    providers:
      - kms:
          apiVersion: v2
          name: aws-kms
          endpoint: unix:///var/run/kmsplugin/socket.sock
          timeout: 3s
      - identity: {}
```

*The first provider encrypts new writes through a KMS plugin. `identity` stays last so Secrets written before the change can still be read.*

```bash
kubectl get secrets -A -o json | kubectl replace -f -
sudo etcdctl \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  get /registry/secrets/default/db-pass --print-value-only | head -c 23; echo
```

*The first command rewrites every Secret so it is stored encrypted. The second reads the raw value from etcd on a control plane node.*

```plaintext
k8s:enc:kms:v2:aws-kms:
```

That prefix proves the value in etcd is encrypted by the KMS v2 provider. Without encryption you would see the Secret's fields in plain text.

---

## 8. Tejas's Three Weeks, Step by Step

1. **Audit:** run the script and list every unencrypted volume, database, bucket and backup.
2. **Create the key:** one customer managed KMS key for patient data, with rotation and a tight key policy.
3. **Stop new gaps:** turn on EBS encryption by default and S3 SSE-KMS with Bucket Keys through Terraform.
4. **Migrate volumes:** snapshot, create encrypted volumes, swap them in, one server at a time.
5. **Migrate RDS:** encrypted snapshot copy, restore, DMS sync, short cutover.
6. **Fix backups:** stop copying dumps to the office NAS and send them to an S3 bucket encrypted with the same key.
7. **Prove it:** export the audit output, the key policy and CloudTrail decrypt events for the questionnaire.

> 💡 **What changed for the business**
> 
> The second audit run printed True and two empty lists. Tejas answered the questionnaire with evidence instead of promises, and the hospital signed. India's Digital Personal Data Protection Act also expects reasonable security safeguards, and encryption is one of the measures its rules name, so the same work covered that too.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: encryption at rest protects storage and copies; it does nothing against valid but malicious queries.
- Reality: whoever can call KMS Decrypt can read the data, so the key policy is as important as the encryption.
- Reality: existing volumes and databases need a migration; the default setting only covers new ones.
- Reality: backups and snapshots need the same protection as the live data.

**❌ Cons**

- Myth: once the database is encrypted, SQL injection cannot leak data.
- Myth: turning on encryption is enough; who has key access does not matter.
- Myth: enabling EBS encryption by default encrypts every existing volume.
- Myth: only the production database needs encryption.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting or disabling a KMS key in use | Every volume, snapshot and backup under it becomes unreadable | Disable first, watch CloudTrail, and keep the deletion waiting period |
| Using the AWS managed key for shared snapshots | You cannot share those snapshots with another account | Use a customer managed key with a key policy for that account |
| Granting kms:* to app roles | Any compromised app can decrypt everything | Grant only kms:Decrypt and kms:GenerateDataKey on the specific key |
| Forgetting backups and exports | Plain dumps leak what the database protected | Encrypt backups with the same key policy and storage |
| Storing the LUKS passphrase next to the disk | The encryption protects nothing | Use a key manager, TPM or remote unlock |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does encryption at rest protect against? | Stolen media, leaked snapshots and backups; not valid sessions or SQL injection |
| What is envelope encryption? | Data key encrypts data, KMS key encrypts the data key, KMS key never leaves the service |
| How do you encrypt an existing unencrypted RDS instance? | Snapshot, copy with a KMS key, restore, cut over; it cannot be done in place |
| AWS managed vs customer managed key? | Control of key policy and rotation, cross account sharing, audit evidence |
| How are Kubernetes Secrets protected at rest? | EncryptionConfiguration with a KMS v2 provider, then rewrite existing Secrets |

#### A weak answer and a strong one

> We tick the encryption checkbox in AWS so our data is safe.

> Encryption at rest protects disks, snapshots and backups if they leak, but not a valid session, so I pair it with tight access control. In AWS I use a customer managed KMS key with rotation and a narrow key policy, turn on EBS encryption by default and S3 SSE-KMS with Bucket Keys, and migrate old resources through encrypted snapshot copies. Last year I moved a 1.4 TB unencrypted RDS database this way with a 9 minute cutover.

---

## 11. Try This Today

About 30 minutes, and it fits in the AWS free tier if you clean up afterwards. A customer managed KMS key costs a small monthly fee, so you can use the AWS managed key for this exercise.

- **Check the default:** run `aws ec2 get-ebs-encryption-by-default --region ap-south-1`.
- **Create a plain volume:** make a 1 GiB gp3 volume with encryption off, then list it with the `Name=encrypted,Values=false` filter.
- **Encrypt it:** snapshot it, then create a new volume from the snapshot with `--encrypted`, and compare the two volumes' `Encrypted` field.
- **Look at S3:** upload a file to a test bucket and run `aws s3api head-object` to see the `ServerSideEncryption` field.
- **Clean up:** delete the volumes, the snapshot and the bucket.

---

## 12. Key Takeaways

- Encryption at rest keeps disks, snapshots and backups unreadable without the key, but valid sessions still see plaintext.
- Cloud services use envelope encryption: data keys encrypt data, and a KMS key that never leaves KMS encrypts the data keys.
- Use customer managed keys with rotation and a narrow key policy for sensitive data.
- Default settings cover only new resources; existing volumes and databases need an encrypted snapshot copy.
- Do not forget backups, exports and Kubernetes Secrets in etcd.
- Next up is **Encryption in Transit**, which protects the same data while it moves between users, services and databases.
