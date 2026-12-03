# Versioning

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-versioning

Advik was a DevOps engineer at a digital lending startup in Pune. Every loan application came with KYC documents: a PAN card scan, bank statements and a selfie, all stored in one S3 bucket. By March the bucket held 3.2 lakh files, about 410 GB, and the loan team checked them every day before money went out.

One night a cleanup job meant to remove temporary uploads ran with an empty variable. The command was `aws s3 rm "s3://lendwise-kyc-prod/${TMP_PREFIX}" --recursive`, and with `TMP_PREFIX` empty it deleted the entire bucket's contents in 11 minutes. Versioning was off. There was no backup. For the next two weeks the support team called 18,000 customers to upload documents again, and loan disbursals slowed to a crawl.

The same command on a bucket with versioning turned on would have cost Advik about 20 minutes and zero customer calls. This lesson shows why, and how to set it up so the next mistake is a small one.

![Map of this topic. A black header node, S3 Versioning, points to six parts. Version IDs, where every write is kept. Bucket states, off, on and suspended. Delete markers, a delete that hides instead of erasing. Undo a mistake, restore in minutes. Advik's bad night, 3.2 lakh files gone. And interview questions, what they really ask.](../images/aws-versioning/1796033752991-205465125.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What S3 Versioning Is

> 💡 **In one line**
> 
> S3 Versioning is a bucket setting that keeps every version of every object, giving each write its own version ID, so an overwrite or delete adds a new version on top instead of destroying the old data.

Without versioning, a key like `customers/LW-48213/pan.pdf` points to exactly one object. Upload a new file to the same key and the old one is gone. Delete it and it is gone for good.

With versioning, the key points to a stack of versions. The newest one is the **current version** and is what a normal GET returns. Everything below it is a **noncurrent version**, still stored, still billed and still readable if you ask for it by version ID. Versioning is also the base for other S3 features: replication and S3 Object Lock both need it.

---

## 2. The Three Bucket States

A bucket is always in one of three states, and the order matters.

![Bucket versioning states. Unversioned, the default, where objects have version ID null, leads to Enabled, highlighted in yellow, where every write gets an ID. Enabled can be suspended, which leads to Suspended, where new writes get ID null. Suspended can be enabled again. From Suspended, a black node says old versions stay and there is no way back to unversioned.](../images/aws-versioning/1796033758349-419918264.png)

*Once versioning has been enabled, a bucket can never return to unversioned.*

| State | What a new write does | What happens to old versions |
|---|---|---|
| Unversioned (default) | Replaces the object; version ID is null | There are none |
| Enabled | Adds a new version with a unique ID | All kept as noncurrent versions |
| Suspended | Writes a version with ID null, replacing any earlier null version | Versions made while enabled are kept |

Objects that existed before you enabled versioning keep the version ID `null`. They are protected from then on, because the next overwrite pushes the null version down the stack instead of replacing it.

---

## 3. Turning It On

These commands use the AWS CLI v2 with Advik's bucket; use your own name. First check the current state.

```bash
aws s3api get-bucket-versioning --bucket lendwise-kyc-prod
```

*If versioning was never enabled, this prints nothing at all.*

```bash
aws s3api put-bucket-versioning --bucket lendwise-kyc-prod --versioning-configuration Status=Enabled
aws s3api get-bucket-versioning --bucket lendwise-kyc-prod
```

*Enable versioning, then confirm it. `Status=Suspended` is the only other value you can set later.*

```plaintext
{
    "Status": "Enabled"
}
```

In Terraform, versioning is its own resource in AWS provider version 4 and later, not an argument on the bucket.

```hcl
resource "aws_s3_bucket" "kyc" {
  bucket = "lendwise-kyc-prod"
}

resource "aws_s3_bucket_versioning" "kyc" {
  bucket = aws_s3_bucket.kyc.id

  versioning_configuration {
    status = "Enabled"
  }
}
```

---

## 4. Overwrites, Deletes and Delete Markers

Here is what happens to one customer's PAN scan as it is uploaded, replaced and then deleted by a careless script.

![Life of one versioned object in two rows. First row: PUT pan.pdf creates version 3HL4k, which is current. A second PUT makes Lk9Qa current while 3HL4k is kept below it. A plain DELETE with no version ID, highlighted in yellow, puts a delete marker on top. Second row: a GET on pan.pdf now returns 404 because the marker is the latest version. Deleting the marker by its version ID, highlighted in yellow, makes Lk9Qa current again, and the black final node says the file is back.](../images/aws-versioning/1796033754716-912240841.png)

*A plain delete only adds a marker. Remove the marker and the object comes back.*

A **delete marker** is a tiny placeholder version with no data. When it is the latest version, S3 acts as if the object does not exist: a GET returns 404 and normal listings skip the key. The real data is still there underneath.

That is exactly what Advik's empty variable command would have done on a versioned bucket: 3.2 lakh delete markers, each one sitting on top of a file that was still safe underneath. `aws s3 rm` never sends a version ID, so even with `--recursive` it can only hide objects in a versioned bucket, never destroy their versions.

```bash
aws s3api head-object --bucket lendwise-kyc-prod --key customers/LW-48213/pan.pdf
```

```plaintext
An error occurred (404) when calling the HeadObject operation: Not Found
```

To see what is really stored, list the versions. The query keeps only the fields that matter.

```bash
aws s3api list-object-versions --bucket lendwise-kyc-prod --prefix customers/LW-48213/pan.pdf --query '{Versions: Versions[].{Id: VersionId, Latest: IsLatest, Size: Size}, Markers: DeleteMarkers[].{Id: VersionId, Latest: IsLatest}}'
```

```plaintext
{
    "Versions": [
        {
            "Id": "Lk9QaR2vT7mXcB1nE4pW0sYd8HjU3fGi",
            "Latest": false,
            "Size": 191488
        },
        {
            "Id": "3HL4kqtJlcpXroDTDmJ0rmSpXd3dIbrH",
            "Latest": false,
            "Size": 184320
        }
    ],
    "Markers": [
        {
            "Id": "q8ZtWnM4cE7rYb2KpL6vA1dJx9HsG0fU",
            "Latest": true
        }
    ]
}
```

> **Note**
> 
> A delete that names a version ID is different. `aws s3api delete-object --key ... --version-id ...` permanently removes that one version, with no marker and no undo. That is the permission you guard most carefully.

---

## 5. Getting Data Back

There are three ways to recover, depending on what went wrong.

| What happened | How to recover | Command |
|---|---|---|
| Object was deleted | Delete the delete marker | delete-object with the marker's --version-id |
| Object was overwritten with bad data | Copy the good old version on top | copy-object with ?versionId= in --copy-source |
| You only need to look at an old version | Download that version | get-object with --version-id |

```bash
aws s3api delete-object --bucket lendwise-kyc-prod --key customers/LW-48213/pan.pdf --version-id q8ZtWnM4cE7rYb2KpL6vA1dJx9HsG0fU
```

*Removing the delete marker brings the object back.*

```plaintext
{
    "DeleteMarker": true,
    "VersionId": "q8ZtWnM4cE7rYb2KpL6vA1dJx9HsG0fU"
}
```

```bash
aws s3api copy-object --bucket lendwise-kyc-prod --key customers/LW-48213/pan.pdf --copy-source 'lendwise-kyc-prod/customers/LW-48213/pan.pdf?versionId=3HL4kqtJlcpXroDTDmJ0rmSpXd3dIbrH'
```

*Copying an older version on top makes it the new current version. History is kept, nothing is deleted.*

For thousands of files, Advik keeps this script in the team's runbook. It finds every delete marker that is currently on top under a prefix and removes it.

```bash
#!/usr/bin/env bash
set -euo pipefail

BUCKET="${1:?usage: undelete.sh BUCKET PREFIX}"
PREFIX="${2:?usage: undelete.sh BUCKET PREFIX}"

aws s3api list-object-versions \
  --bucket "$BUCKET" \
  --prefix "$PREFIX" \
  --query 'DeleteMarkers[?IsLatest].[Key,VersionId]' \
  --output text |
while IFS=$'\t' read -r key version_id; do
  [ "$key" = "None" ] && continue
  aws s3api delete-object --bucket "$BUCKET" --key "$key" --version-id "$version_id" > /dev/null
  echo "restored $key"
done
```

*undelete.sh: the CLI pages through every version for you. Run it with the bucket and the exact prefix that was deleted.*

Four months after the bad night, an intern's report script ran `aws s3 rm` on `statements/2026/` by mistake and 12,000 bank statements vanished from the loan dashboard. This time Advik ran `./undelete.sh lendwise-kyc-prod statements/2026/`. About 20 minutes later every file was back, and not a single customer got a call.

---

## 6. Locking Down the Undo Button

Versioning protects you from a careless delete, not from someone who deletes versions on purpose. Advik added two guards for the KYC bucket.

- **A bucket policy:** denies `s3:DeleteObjectVersion` and `s3:PutBucketVersioning` to everyone except a break glass role, so no app or script can wipe history or suspend versioning.
- **MFA Delete:** an optional setting that demands an MFA code to permanently delete a version or change the versioning state. Only the root user can turn it on, and only through the CLI or API.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ProtectVersionHistory",
      "Effect": "Deny",
      "Principal": "*",
      "Action": ["s3:DeleteObjectVersion", "s3:PutBucketVersioning"],
      "Resource": [
        "arn:aws:s3:::lendwise-kyc-prod",
        "arn:aws:s3:::lendwise-kyc-prod/*"
      ],
      "Condition": {
        "ArnNotEquals": {
          "aws:PrincipalArn": "arn:aws:iam::123456789012:role/kyc-break-glass"
        }
      }
    }
  ]
}
```

*A Deny with ArnNotEquals blocks history deletion for every principal except the break glass role.*

For data that law or an auditor says must not be deleted for a fixed time, use S3 Object Lock, which builds on versioning and can block deletes even for administrators.

---

## 7. What Versioning Costs

Every version is a full object and is billed like one. A 2 MB file overwritten 50 times is 100 MB of storage. Delete markers are tiny, but a bucket with millions of them makes listings slow.

Advik checked the bill a month after enabling versioning. Most KYC files are written once, so storage grew only 6%. A logs bucket that rewrote the same keys every hour was a different story; its storage tripled in three weeks. The fix is a lifecycle rule that expires noncurrent versions after a set number of days, which is exactly the next topic.

> 💡 **The right mental model**
> 
> Versioning is an undo button, not a backup. It lives in the same bucket, the same account and the same Region. Pair it with replication or AWS Backup to another account when the data truly matters.

---

## 8. Common Myths

**✅ Pros**

- Reality: a plain delete only adds a delete marker; the data stays until a version is deleted by ID.
- Reality: once enabled, versioning can only be suspended, never turned fully off.
- Reality: every noncurrent version is billed as a full object, so set lifecycle rules.
- Reality: versioning lives inside one bucket; a deleted bucket or compromised account needs a copy elsewhere.

**❌ Cons**

- Myth: deleting an object in a versioned bucket removes the data.
- Myth: you can switch versioning off again whenever you like.
- Myth: old versions are free because only changes are stored.
- Myth: versioning is a complete backup strategy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Enabling versioning after the incident | Data deleted before that is gone | Enable it when the bucket is created, in Terraform |
| Scripts with unchecked variables in S3 paths | An empty prefix targets the whole bucket | Use ${VAR:?} so the script stops if it is empty |
| No lifecycle rule for noncurrent versions | Storage quietly doubles or triples | Expire noncurrent versions after 30 to 90 days |
| Giving apps s3:DeleteObjectVersion | A bug can permanently delete history | Deny it in the bucket policy except for a break glass role |
| Suspending versioning to save money | New writes overwrite the null version again | Keep it enabled and control cost with lifecycle rules |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is S3 versioning? | Every write gets a version ID, older versions are kept, current vs noncurrent |
| What happens when you delete a versioned object? | A delete marker is added; GET returns 404; data is still there |
| How do you restore a deleted object? | Delete the delete marker by version ID, or copy an old version on top |
| Can you disable versioning? | Only suspend it; existing versions stay; new writes get version ID null |
| How do you control its cost? | Lifecycle rules to expire noncurrent versions and clean up delete markers |

#### A weak answer and a strong one

> Versioning keeps old copies of files so you can get them back if something goes wrong.

> Versioning gives each write its own version ID. A plain delete only adds a delete marker, so I recover by deleting the marker, and I recover a bad overwrite by copying the old version on top. It can only be suspended, not turned off. I pair it with a lifecycle rule for noncurrent versions and a bucket policy that denies DeleteObjectVersion to apps. Once I restored 12,000 deleted statements in about 20 minutes with a script that removed the delete markers.

---

## 11. Try This Today

Everything here fits in the AWS Free Tier and takes about 15 minutes.

1. Create a bucket with `aws s3 mb s3://yourname-versions-lab --region ap-south-1` and enable versioning.
2. Upload `notes.txt`, change one line and upload it again to the same key.
3. Run `list-object-versions` and find the two version IDs.
4. Run `aws s3 rm s3://yourname-versions-lab/notes.txt`, then try to download it and see the 404.
5. List versions again, delete the delete marker by its version ID, and download the file.
6. Clean up by deleting every version by ID, then the bucket. `aws s3 rb --force` alone does not remove old versions.

---

## 12. Key Takeaways

- Versioning keeps every version of every object, each with its own version ID.
- A plain delete adds a delete marker; removing the marker restores the object.
- A bucket can be unversioned, enabled or suspended, and never returns to unversioned.
- Protect history with a bucket policy, MFA Delete or Object Lock, and remember versioning is not a backup.
- Advik's next mistake cost 20 minutes instead of two weeks, because versioning was on.
- Next up is **Lifecycle Rules**, which move objects to cheaper storage classes and expire old versions automatically.
