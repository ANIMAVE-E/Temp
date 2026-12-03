# S3 Cost Optimization

*AWS › Cost Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-s3-cost-optimization

Esha was the platform engineer at a used car marketplace in Gurugram. Every listing had 20 to 40 photos, and after six years the media bucket held about 410 million objects, 96 TB in all. Last quarter the team had added lifecycle rules for logs and backups, and everyone expected the S3 bill to settle down. It did not. Everything that touched S3 still cost about ₹8.6 lakh a month.

When Esha split the bill, storage was only ₹2.2 lakh of it. Photos were served straight from S3 to buyers' phones, which cost ₹3.6 lakh in data transfer. Request charges were ₹1.6 lakh because a resize job called LIST on every upload. Another ₹1 lakh went to NAT Gateway fees, because servers in private subnets reached S3 through the NAT. Lifecycle had fixed one lever. There were four more.

![Map of this topic. A black header node reads S3 Cost Optimization and points to six parts in a dashed box. Read the bill, storage, requests and transfer, in yellow. Transfer and NAT, CloudFront and the gateway endpoint, in yellow. Right class at upload and Intelligent-Tiering, in white. Fewer, smaller objects, compress, batch and resize, in white. Esha's bill, from 8.6 to 3.6 lakh, in white. Interview questions, what they really ask, in grey.](../images/aws-s3-cost-optimization/1796033892221-230349035.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What S3 Cost Optimization Really Means

> 💡 **In one line**
> 
> S3 cost optimization is lowering every part of the S3 bill, not just storage per GB: picking the right class from day one, cutting requests, keeping data transfer off the expensive paths, and storing fewer and smaller objects.

Most people think of S3 as "price per GB". That is one line out of several. An S3 bill is built from:

- **Storage:** GB per month, priced by storage class.
- **Requests:** every PUT, COPY, POST, LIST and GET is billed per 1,000. PUT, COPY, POST and LIST cost more than ten times as much per request as GET.
- **Data transfer:** data going out to the internet or to another region is billed per GB. Data from S3 to EC2 in the same region, and from S3 to CloudFront, is free.
- **Retrieval and transitions:** per GB fees for reading IA and Glacier classes, and per object fees for lifecycle moves.
- **Features:** Intelligent-Tiering monitoring, replication, Inventory and Storage Lens advanced metrics.

The previous topic covered lifecycle rules. This one covers everything else.

---

## 2. Read the Bill Before You Change Anything

Cost Explorer can split S3 spend by usage type. Usage types in Mumbai start with `APS3`.

```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-10-01,End=2026-11-01 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --filter '{"Dimensions":{"Key":"SERVICE","Values":["Amazon Simple Storage Service"]}}' \
  --group-by Type=DIMENSION,Key=USAGE_TYPE \
  --query 'ResultsByTime[0].Groups[].[Keys[0],Metrics.UnblendedCost.Amount]' \
  --output text
```

*One month of S3 cost grouped by usage type. Amounts are in US dollars.*

On Esha's account for October it printed this; your usage types and numbers will differ:

```plaintext
APS3-DataTransfer-Out-Bytes	4093.18
APS3-Requests-Tier1	1408.62
APS3-Requests-Tier2	412.90
APS3-TimedStorage-ByteHrs	2491.37
```

| Usage type | What it is | Main lever |
|---|---|---|
| TimedStorage-ByteHrs | Standard storage, GB per month | Right class, Intelligent-Tiering, lifecycle |
| Requests-Tier1 | PUT, COPY, POST, LIST | Batch writes, stop LIST in hot paths |
| Requests-Tier2 | GET and most other reads | Cache with CloudFront, drop extra HEAD calls |
| DataTransfer-Out-Bytes | Data to the internet | Serve through CloudFront, send fewer bytes |
| NatGateway-Bytes (EC2 line) | Private subnet traffic through NAT | S3 gateway endpoint |

> **Note**
> 
> NAT Gateway charges for S3 traffic do not appear under S3. They sit under EC2 as `NatGateway-Bytes`, which is why many teams never connect them to S3.

---

## 3. Choose the Right Class at Upload

A lifecycle rule moves data after it has already sat in Standard. If you know the access pattern on day one, write it in the right class directly.

```bash
aws s3 cp invoice-2026-11.pdf s3://cars-docs-prod/invoices/ --storage-class STANDARD_IA
aws s3 cp rc-scan-HR26.jpg s3://cars-docs-prod/kyc/ --storage-class GLACIER_IR
```

*Both are valid storage class names for `aws s3 cp`. SDK uploads take the same value in the `StorageClass` field.*

![Decision tree from top to bottom. A yellow question asks: do you know how often this data is read? If no, use Intelligent-Tiering, where S3 moves it for you. If yes, a second yellow question asks how often it is read in month one. Daily leads to Standard plus a lifecycle rule. Monthly leads to Standard-IA set at upload. Almost never leads to the black node: Glacier Instant Retrieval or Deep Archive set at upload.](../images/aws-s3-cost-optimization/1796033893803-284842529.png)

*Pick the class from how the data is read, not from habit.*

Remember the minimum billed days from the last topic: 30 for the IA classes, 90 for Glacier Instant and Flexible Retrieval, 180 for Deep Archive. Short lived data belongs in Standard.

---

## 4. Intelligent-Tiering for Unpredictable Data

Esha could not predict which photos would be viewed. A car listed in 2023 might be relisted tomorrow. For data like this, **S3 Intelligent-Tiering** watches each object and moves it for you.

- **Frequent Access:** where every object starts.
- **Infrequent Access:** after 30 days in a row without access.
- **Archive Instant Access:** after 90 days without access, still read in milliseconds.
- **Optional archive tiers:** Archive Access and Deep Archive Access, which need a restore before reading. You turn them on per bucket.

When an object is read, it moves back to Frequent Access. There are no retrieval fees and no minimum storage duration. You pay a small monitoring fee per object, but objects under 128 KB are never monitored or moved; they are always billed at the Frequent Access rate. So Intelligent-Tiering helped Esha's large original photos, not the 60 KB thumbnails.

```json
{
  "Id": "sold-listings-archive",
  "Status": "Enabled",
  "Filter": { "Prefix": "listings/" },
  "Tierings": [
    { "Days": 180, "AccessTier": "DEEP_ARCHIVE_ACCESS" }
  ]
}
```

*it.json turns on the optional Deep Archive Access tier for listing photos not read for 180 days.*

```bash
aws s3api put-bucket-intelligent-tiering-configuration \
  --bucket cars-media-prod \
  --id sold-listings-archive \
  --intelligent-tiering-configuration file://it.json
```

Esha left this optional tier off in the end. A buyer opening an old listing cannot wait hours for a restore, and Archive Instant Access already gave most of the saving.

---

## 5. Cut Data Transfer and NAT Charges

This is where Esha's biggest money went. The fix was two changes in the data path.

![Data path after the fix, top to bottom. On one side a buyer's phone opens a car listing and goes to a CloudFront edge, in yellow, where most photos come from cache. On the other side, resize workers on EC2 in private subnets go through an S3 gateway endpoint, in yellow, with no NAT charge per GB. Both paths end at the black S3 bucket node, which now only serves cache misses.](../images/aws-s3-cost-optimization/1796033893019-138188241.png)

*Buyers hit CloudFront, servers use the gateway endpoint, and S3 sees far less traffic.*

#### Serve users through CloudFront

Data from S3 to CloudFront is free, and every cache hit is a GET that never reaches S3. CloudFront has its own per GB price to the internet, which in India is close to S3's, so the saving comes from fewer requests and from sending fewer bytes. Lock the bucket to CloudFront with Origin Access Control so nobody bypasses the cache.

#### Give private subnets an S3 gateway endpoint

A gateway endpoint adds a route for S3 to your route tables. Traffic stops going through the NAT Gateway, and gateway endpoints for S3 have no hourly or per GB charge.

```bash
aws ec2 create-vpc-endpoint \
  --vpc-id vpc-04e1b2c3d4a5f6789 \
  --vpc-endpoint-type Gateway \
  --service-name com.amazonaws.ap-south-1.s3 \
  --route-table-ids rtb-0b1c2d3e4f5a6b7c8 rtb-07d8e9f0a1b2c3d4e

aws ec2 describe-vpc-endpoints \
  --filters Name=service-name,Values=com.amazonaws.ap-south-1.s3 \
  --query 'VpcEndpoints[].[VpcEndpointId,VpcEndpointType,State]' \
  --output text
```

*Attach it to the route tables of the private subnets. No code or SDK change is needed.*

```plaintext
vpce-0a7c3e91d24b6f018	Gateway	available
```

```hcl
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.ap-south-1.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = var.private_route_table_ids

  tags = {
    Name = "s3-gateway"
  }
}
```

*The same endpoint in Terraform. Add it to every VPC module so new environments never pay NAT fees for S3.*

> 💡 **Free does not mean unnoticed**
> 
> Same region S3 to EC2 traffic is free, but traffic through a NAT Gateway is not, even when both ends are in the same region. Always check how a private server actually reaches S3.

---

## 6. Fewer Requests, Fewer and Smaller Objects

- **Stop LIST in hot paths:** Esha's resize job listed a prefix on every upload to check for thumbnails. Using S3 Event Notifications removed millions of LIST calls.
- **Drop extra HEAD calls:** a HEAD before every GET doubles the request count. Handle a 404 from the GET instead.
- **Send fewer bytes:** converting listing photos from 400 KB JPEG to about 120 KB WebP cut transfer to buyers by more than half.
- **Batch small files:** many tiny files cost more in requests and per object overhead. Bundle and compress them before upload.
- **Use S3 Inventory:** a daily or weekly CSV or Parquet list of objects, far cheaper than LIST across millions of keys.

```bash
tar -cf - events/2026-11-29/ | zstd -19 -o events-2026-11-29.tar.zst
aws s3 cp events-2026-11-29.tar.zst s3://cars-analytics-prod/raw/ --storage-class STANDARD_IA
```

*Bundles one day of small event files into one compressed object, then uploads it straight into Standard-IA.*

---

## 7. S3 Cost Levers at a Glance

| Lever | What it cuts | Watch out for |
|---|---|---|
| Class at upload | Storage | Minimum billed days and retrieval fees |
| Intelligent-Tiering | Storage for unknown patterns | No effect on objects under 128 KB |
| Lifecycle rules | Storage by age | Transition charges per object |
| CloudFront in front | GET requests and S3 transfer | Cache headers must allow caching |
| S3 gateway endpoint | NAT Gateway per GB charges | Works only within the same region |
| Compress and batch | Storage, requests, transfer | Readers must unpack the bundle |
| Storage Lens | Finds waste across accounts | Default dashboard is free, advanced metrics cost extra |

---

## 8. Esha's Fix, Done Properly

1. **Split the bill:** ran Cost Explorer by usage type and found NAT charges under EC2.
2. **Add the gateway endpoint:** one Terraform change, no app change. NAT fees for S3 went to zero the next day.
3. **Put CloudFront in front:** photos served through a distribution with Origin Access Control and long cache times. Cache hit ratio settled at 92%.
4. **Resize and convert:** the upload pipeline started producing WebP at the sizes the app really shows.
5. **Fix requests:** replaced the LIST loop with event notifications and removed HEAD before GET.
6. **Tier the originals:** moved large photos to Intelligent-Tiering with a lifecycle transition and paid a one time transition charge of about ₹1.3 lakh.

By January the S3 related bill was about ₹3.6 lakh a month: storage ₹1.5 lakh, requests ₹0.4 lakh, CloudFront transfer ₹1.5 lakh, NAT for S3 nothing and small items ₹0.2 lakh. The transition charge was paid back in about two months, and buyers saw photos load faster.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: storage is often less than half of an S3 bill; requests and transfer can be bigger.
- Reality: Intelligent-Tiering does nothing for objects under 128 KB.
- Reality: S3 to EC2 in one region is free only if the traffic avoids the NAT Gateway.
- Reality: CloudFront saves money through caching and fewer bytes, not a lower per GB price.

**❌ Cons**

- Myth: the S3 bill is all about price per GB.
- Myth: Intelligent-Tiering saves money on every object.
- Myth: traffic between S3 and my servers is always free.
- Myth: putting CloudFront in front halves the transfer bill by itself.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Serving files straight from S3 URLs | Full transfer and request cost, no caching | Serve through CloudFront with Origin Access Control |
| Private servers reaching S3 through NAT | Per GB NAT processing fees on every byte | Add an S3 gateway endpoint to private route tables |
| LIST calls inside request handling | Tier1 request charges explode with traffic | Use event notifications or a database index |
| Millions of tiny files | Request and per object costs dominate | Bundle and compress before upload |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes up an S3 bill? | Storage, requests, data transfer, retrieval and transitions, feature fees |
| How do you cut S3 egress costs? | CloudFront caching, fewer bytes, avoid cross region reads |
| Servers in private subnets read S3 heavily. Cost risk? | NAT Gateway per GB fees; fix with a gateway endpoint |
| When is Intelligent-Tiering a bad idea? | Mostly small objects, or short lived data |
| How do you find S3 waste across 30 accounts? | Storage Lens organisation dashboard, Cost Explorer by usage type |

#### A weak answer and a strong one

> I would move old objects to Glacier to reduce the S3 cost.

> First I split the bill by usage type, including NAT Gateway bytes under EC2. Storage is often not the biggest line. Then I fix the data path: CloudFront with Origin Access Control for users and an S3 gateway endpoint for private servers. Then requests, like removing LIST from hot paths. Only then storage: right class at upload, Intelligent-Tiering for large objects with unknown access, lifecycle for the rest.

The strong answer measures first and knows that transfer and requests often beat storage.

---

## 11. Try This Today

- **Open Storage Lens:** in the S3 console. The default dashboard is free. Note your largest buckets and incomplete multipart upload bytes.
- **Run Cost Explorer:** with the command from section 2 on your own account and see which usage type is largest.
- **Check your VPC:** with `aws ec2 describe-vpc-endpoints`. If private subnets use S3 and no gateway endpoint exists, add one in a test VPC. It is free.
- **Upload with a class:** copy a file with `--storage-class STANDARD_IA`, then confirm it with `aws s3api head-object`.

---

## 12. Key Takeaways

- An S3 bill is storage plus requests, transfer, retrieval and feature fees. Split it before you act.
- Pick the storage class at upload when you know the pattern; use Intelligent-Tiering when you do not.
- CloudFront and an S3 gateway endpoint often save more than any storage class change.
- Fewer requests and fewer, smaller objects cut several bill lines at once.
- NAT Gateway charges for S3 traffic hide under EC2, so look there too.
- Next up is **Compute Cost Optimization**, which applies the same thinking to EC2, containers and Lambda: rightsizing, Savings Plans, Spot and Graviton.
