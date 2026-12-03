# Regions

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-regions

Samar was a site reliability engineer at a lending fintech in Bengaluru with about 1.2 million borrowers. Everything ran in the Mumbai Region, `ap-south-1`. Two years earlier, a well meaning engineer had written a small Lambda function that copied the nightly RDS snapshots to Singapore, `ap-southeast-1`, "for disaster recovery". It worked quietly and nobody thought about it again.

Then the compliance team announced an external audit in three weeks. The checklist included RBI's rule that payment system data must be stored only in India. Samar ran one CLI command against Singapore and found 4.2 TB of snapshots, 90 days of full customer data, sitting outside the country. The DR plan was not wrong in spirit. It had simply picked the wrong Region, because the person who wrote it did not think of Regions as anything more than a dropdown in the console.

![Map of this topic. A black header node, Regions, points to a dashed group of six parts in two rows. Top row: What a Region is, an isolated geographic area. Isolation, nothing crosses on its own. Opt in Regions, Samar's audit fix. Bottom row: Region codes, reading ap-south-1. Choosing a Region, rules, latency, services and price. Interview questions, what they really ask.](../images/aws-regions/1796032695847-420585908.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Region Actually Is

> 💡 **In one line**
> 
> An AWS Region is a separate geographic area, such as Mumbai or Hyderabad, with its own set of Availability Zones, its own service endpoints and its own copy of every regional service, designed to run completely independently of every other Region.

When you create an EC2 instance, an RDS database, a VPC or an S3 bucket, you create it **in one Region**. It stays there. AWS does not move it, mirror it or back it up to another Region unless you set that up yourself. That single rule is what made Samar's problem possible, and it is also what makes the fix simple.

Each Region has its own API endpoints. When the CLI talks to EC2 in Mumbai, it calls `ec2.ap-south-1.amazonaws.com`. When it talks to EC2 in Hyderabad, it calls `ec2.ap-south-2.amazonaws.com`. They are different systems that happen to share the same design.

> A Region is not a setting on your resources. It is where your resources physically and legally are.

---

## 2. Reading Region Codes

Region codes look cryptic but follow a pattern: an area prefix, a direction, and a number for the order AWS built them in. The console shows the friendly name; the CLI, SDKs and Terraform use the code.

| Region code | Name in the console | Enabled by default? | Typical reason to use it |
|---|---|---|---|
| ap-south-1 | Asia Pacific (Mumbai) | Yes | Main Region for most Indian workloads |
| ap-south-2 | Asia Pacific (Hyderabad) | No, opt in | A second Indian Region for DR and data residency |
| ap-southeast-1 | Asia Pacific (Singapore) | Yes | Users across South East Asia |
| me-central-1 | Middle East (UAE) | No, opt in | Users and data rules in the Gulf |
| eu-central-1 | Europe (Frankfurt) | Yes | European users and GDPR focused setups |
| us-east-1 | US East (N. Virginia) | Yes | The oldest Region; home of some global service settings |

`ap` means Asia Pacific, `south` is the area within it, and `1` or `2` is the sequence. Availability Zone names simply add a letter: `ap-south-1a`, `ap-south-1b`, `ap-south-1c`.

---

## 3. Isolation: Nothing Crosses on Its Own

Regions are isolated on purpose. A bad deployment, a networking fault or a control plane problem in one Region should not affect another. The price of that safety is that every cross Region copy is something you choose and pay for.

![Region isolation in two rows. First row from left to right: a yellow node, ap-south-1, the Mumbai primary, leads to a white node, Explicit copy, a snapshot or S3 replica. Then another yellow node, ap-south-2, the Hyderabad DR copy. Below it, a black node shows the result: the DR copy stays in India.](../images/aws-regions/1796032697328-422410945.png)

*Data moves between Regions only through a copy you configure, and you choose the destination.*

- **Not shared:** VPCs, subnets, security groups, EC2 key pairs, AMIs, EBS snapshots and KMS keys are regional. An AMI in Mumbai cannot launch an instance in Hyderabad until you copy it.
- **Copied on request:** RDS and EBS snapshot copy, AMI copy, S3 Cross Region Replication, DynamoDB global tables and Aurora Global Database all move data between Regions because you asked them to.
- **Global by design:** IAM users and roles, Route 53 hosted zones and CloudFront distributions are global, so they appear the same whichever Region the console shows.

> **Note**
> 
> The console's Region selector changes which Region's resources you are looking at. "My instance vanished" almost always means the selector moved, not that the instance was deleted.

---

## 4. Choosing a Region: Four Questions in Order

Samar's team now uses the same four questions for every new workload. The order matters, because a hard legal rule beats a few milliseconds of latency.

![Decision flow in two rows. First row from left to right: a yellow node, 1. Data rules, must data stay in India. Then 2. Latency, where are the users. Then 3. Services, is everything available. The services node leads to the second row: 4. Price, compare in the calculator, then a black node, Your Region, set it as the default.](../images/aws-regions/1796032698323-298744117.png)

*Answer the questions in this order. Compliance first, cost last.*

| Question | Why it matters | How to check |
|---|---|---|
| Data rules | Laws or regulators can require data to stay in a country | Ask compliance; RBI's payment data rule means India only for payment data |
| Latency | Every round trip adds delay for users | Time connections from user locations to each Region endpoint |
| Services | New services and instance types do not reach every Region on day one | SSM public parameters or the AWS Regional services list |
| Price | The same instance type can cost a little more or less in different Regions | AWS Pricing Calculator with your real instance types |

---

## 5. Working With Regions From the CLI

Every regional CLI call goes to exactly one Region. The CLI decides which one in this order: the `--region` flag, then the `AWS_REGION` environment variable, then `AWS_DEFAULT_REGION`, then the `region` line of the profile in `~/.aws/config`.

```plaintext
[default]
region = ap-south-1
output = json

[profile dr]
region = ap-south-2
output = json
```

*A typical `~/.aws/config`: the default profile works in Mumbai, the `dr` profile in Hyderabad.*

```bash
aws configure get region
aws configure get region --profile dr
aws ec2 describe-instances --region ap-south-2 \
  --query "length(Reservations)"
```

*The last command asks Hyderabad how many reservations it holds, whatever the default Region is.*

On Samar's laptop the output looked like this. The 0 is the point: the 38 instances running in Mumbai do not exist in Hyderabad.

```plaintext
ap-south-1
ap-south-2
0
```

---

## 6. Opt In Regions and Service Availability

Regions launched after 20 March 2019 are disabled by default in every account. Hyderabad is one of them. The `aws account` commands let an administrator check and enable it.

```bash
aws account get-region-opt-status --region-name ap-south-2
aws account enable-region --region-name ap-south-2
```

*Enabling needs the `account:EnableRegion` permission and usually finishes within minutes, though it can take longer.*

```plaintext
{
    "RegionName": "ap-south-2",
    "RegionOptStatus": "DISABLED"
}
```

`enable-region` prints nothing on success. Running the status command again shows `ENABLING` and later `ENABLED`. Before moving any workload, check that the services you need exist in the target Region. AWS publishes this as public SSM parameters.

```bash
aws ssm get-parameter \
  --name /aws/service/global-infrastructure/regions/ap-south-2/services/rds \
  --query Parameter.Value --output text --region ap-south-1
```

```plaintext
rds
```

If a service is not offered in that Region, the same command fails with `ParameterNotFound`, which is a cheap and scriptable warning before anyone writes Terraform for it.

---

## 7. Samar's Fix, Replayed Properly

With two weeks left before the audit, Samar worked through a short, ordered plan.

1. **Enable Hyderabad:** opt in to `ap-south-2` and create a KMS key there with the alias `payments-dr`.
2. **Copy to India:** change the Lambda to copy snapshots to Hyderabad instead of Singapore.
3. **Verify the copies:** list snapshots in `ap-south-2` and restore one into a test instance.
4. **Delete the old data:** remove all 4.2 TB of snapshots from `ap-southeast-1` once the Indian copies were proven.
5. **Block it for good:** attach a Service Control Policy so nobody can create resources outside India again.

```bash
aws rds copy-db-snapshot \
  --source-db-snapshot-identifier arn:aws:rds:ap-south-1:111122223333:snapshot:payments-2026-11-28 \
  --target-db-snapshot-identifier payments-2026-11-28-dr \
  --kms-key-id alias/payments-dr \
  --source-region ap-south-1 \
  --region ap-south-2
```

*The command runs against the destination Region. An encrypted snapshot needs a KMS key that lives in that destination Region.*

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyOutsideIndia",
      "Effect": "Deny",
      "NotAction": [
        "iam:*",
        "organizations:*",
        "account:*",
        "sts:*",
        "route53:*",
        "cloudfront:*",
        "support:*",
        "budgets:*"
      ],
      "Resource": "*",
      "Condition": {
        "StringNotEquals": {
          "aws:RequestedRegion": ["ap-south-1", "ap-south-2"]
        }
      }
    }
  ]
}
```

*`aws:RequestedRegion` is the Region the API call is sent to. `NotAction` leaves global services alone, because their calls are often routed through us-east-1.*

AWS documents a longer exemption list for this pattern, so start from that and trim it to what you use. If your team needs ACM certificates for CloudFront, which live in `us-east-1`, add a narrow exception for them.

> 💡 **What changed for Samar**
> 
> The DR idea stayed the same: keep a recent copy of the database far from the primary. Only the destination changed, from Singapore to Hyderabad, plus a guardrail so the mistake cannot come back. The auditors saw Indian snapshots, a restore test and a policy that denies every other Region.

---

## 8. Common Myths

**✅ Pros**

- Reality: resources stay in the one Region where you create them until you copy them.
- Reality: a cheaper Region is no saving if it breaks a data rule or adds latency users can feel.
- Reality: new services and instance types often reach some Regions months before others.
- Reality: Hyderabad is a full Region with its own Availability Zones, not a backup site of Mumbai.

**❌ Cons**

- Myth: AWS quietly keeps copies of everything in other Regions.
- Myth: always pick the cheapest Region, the rest does not matter.
- Myth: every AWS service is available in every Region.
- Myth: ap-south-2 is just an extension of ap-south-1.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving the CLI with no default Region | Commands fail or go to an unexpected Region | Set region in each profile in ~/.aws/config |
| Copying backups abroad for DR without asking compliance | Data leaves the country and breaks regulations | Pick a DR Region that meets the same data rules |
| Expecting an AMI or KMS key to work in another Region | Launches and restores fail | Copy the AMI and create a key in the target Region |
| Choosing a Region before checking services | A key service is missing after the build starts | Check SSM public parameters for each service first |
| No guardrail on Regions | Someone tests in a far Region and forgets it | Use an SCP with aws:RequestedRegion |

---

## 10. Interview Questions on This Topic

Region questions test whether you think about latency, compliance and isolation together, not just definitions.

| Question | What a strong answer includes |
|---|---|
| How do you choose a Region? | Data rules first, then latency, service availability and price |
| Do resources replicate across Regions? | No; you set up snapshot copy, S3 replication or global tables yourself |
| What is an opt in Region? | Launched after March 2019, disabled by default, enabled per account |
| How do you stop teams using other Regions? | An SCP that denies calls when aws:RequestedRegion is not on the allowed list |
| How does the CLI choose a Region? | --region flag, AWS_REGION, AWS_DEFAULT_REGION, then the profile config |

#### A weak answer and a strong one

> I would pick the Region closest to the users because that is fastest.

> I check data rules first; for payment data in India that means ap-south-1 or ap-south-2. Then latency from where users are, whether every service we need exists there, and price last. For DR I copy snapshots to the second Indian Region and enforce allowed Regions with an SCP on aws:RequestedRegion. That is how we passed an audit after finding 4.2 TB of backups in Singapore.

Latency is a fair point, but the weak answer ignores the question that can stop a launch altogether. The strong one ranks the factors and shows a real guardrail.

---

## 11. Try This Today

Everything here is read only or free, and takes about 15 minutes with the AWS CLI configured.

- **Check your default:** run `aws configure get region` and fix it in `~/.aws/config` if it is empty or far from you.
- **Find opt in Regions:** run `aws account list-regions --region-opt-status-contains DISABLED` and read which Regions your account cannot use yet.
- **Check a service:** use the SSM `get-parameter` command to test whether `eks` and `bedrock` exist in ap-south-1 and ap-south-2.
- **See isolation:** launch a free tier instance in Mumbai, then run `describe-instances` with `--region ap-southeast-1` and confirm it is not there. Terminate the instance afterwards.

---

## 12. Key Takeaways

- A Region is an isolated geographic area with its own Availability Zones and endpoints, and resources stay where you create them.
- Region codes such as ap-south-1 and ap-south-2 are what the CLI, SDKs and Terraform use.
- Choose by data rules first, then latency, service availability and price.
- Regions launched after March 2019, including Hyderabad, must be enabled per account.
- Cross Region copies are always explicit, and an SCP on aws:RequestedRegion keeps data where it belongs.
- Next up is **Availability Zones**, which looks inside a Region at the isolated data centres that keep an app running when one of them fails.
