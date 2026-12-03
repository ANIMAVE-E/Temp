# Macie

*AWS › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-macie

Ishaan was a DevOps engineer at a digital lending company in Hyderabad. The company had 380 S3 buckets holding about 42 TB of data: app logs, loan documents, analytics exports and years of files nobody remembered creating. On a Sunday evening a security researcher emailed the support address. A bucket called `kyc-support-exports` was readable by anyone on the internet, and it held CSV files with names, phone numbers and PAN numbers of about 18,000 customers.

Ishaan turned on S3 Block Public Access for that bucket within ten minutes. The harder question came on Monday from the CTO: "Are there other buckets like this?" Nobody could answer. Opening 42 TB of files by hand was impossible, and a quick `grep` over a few downloads found PAN numbers in two more buckets that were supposed to hold only logs. The compliance team needed a full answer in a week, because India's Digital Personal Data Protection Act makes a company answerable for personal data it cannot even locate.

![Map of this topic. A black header node, Amazon Macie, points to six parts. What it is, a sensitive data finder. Identifiers and jobs, managed and custom. What it checks, bucket policy and data. Acting on findings, EventBridge and lockdown. How discovery works, sampling and scoring. And interview questions, what they ask.](../images/aws-macie/1796023384721-859954920.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Amazon Macie Actually Is

> 💡 **In one line**
> 
> Amazon Macie is an AWS managed data security service that keeps an inventory of your S3 buckets, flags buckets that are public, shared or unencrypted, and uses pattern matching and machine learning to find sensitive data such as personal details, financial numbers and credentials inside the objects.

Macie works only on **Amazon S3**. It does not read databases, EBS volumes or file shares. That sounds narrow, but S3 is where most companies dump exports, backups, reports and uploaded documents, which is exactly where personal data goes missing.

Macie answers two different questions. The first is about the bucket: who can reach it? The second is about the data: what is actually inside it? A public bucket full of product images is fine. A private bucket full of PAN numbers that the analytics team can read may not be. You need both answers.

> Inspector asks what software is vulnerable. Macie asks where your sensitive data is, and who can see it.

---

## 2. What Macie Checks

Every Macie finding is either a **policy finding** about a bucket or a **sensitive data finding** about an object. Here are the ones you will meet most often.

| Finding type | Category | What it means |
|---|---|---|
| Policy:IAMUser/S3BucketPublic | Policy | The bucket policy or ACL now allows public access |
| Policy:IAMUser/S3BlockPublicAccessDisabled | Policy | Block Public Access settings were turned off for the bucket |
| Policy:IAMUser/S3BucketSharedExternally | Policy | The bucket is shared with an AWS account outside your organisation |
| SensitiveData:S3Object/Personal | Sensitive data | Names, addresses, phone numbers or other personal details |
| SensitiveData:S3Object/Financial | Sensitive data | Card numbers, bank account numbers and similar |
| SensitiveData:S3Object/Credentials | Sensitive data | AWS secret keys, private keys and other secrets |
| SensitiveData:S3Object/CustomIdentifier | Sensitive data | A match for a pattern you defined yourself |

Policy findings appear on their own as soon as Macie is on. Sensitive data findings need Macie to open and read objects, which happens through automated discovery or discovery jobs.

---

## 3. How Discovery Works

![How Macie discovers sensitive data. At the top, S3 buckets with CSV, JSON, PDF and Parquet files. They feed two side by side methods: automated discovery, which takes daily samples, and discovery jobs, which run one time or on a schedule. Both use data identifiers, highlighted in yellow: managed identifiers, custom identifiers and allow lists. That produces findings and scores, also yellow, including a bucket sensitivity score from 0 to 100. Results go to a black node: EventBridge, Security Hub and a results bucket in S3.](../images/aws-macie/1796023385573-231636712.png)

*Macie samples or scans objects, matches them against identifiers and produces findings.*

- **Automated sensitive data discovery:** every day Macie picks a sample of objects across your buckets, scans them and gives each bucket a sensitivity score from 0 to 100. It is cheap and broad, built to answer "where should I look first?"
- **Sensitive data discovery jobs:** you choose buckets, a schedule and identifiers, and Macie scans the objects in scope. A job can scan every object or a sampling percentage. Jobs are deep and targeted.
- **Managed data identifiers:** built in detectors from AWS for things like credit card numbers, AWS secret access keys, passport numbers and many country specific ID formats.
- **Custom data identifiers:** your own regular expression, with optional keywords that must appear near a match. Use them for internal IDs or any format the built in list does not cover.
- **Allow lists:** text or patterns Macie should ignore, such as test card numbers in your QA fixtures.

Macie reads common formats including CSV, JSON, Parquet, Avro, PDF, Microsoft Word and Excel files, plain text and compressed archives. It needs permission to decrypt objects encrypted with customer managed KMS keys, otherwise it reports them as skipped.

---

## 4. Turning Macie On and Checking Buckets

One command turns Macie on in an account and Region. In an organisation, the security account becomes the delegated administrator and turns it on for every member account.

```bash
aws macie2 enable-macie --finding-publishing-frequency FIFTEEN_MINUTES
```

*New findings are published right away. The frequency controls how often updates to existing policy findings are sent to EventBridge and Security Hub.*

Within an hour Macie builds its bucket inventory. The quickest first check is to list every bucket Macie considers public.

```bash
aws macie2 describe-buckets \
  --criteria '{"publicAccess.effectivePermission":{"eq":["PUBLIC"]}}' \
  --query 'buckets[].[bucketName,publicAccess.effectivePermission,classifiableSizeInBytes]' \
  --output text
```

On Ishaan's account the output looked like this; your bucket names and sizes will differ.

```plaintext
lending-marketing-assets	PUBLIC	2147483648
loan-docs-share-2023	PUBLIC	9663676416
```

The marketing bucket was meant to be public. The second one was an old share link that a partner had used once in 2023. Ishaan blocked it the same morning.

---

## 5. Custom Identifiers, Jobs and Findings

A PAN is five capital letters, four digits and one capital letter, such as `ABCDE1234F`. Ishaan wrote a custom identifier for it with keywords, so a random string like a product code is not reported unless words such as "PAN" appear nearby.

```bash
aws macie2 create-custom-data-identifier \
  --name india-pan \
  --regex '[A-Z]{5}[0-9]{4}[A-Z]' \
  --keywords PAN pan_number "permanent account number" \
  --maximum-match-distance 50
```

*Keywords must appear within 50 characters of a match for Macie to report it.*

Then a one time job across the buckets that the automated scores marked as risky. The JSON goes in a file to keep the command readable.

```json
{
  "bucketDefinitions": [
    {
      "accountId": "111122223333",
      "buckets": ["kyc-support-exports", "app-logs-prod", "analytics-exports"]
    }
  ]
}
```

*job-scope.json*

```bash
aws macie2 create-classification-job \
  --job-type ONE_TIME \
  --name pan-sweep-nov \
  --s3-job-definition file://job-scope.json \
  --custom-data-identifier-ids 8a3c1e52-7d4b-4f2e-9b61-2c5d8e0f7a14 \
  --managed-data-identifier-selector RECOMMENDED
```

When the job finishes, group the findings by bucket to see where the problem lives.

```bash
aws macie2 get-finding-statistics \
  --group-by resourcesAffected.s3Bucket.name \
  --finding-criteria '{"criterion":{"category":{"eq":["CLASSIFICATION"]}}}' \
  --query 'countsByGroup[].[groupKey,count]' \
  --output text
```

```plaintext
kyc-support-exports	214
analytics-exports	37
app-logs-prod	9
```

Each count is a number of objects with findings, not a number of PAN values. Opening one finding shows the object key, the identifier that matched, how many times it matched and the exact line or cell positions.

> **Note**
> 
> Before any job runs, Macie needs a repository for sensitive data discovery results: an S3 bucket plus a customer managed KMS key that Macie is allowed to use. These detailed results are kept for audits, and a wrong key policy is the most common reason the setup fails.

---

## 6. Acting on Findings Automatically

Macie sends findings to Amazon EventBridge with the source `aws.macie` and the detail type `Macie Finding`. That lets you react within minutes instead of waiting for someone to read a dashboard.

![Response flow in two rows. Top row: a weekly job scans the support buckets. PAN numbers are found and a CustomIdentifier finding is created, highlighted in yellow. An EventBridge rule matches severity High. Bottom row: a Lambda function blocks public access on the bucket. A ticket goes to the bucket owner to move or delete the data, highlighted in yellow. The bucket is clean and the next run is quiet, shown in black.](../images/aws-macie/1796023386332-920255786.png)

*Macie finds the data. Your automation and the data owner decide what happens to it.*

This Terraform sets up Macie, the PAN identifier and a weekly job on the support exports bucket.

```hcl
resource "aws_macie2_account" "this" {
  finding_publishing_frequency = "FIFTEEN_MINUTES"
  status                       = "ENABLED"
}

resource "aws_macie2_custom_data_identifier" "pan" {
  name                   = "india-pan"
  regex                  = "[A-Z]{5}[0-9]{4}[A-Z]"
  keywords               = ["PAN", "pan_number", "permanent account number"]
  maximum_match_distance = 50
  depends_on             = [aws_macie2_account.this]
}

resource "aws_macie2_classification_job" "weekly_support" {
  name                       = "weekly-support-exports"
  job_type                   = "SCHEDULED"
  custom_data_identifier_ids = [aws_macie2_custom_data_identifier.pan.id]

  schedule_frequency {
    weekly_schedule = "MONDAY"
  }

  s3_job_definition {
    bucket_definitions {
      account_id = "111122223333"
      buckets    = ["kyc-support-exports"]
    }
  }

  depends_on = [aws_macie2_account.this]
}
```

And the EventBridge event pattern that catches high severity findings for the response Lambda:

```json
{
  "source": ["aws.macie"],
  "detail-type": ["Macie Finding"],
  "detail": {
    "severity": {
      "description": ["High"]
    }
  }
}
```

> 💡 **Where Macie stops**
> 
> Macie never deletes, moves or encrypts your data. It tells you where sensitive data is and which buckets are exposed. Blocking access, cleaning up files and fixing the process that created them stay your job.

---

## 7. Ishaan's Week, Replayed Properly

With Macie set up, the CTO's question took three days and produced an answer the auditors accepted.

1. **Turn it on:** enable Macie and configure the discovery results bucket with a KMS key.
2. **Fix exposure first:** `describe-buckets` found one more public bucket, which was blocked that morning.
3. **Find where to look:** automated discovery scored all 380 buckets; 11 scored above 50.
4. **Look deeply:** a one time job with the PAN identifier scanned those 11 buckets in full.
5. **Clean up:** owners deleted 214 old exports and moved 37 analytics files to a masked dataset.
6. **Stop it happening again:** the support tool now exports to an encrypted bucket with a 7 day lifecycle rule, and a weekly job watches it.

The answer to "are there other buckets like this?" became a short report with bucket names, object counts and fix dates, instead of a nervous guess.

---

## 8. Common Myths

**✅ Pros**

- Reality: a private bucket can still hold data that too many internal people can read.
- Reality: Macie only reads S3; databases and disks need other controls.
- Reality: Macie reports findings and leaves every change to you.
- Reality: automated discovery samples, so use jobs when you need every object checked.

**❌ Cons**

- Myth: if no bucket is public, there is no data risk.
- Myth: Macie scans all of your AWS storage, including RDS.
- Myth: Macie automatically deletes sensitive files it finds.
- Myth: a good sensitivity score means every object was scanned.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running a full job on every bucket | A large bill for scanning logs and images | Use automated discovery first, then target jobs |
| No KMS permission for Macie | Encrypted objects are skipped silently | Allow the Macie service role in the key policy |
| Regex without keywords | Thousands of false positives from random strings | Add keywords and a match distance |
| Ignoring test data | Findings flood in from QA fixtures | Add an allow list for known test values |
| Enabling in one Region only | Buckets in other Regions are never checked | Enable Macie in every Region you use |
| Treating findings as the fix | The same export lands again next week | Fix the process that writes the data |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does Amazon Macie do? | S3 bucket inventory and exposure checks plus sensitive data discovery in objects |
| Policy vs sensitive data findings? | Bucket level access and encryption issues vs data found inside objects |
| Automated discovery vs jobs? | Daily sampling and bucket scores vs full, targeted, scheduled scans |
| How do you detect an internal ID format? | Custom data identifier with a regex, keywords and match distance |
| How do you respond to findings? | EventBridge rule, Lambda or ticket, block access, fix the source |
| Macie vs GuardDuty S3 protection? | Macie finds sensitive data and exposure; GuardDuty detects suspicious access activity |

#### A weak answer and a strong one

> Macie is a service that finds PII in S3 using machine learning.

> Macie does two things for S3. It keeps an inventory of buckets and raises policy findings when one becomes public, unencrypted or shared outside the organisation. And it finds sensitive data inside objects, using daily automated sampling to score buckets and targeted jobs with managed and custom identifiers to scan them fully. Findings go to EventBridge, where I trigger a Lambda that blocks access and opens a ticket. I used this to find PAN numbers sitting in log buckets that nobody knew about.

The strong answer separates bucket checks from data checks, knows the two discovery methods and shows how findings turn into action.

---

## 11. Try This Today

Macie offers a 30 day free trial for bucket inventory and automated discovery. Plan about 45 minutes, and run a small job only on a tiny test bucket.

- **Create test data:** make a bucket and upload a CSV with fake names, fake phone numbers and made up PAN style values like `ABCDE1234F`.
- **Enable:** run `aws macie2 enable-macie` and wait for the bucket to appear in `describe-buckets`.
- **Add an identifier:** create the `india-pan` custom identifier from this lesson.
- **Scan:** start a `ONE_TIME` job on just that bucket and read the findings in the console.
- **Clean up:** run `aws macie2 disable-macie` and delete the bucket when you are done.

---

## 12. Key Takeaways

- Amazon Macie protects data in S3 by checking bucket exposure and finding sensitive data inside objects.
- Policy findings cover public, shared and unencrypted buckets; sensitive data findings cover what is in the files.
- Automated discovery samples daily and scores buckets; discovery jobs scan chosen buckets in depth.
- Custom data identifiers with keywords catch formats like PAN numbers without drowning you in noise.
- Macie reports; EventBridge, Lambda and data owners do the fixing.
- Next up is **Cognito**, which handles sign up, sign in and user tokens for your web and mobile apps.
