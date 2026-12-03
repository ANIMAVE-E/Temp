# KMS

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-kms

Esha was a DevOps engineer at a digital lending company in Gurugram. Every loan application came with KYC documents, and 1.2 lakh of them sat in an S3 bucket encrypted with a customer managed key in AWS KMS. One Monday a teammate ran a cost cleanup. The script found 14 KMS keys that "looked unused", each costing $1 a month, and scheduled all of them for deletion with the shortest waiting period, 7 days.

On Thursday at 11 AM the loan operations team could not open a single document. The disbursal app threw access errors, 600 applications were stuck, and 40 people sat idle. Esha traced the error to one KMS key in the *PendingDeletion* state with four days left. If that timer ran out, every one of those 1.2 lakh files would become unreadable forever. Not even AWS Support can bring a deleted KMS key back.

The fix took two commands. Understanding why it happened, and making sure it never happens again, is what this lesson is about.

![Map of this topic. A black header node, KMS, points to six parts in a dashed box. What KMS is, keys you never see. Key policies, who may use a key. Three kinds of keys, owned, managed and yours. Rotation and deletion, Esha's near miss. Envelope encryption, data keys do the work. Interview questions, what they really ask.](../images/aws-kms/1796033726636-76612143.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What KMS Is

> 💡 **In one line**
> 
> AWS Key Management Service (KMS) creates and stores encryption keys inside hardware security modules, and lets AWS services and your own code encrypt and decrypt data with those keys through API calls, without the key material ever leaving KMS.

You never download a KMS key. You send data or a request to KMS, KMS does the cryptography inside its FIPS validated hardware, and you get the result back. Every use of a key is an API call, which means every use is checked against permissions and recorded in **CloudTrail**.

S3, EBS, RDS, DynamoDB, Secrets Manager, Lambda environment variables and most other AWS services encrypt data at rest with KMS. KMS keys are **regional**: a key in `ap-south-1` cannot decrypt data in `ap-south-2` unless you use a multi Region key.

---

## 2. Three Kinds of KMS Keys

|  | AWS owned key | AWS managed key | Customer managed key |
|---|---|---|---|
| Who creates it | AWS, shared across accounts | AWS, in your account, when a service needs it | You |
| Name you see | Not visible in your account | aws/s3, aws/ebs, aws/rds | Any alias, like alias/loan-docs |
| Monthly cost | Free | No monthly fee, requests billed | $1 per key per month, requests billed |
| You control the policy | No | No, read only | Yes, fully |
| Rotation | Managed by AWS | Every year, automatically | Optional, 90 to 2560 days, or on demand |
| Can you delete it | No | No | Yes, after a 7 to 30 day wait |

Requests cost $0.03 per 10,000 for symmetric keys, and the first 20,000 requests each month are free. For anything regulated, like the KYC files Esha looked after, teams pick **customer managed keys** because only those let you write the key policy, share the key with other accounts and audit exactly who used it.

---

## 3. Envelope Encryption, the Core Idea

KMS can encrypt at most 4 KB of data directly. A 5 MB PDF cannot be sent to KMS. Instead, services use **envelope encryption**: KMS hands out a fresh **data key**, the data key encrypts the file locally, and the data key itself is stored encrypted under the KMS key.

![Envelope encryption in two rows. Top row: the app calls GenerateDataKey, the KMS key, shown in black, never leaves KMS, and KMS returns two copies of the data key, one plain and one encrypted, highlighted in yellow. Bottom row: the app encrypts the file with the plain data key, then forgets the plain key by wiping it from memory, and finally stores the encrypted file together with the encrypted data key, highlighted in yellow.](../images/aws-kms/1796033728949-415733369.png)

*The KMS key only ever encrypts small data keys. The data keys encrypt the actual files.*

```bash
aws kms generate-data-key \
  --key-id alias/loan-docs \
  --key-spec AES_256
```

*Ask KMS for a 256 bit AES data key.*

```plaintext
{
    "CiphertextBlob": "AQIDAHh2Rk9vT1...trimmed...Qk1lWnE5dz09",
    "Plaintext": "q8V1Jx0b6m3T9pZcF2wR4nY7kLs8dHuE1aGvXoN5tQ0=",
    "KeyId": "arn:aws:kms:ap-south-1:111122223333:key/1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d"
}
```

To read the file later, the app sends only the `CiphertextBlob` to KMS, gets the plain data key back and decrypts locally. This is why losing a KMS key is so serious: every encrypted data key wrapped by it becomes useless, and with them all the data.

---

## 4. Creating and Using a Key with the CLI

```bash
aws kms create-key \
  --description "Loan documents in S3" \
  --tags TagKey=team,TagValue=lending
```

*Creates a symmetric encryption key, the default and most common type.*

```plaintext
{
    "KeyMetadata": {
        "AWSAccountId": "111122223333",
        "KeyId": "1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d",
        "Arn": "arn:aws:kms:ap-south-1:111122223333:key/1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d",
        "CreationDate": "2026-11-30T11:02:14.271000+05:30",
        "Enabled": true,
        "Description": "Loan documents in S3",
        "KeyUsage": "ENCRYPT_DECRYPT",
        "KeyState": "Enabled",
        "Origin": "AWS_KMS",
        "KeyManager": "CUSTOMER",
        "CustomerMasterKeySpec": "SYMMETRIC_DEFAULT",
        "KeySpec": "SYMMETRIC_DEFAULT",
        "EncryptionAlgorithms": [
            "SYMMETRIC_DEFAULT"
        ],
        "MultiRegion": false
    }
}
```

```bash
KEY_ID=1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d
aws kms create-alias --alias-name alias/loan-docs --target-key-id "$KEY_ID"
aws kms enable-key-rotation --key-id "$KEY_ID" --rotation-period-in-days 365
aws kms get-key-rotation-status --key-id "$KEY_ID"
```

*Give the key a readable alias, turn on yearly rotation and confirm it.*

```plaintext
{
    "KeyRotationEnabled": true,
    "KeyId": "arn:aws:kms:ap-south-1:111122223333:key/1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d",
    "RotationPeriodInDays": 365,
    "NextRotationDate": "2027-11-30T11:05:40+05:30"
}
```

#### Encrypt and decrypt a small secret

```bash
aws kms encrypt --key-id alias/loan-docs \
  --plaintext fileb://webhook-token.txt \
  --query CiphertextBlob --output text | base64 --decode > webhook-token.enc

aws kms decrypt --ciphertext-blob fileb://webhook-token.enc \
  --query Plaintext --output text | base64 --decode
```

*fileb:// sends raw bytes. Decrypt needs no key ID for symmetric keys, because the ciphertext already records which key made it.*

---

## 5. Key Policies: Who May Use a Key

Every KMS key has exactly one **key policy**, a resource policy attached to the key. Unlike most AWS resources, IAM policies alone cannot grant access to a key. The key policy must allow it, either directly or by trusting the account so that IAM policies take effect.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "EnableIAMPolicies",
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::111122223333:root" },
      "Action": "kms:*",
      "Resource": "*"
    },
    {
      "Sid": "AppCanUseKey",
      "Effect": "Allow",
      "Principal": { "AWS": "arn:aws:iam::111122223333:role/loan-app" },
      "Action": ["kms:Decrypt", "kms:GenerateDataKey", "kms:DescribeKey"],
      "Resource": "*"
    },
    {
      "Sid": "OnlySecurityCanDelete",
      "Effect": "Deny",
      "Principal": { "AWS": "*" },
      "Action": ["kms:ScheduleKeyDeletion", "kms:DisableKey"],
      "Resource": "*",
      "Condition": {
        "ArnNotEquals": {
          "aws:PrincipalArn": "arn:aws:iam::111122223333:role/security-admin"
        }
      }
    }
  ]
}
```

*key-policy.json. Resource is always * in a key policy, because it means this key.*

- **EnableIAMPolicies:** trusts the account, so IAM policies in it can grant KMS permissions. Remove it and only the key policy decides.
- **AppCanUseKey:** lets the loan app role read and write encrypted objects, and nothing else.
- **OnlySecurityCanDelete:** an explicit deny. Nobody except the security-admin role can disable the key or schedule its deletion, whatever their IAM permissions say.

When the loan app reads a document, S3 calls KMS on the app's behalf, so the app's role needs KMS permissions as well as S3 permissions.

![Request flow from top to bottom. The loan app role calls S3 GetObject. Amazon S3 asks KMS to Decrypt the object's data key. KMS checks the key policy and IAM to see whether this role is allowed, highlighted in yellow. KMS then checks that the key state is Enabled, also highlighted in yellow. Finally the data key is returned and S3 decrypts the object, shown in black.](../images/aws-kms/1796033730135-265286830.png)

*Both checks must pass. A perfect policy does not help if the key is disabled or pending deletion.*

---

## 6. Using Your Key with S3, EBS and RDS

```bash
aws s3api put-bucket-encryption --bucket loan-docs-prod \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"aws:kms","KMSMasterKeyID":"arn:aws:kms:ap-south-1:111122223333:alias/loan-docs"},"BucketKeyEnabled":true}]}'

