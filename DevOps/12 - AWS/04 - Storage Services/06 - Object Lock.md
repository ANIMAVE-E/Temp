# Object Lock

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-object-lock

Esha was a platform engineer at a payroll software company in Bengaluru with about 1,800 business customers. Every night at 2 AM a job dumped the PostgreSQL database, about 4.2 GB compressed, into an S3 bucket called `payroll-db-backups`. Versioning was on, and Esha felt safe. If someone deleted a backup, the old version would still be there.

Then an access key leaked from a test script pushed to a public GitHub repository. The key belonged to an automation user with `s3:*` on the backup bucket. Within 40 minutes an attacker listed every object version and deleted all of them, one version ID at a time: 11 months of backups, about 1.3 TB, gone. Versioning did not help, because deleting a specific version is a permanent delete. The production database survived, but for 3 days the company had no backup at all, and the board asked Esha one question: how do we make sure no key, not even an admin key, can ever do that again?

The answer was S3 Object Lock. This lesson shows how Esha used it.

![Map of this topic. A black header node, S3 Object Lock, points to six parts. Write once, read many, versions that cannot be deleted. Two modes, Governance and Compliance. Turning it on with the CLI and Terraform. Locking and checking, with retention and legal hold. Esha's backups after the key leak. And interview questions, what they really ask.](../images/aws-object-lock/1796033022119-894860208.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Object Lock Is

> 💡 **In one line**
> 
> S3 Object Lock stores object versions in a write once, read many (WORM) way, so a locked version cannot be overwritten or deleted until its retain until date passes or its legal hold is removed, no matter what permissions the caller has.

Object Lock works on **object versions**, so it needs versioning on the bucket. A plain `DELETE` without a version ID still works and adds a delete marker, which hides the object from normal listings. But the locked version underneath stays, and you can bring it back by removing the marker. What Object Lock blocks is the dangerous call: deleting or overwriting a specific locked version.

There is no extra charge for Object Lock itself. You pay for the storage of the versions you keep, which is exactly what you wanted to keep anyway.

---

## 2. Retention Modes and Legal Hold

A version can be protected in three ways. Two are retention modes with an end date, and one is a legal hold with no end date.

|  | Governance mode | Compliance mode | Legal hold |
|---|---|---|---|
| Protects until | The retain until date | The retain until date | Someone turns it off |
| Who can delete early | Users with s3:BypassGovernanceRetention who send the bypass header | Nobody, not even the root user | Nobody until the hold is removed |
| Can the date be shortened | Yes, with the bypass permission | No, it can only be extended | Not applicable, there is no date |
| Permission to set it | s3:PutObjectRetention | s3:PutObjectRetention | s3:PutObjectLegalHold |
| Good for | Testing, internal safety nets, most backups | Regulated records, ransomware proof backups | Audits, lawsuits, investigations |

Retention and legal hold are independent. A version can have both, and it stays protected until both are cleared. Legal hold is handy when an investigation starts and you need to freeze specific files for an unknown length of time.

> **Note**
> 
> Compliance mode really means it. If you put a 10 year Compliance lock on 50 TB by mistake, AWS support cannot remove it. The storage bill runs for 10 years or until the account is closed. Practise with Governance mode and short periods.

---

## 3. How S3 Decides Whether a Delete Is Allowed

When a request tries to delete or overwrite a specific version, S3 runs through these checks.

![Decision flow from top to bottom. A request deletes a version using its version ID. First check, highlighted: is a legal hold on? If yes, the answer is AccessDenied. If there is no hold, the next highlighted check asks whether the retain until date has passed; if yes, the delete is allowed. If the version is still retained, S3 looks at which mode is set on this version. In Governance mode the delete is allowed only with the bypass permission and the bypass header. In Compliance mode, shown in black, the delete is denied for everyone, including the root user.](../images/aws-object-lock/1796033022956-974131793.png)

*Legal hold first, then the date, then the mode. Compliance is the only path with no way around it.*

- **Retain until date:** stored on each version. When it passes, the version becomes a normal version again and can be deleted.
- **Default retention:** a bucket setting that stamps a mode and a period on every new version automatically, so nobody has to remember.
- **Explicit retention:** set on one version with `put-object-retention`. It overrides the bucket default for that version.

---

## 4. Turning Object Lock On

Esha built a fresh bucket for the backups, in the same Mumbai Region.

1. Create the bucket with Object Lock enabled, which also turns on versioning.
2. Set a default retention rule: Compliance mode, 35 days.
3. Read the configuration back to confirm it.
4. Point the backup job at the new bucket and check the lock on the first backup.

```bash
aws s3api create-bucket --bucket payroll-db-backups-locked --region ap-south-1 \
  --create-bucket-configuration LocationConstraint=ap-south-1 \
  --object-lock-enabled-for-bucket
aws s3api put-object-lock-configuration --bucket payroll-db-backups-locked \
  --object-lock-configuration '{"ObjectLockEnabled":"Enabled","Rule":{"DefaultRetention":{"Mode":"COMPLIANCE","Days":35}}}'
aws s3api get-object-lock-configuration --bucket payroll-db-backups-locked
```

*Outside us-east-1, create-bucket needs a LocationConstraint. A default rule takes Days or Years, never both. The output below is from the last command.*

```plaintext
{
    "ObjectLockConfiguration": {
        "ObjectLockEnabled": "Enabled",
        "Rule": {
            "DefaultRetention": {
                "Mode": "COMPLIANCE",
                "Days": 35
            }
        }
    }
}
```

Since late 2023 you can also enable Object Lock on an existing bucket, as long as versioning is already on, using the same `put-object-lock-configuration` call. Either way it is one way. Once enabled, Object Lock cannot be turned off and versioning can no longer be suspended. Default retention also applies only to versions written after the rule exists. To lock objects already in a bucket, use an S3 Batch Operations job with the Object Lock retention operation.

#### The same bucket in Terraform

```hcl
resource "aws_s3_bucket" "backups" {
  bucket              = "payroll-db-backups-locked"
  object_lock_enabled = true
}

resource "aws_s3_bucket_object_lock_configuration" "backups" {
  bucket = aws_s3_bucket.backups.id

  rule {
    default_retention {
      mode = "COMPLIANCE"
      days = 35
    }
  }
}
```

*object_lock_enabled on the bucket turns the feature on; the separate resource sets the default rule.*

---

## 5. Locking, Checking and Holding Objects

After the first night, Esha checked the backup. `head-object` shows the lock fields on any version.

```bash
aws s3api head-object --bucket payroll-db-backups-locked \
  --key daily/payroll-2026-11-28.sql.gz
```

```plaintext
{
    "AcceptRanges": "bytes",
    "LastModified": "2026-11-28T20:30:11+00:00",
    "ContentLength": 4509715660,
    "ETag": "\"9b2cf535f27731c974343645a3985328-538\"",
    "VersionId": "3HL4kqtJlcpXroDTDmJ.rmSpXd3dIbrHY",
    "ContentType": "application/gzip",
    "ServerSideEncryption": "AES256",
    "ObjectLockMode": "COMPLIANCE",
    "ObjectLockRetainUntilDate": "2027-01-02T20:30:11.402000+00:00"
}
```

The upload finished at 20:30 UTC, which is 2 AM in India, and the default rule added exactly 35 days. Then Esha tried the attack on purpose, using an admin role, deleting that exact version.

```bash
aws s3api delete-object --bucket payroll-db-backups-locked \
  --key daily/payroll-2026-11-28.sql.gz \
  --version-id 3HL4kqtJlcpXroDTDmJ.rmSpXd3dIbrHY
```

```plaintext
An error occurred (AccessDenied) when calling the DeleteObject operation: Access Denied because object protected by object lock.
```

#### Explicit retention and legal hold

```bash
aws s3api put-object-retention --bucket hr-exports --key 2026/q3/salaries.csv \
  --retention '{"Mode":"GOVERNANCE","RetainUntilDate":"2027-06-30T00:00:00Z"}'
aws s3api put-object-legal-hold --bucket hr-exports --key 2026/q3/salaries.csv \
  --legal-hold Status=ON
aws s3api get-object-legal-hold --bucket hr-exports --key 2026/q3/salaries.csv
```

*Without --version-id these calls act on the current version. hr-exports is another bucket with Object Lock enabled.*

```plaintext
{
    "LegalHold": {
        "Status": "ON"
    }
}
```

In Governance mode, someone with the bypass permission can still remove a version early with `--bypass-governance-retention`. That is useful in testing, and dangerous if every admin has it.

---

## 6. Keeping Governance Mode Honest

Governance mode is only as strong as the list of people who hold `s3:BypassGovernanceRetention`. A broad policy like `s3:*` quietly includes it. Esha added an explicit deny to the bucket policy so only a break glass role could bypass.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "OnlyBreakGlassCanBypass",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:BypassGovernanceRetention",
      "Resource": "arn:aws:s3:::hr-exports/*",
      "Condition": {
        "ArnNotEquals": {
          "aws:PrincipalArn": "arn:aws:iam::111122223333:role/break-glass-storage"
        }
      }
    }
  ]
}
```

*An explicit deny beats any allow, so even an admin with s3:* cannot bypass unless they use the break glass role.*

| Choose | When |
|---|---|
| Governance | You want strong protection but may need a controlled way to fix mistakes |
| Compliance | Records must survive any human, including the account owner, for a fixed period |
| Legal hold | You must freeze specific versions with no known end date |
| No lock, versioning only | Data you are happy to recover from accidents but not from attackers |

---

## 7. Esha's Backup Bucket, Rebuilt

The final design stacked several layers, so no single mistake or stolen key could wipe the backups again.

![Two rows. First row from left to right: versioning keeps every version. Object Lock, highlighted, in Compliance mode for 35 days. Default retention, highlighted, applies to every new backup. Second row: a lifecycle rule cleans up versions after day 35. A second copy is replicated to a locked bucket in another account. The final outcome, in black, is the drill result: AccessDenied.](../images/aws-object-lock/1796033023828-867753357.png)

*Each layer covers a different failure: accidents, stolen keys, a lost account and runaway storage costs.*

- **35 days, not forever:** a lifecycle rule expires each backup after 35 days and permanently removes the old version a day later. Lifecycle cannot remove a version that is still locked, so it only cleans up once the lock ends.
- **A second locked copy:** replication sends each backup to a bucket in a separate backup account, which has its own Object Lock.
- **A drill every quarter:** a test admin role tries to delete a locked version and the team checks for AccessDenied.

Three months later, the security team ran a red team exercise with a stolen admin key. The attacker could add delete markers, which made the bucket look empty in the console, but every `DeleteObject` call with a version ID returned AccessDenied. Esha removed the markers in 10 minutes and all 35 days of backups were back. Even with the second copy, storage cost less than before, because 35 daily backups of 4.2 GB is under 150 GB per copy against the old 1.3 TB.

> 💡 **What changed**
> 
> Before, the backups were protected by permissions, and permissions can be stolen. After, they were protected by time. Until the retain until date passes, S3 refuses the delete no matter who asks.

---

## 8. Common Myths

**✅ Pros**

- Reality: versioning alone does not stop anyone with permission from deleting specific versions.
- Reality: a locked object can still get a delete marker; the locked version underneath survives.
- Reality: Compliance mode cannot be lifted by AWS support or the root user.
- Reality: Object Lock can now be enabled on an existing versioned bucket.

**❌ Cons**

- Myth: versioning already makes my backups ransomware proof.
- Myth: Object Lock hides the object from every delete request.
- Myth: if I lock something by mistake, support can unlock it.
- Myth: Object Lock only works on buckets created with it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Testing with Compliance mode | Test files stay locked and billed for years | Test with Governance mode and 1 day |
| Using Years when Days was meant | A 35 year lock instead of 35 days | Read the config back with get-object-lock-configuration |
| Expecting default retention on old objects | Existing files stay unlocked | Run a Batch Operations retention job |
| Giving s3:* to automation users | They can bypass Governance mode | Deny s3:BypassGovernanceRetention except a break glass role |
| No lifecycle rule | Locked versions pile up and costs grow | Expire noncurrent versions after the lock ends |

---

## 10. Interview Questions on This Topic

Object Lock shows up in interviews about backups, ransomware and regulated data.

| Question | What a strong answer includes |
|---|---|
| What is S3 Object Lock? | WORM on object versions, needs versioning, retain until date or legal hold |
| Governance vs Compliance? | Bypass permission and header vs nobody including root, date can only be extended |
| What is a legal hold? | Lock with no end date, s3:PutObjectLegalHold, independent of retention |
| Can a locked object be deleted? | A delete marker yes, the locked version no until expiry |
| How do you make backups ransomware resistant? | Object Lock Compliance, default retention, cross account copy, lifecycle after the lock |

#### A weak answer and a strong one

> Object Lock stops people from deleting files in S3.

> Object Lock is WORM storage on S3 object versions. Governance mode lets a tightly controlled role bypass with s3:BypassGovernanceRetention; Compliance mode blocks everyone, including root, until the retain until date. Legal hold freezes a version with no end date. For backups I use Compliance with a 35 day default, a lifecycle rule for after the lock, and a locked copy in another account. After a leaked key wiped one bucket, that design turned the same attack into AccessDenied.

The strong answer names both modes and what makes them different, adds legal hold, and shows a real design rather than a definition.

---

## 11. Try This Today

This takes about 20 minutes and costs nothing with a tiny text file. Use Governance mode only.

- **Create:** a bucket with Object Lock enabled in the console or with `--object-lock-enabled-for-bucket`.
- **Lock:** upload a small file, then set `GOVERNANCE` retention until tomorrow with `put-object-retention`.
- **Attack:** try `delete-object` with the version ID and read the AccessDenied error. Then delete without a version ID and see the delete marker.
- **Clean up:** delete the version with `--bypass-governance-retention`, or wait a day, then delete the bucket.

---

## 12. Key Takeaways

- Object Lock makes object versions write once, read many until a date passes or a legal hold is removed.
- Governance mode can be bypassed with a special permission; Compliance mode cannot be bypassed by anyone.
- Legal hold has no end date and works alongside retention.
- Delete markers still work, but locked versions underneath survive and can be restored.
- Strong backups combine Object Lock, default retention, lifecycle after the lock and a locked copy in another account.
- Next up is **Presigned URLs**, which let users upload or download a private S3 object for a short time without any AWS credentials of their own.