aws ec2 enable-ebs-encryption-by-default --region ap-south-1
aws ec2 modify-ebs-default-kms-key-id --kms-key-id alias/loan-docs --region ap-south-1
```

*Default SSE-KMS on the bucket, and default EBS encryption with your key for new volumes in the region.*

- **S3 Bucket Keys:** `BucketKeyEnabled` makes S3 reuse a bucket level key for a while instead of calling KMS for every object. AWS says this can cut KMS request costs by up to 99%.
- **EBS:** the default only applies to new volumes. Existing unencrypted volumes need a snapshot, an encrypted copy and a new volume.
- **RDS:** encryption is chosen when the instance is created with `--storage-encrypted --kms-key-id`. An unencrypted database is encrypted by restoring an encrypted snapshot copy.

---

## 7. Rotation, Disabling and Deletion

Automatic rotation creates new key material on schedule but keeps the old material, so data encrypted years ago still decrypts. The key ID, ARN and alias never change, and nothing needs re-encrypting.

| Key state | Can encrypt or decrypt? | How you get out of it |
|---|---|---|
| Enabled | Yes | Normal working state |
| Disabled | No | aws kms enable-key |
| PendingDeletion | No | aws kms cancel-key-deletion, then enable-key |
| Deleted | No, ever again | No way back, data is lost |

This is what Esha ran on that Thursday. On the CLI the outputs look like this; your key ID will differ.

```bash
aws kms describe-key --key-id alias/loan-docs \
  --query 'KeyMetadata.[KeyState,DeletionDate]' --output text
aws kms cancel-key-deletion --key-id 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d
aws kms enable-key --key-id 1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d
```

```plaintext
PendingDeletion	2026-11-16T11:20:07+05:30
{
    "KeyId": "arn:aws:kms:ap-south-1:111122223333:key/1a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d"
}
```

`cancel-key-deletion` leaves the key *Disabled*, which is why the second command matters. Within a minute the disbursal app was reading documents again. Then Esha closed the gaps so it could not repeat:

1. **Put the key in Terraform** with `deletion_window_in_days = 30` and `prevent_destroy`.
2. **Add the deny statement** so only the security-admin role can disable or delete keys.
3. **Alert on ScheduleKeyDeletion:** an EventBridge rule on the CloudTrail event sends a Slack message within minutes.
4. **Prove a key is unused before deleting it:** search CloudTrail for Decrypt and GenerateDataKey calls over 90 days, then disable it for a month first.

```hcl
resource "aws_kms_key" "loan_docs" {
  description             = "Loan documents in S3"
  enable_key_rotation     = true
  rotation_period_in_days = 365
  deletion_window_in_days = 30
  policy                  = file("${path.module}/key-policy.json")

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_kms_alias" "loan_docs" {
  name          = "alias/loan-docs"
  target_key_id = aws_kms_key.loan_docs.key_id
}
```

*Checked with terraform fmt and terraform validate.*

> 💡 **Disable before you delete**
> 
> A disabled key can be enabled again in one command. A deleted key cannot. If you think a key is unused, disable it and wait. If something breaks, you find out safely, which is exactly what Esha's teammate skipped.

---

## 8. Common Myths

**✅ Pros**

- Reality: the KMS key never leaves KMS; services use data keys from envelope encryption.
- Reality: rotation keeps old key material, so old data still decrypts without re-encryption.
- Reality: IAM alone is not enough; the key policy must allow or trust the account.
- Reality: a deleted key is gone for good, and AWS cannot recover it.

**❌ Cons**

- Myth: S3 sends every object to KMS to be encrypted.
- Myth: rotating a key breaks access to data encrypted with the old one.
- Myth: an IAM policy with kms:* gives access to any key in the account.
- Myth: AWS Support can restore a key deleted by mistake.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting keys that look unused | Old data becomes unreadable forever | Check CloudTrail, disable first, use a 30 day window |
| Granting S3 access but not KMS | GetObject fails with AccessDenied | Allow kms:Decrypt for the role too |
| Removing the account trust statement | IAM admins lose control of the key | Keep EnableIAMPolicies unless you mean to lock it |
| Using a key in the wrong Region | Cross Region copies fail to decrypt | Use a key per Region or a multi Region key |
| No Bucket Key on busy buckets | KMS request bills and throttling | Set BucketKeyEnabled to true |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is envelope encryption? | Data key encrypts data, KMS key encrypts data key, 4 KB direct limit |
| AWS managed vs customer managed key? | Who owns the policy, cost, rotation control, cross account use, deletion |
| What happens when a key rotates? | New material, old kept, same ID and ARN, no re-encryption |
| Why does GetObject fail with a valid S3 policy? | Missing kms:Decrypt in key policy or IAM, or key disabled |
| How do you protect keys from deletion? | Deny statement, 30 day window, EventBridge alert, disable first |

#### A weak answer and a strong one

> KMS is the AWS service for encryption keys. We use it to encrypt S3 and RDS.

> KMS keeps keys inside HSMs and exposes them only through API calls, so every use is authorised by the key policy and logged in CloudTrail. Services use envelope encryption: KMS issues data keys and only wraps them. I prefer customer managed keys for regulated data, with yearly rotation, Bucket Keys on S3, and a deny on ScheduleKeyDeletion after I once cancelled a deletion that would have made 1.2 lakh files unreadable.

The strong answer explains the mechanism, names the controls and backs them with a real incident.

---

## 11. Try This Today

This exercise uses the AWS managed key `aws/s3`, which has no monthly fee, and stays well inside the 20,000 free requests.

- **Upload:** a file with `aws s3 cp notes.txt s3://your-bucket/ --sse aws:kms`, which uses the aws/s3 key.
- **Inspect:** it with `aws s3api head-object --bucket your-bucket --key notes.txt` and find `ServerSideEncryption` and `SSEKMSKeyId`.
- **Look up:** the key with `aws kms describe-key --key-id alias/aws/s3` and note `KeyManager` is AWS.
- **Read:** its policy with `aws kms get-key-policy --key-id alias/aws/s3 --policy-name default` and spot the `kms:ViaService` condition that limits it to S3.

---

## 12. Key Takeaways

- KMS keys never leave KMS; every use is an API call checked by policy and logged in CloudTrail.
- Envelope encryption means data keys encrypt your data and the KMS key only wraps the data keys.
- Key policies are the gatekeeper; IAM works only when the key policy trusts the account.
- Rotation is safe and keeps old material; deletion is permanent, so disable first and guard it with a deny.
- Customer managed keys cost $1 a month and give you full control for regulated data.
- Next up is **Secrets Manager**, which stores and rotates database passwords and API keys, encrypted with the KMS keys you just learned about.
