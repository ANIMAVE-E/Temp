# VPC Endpoints

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vpc-endpoints

Advik ran DevOps for an edtech company in Hyderabad that streamed recorded lectures to about 3 lakh students. Every night a fleet of EC2 workers in private subnets pulled raw lecture videos from S3, transcoded them into HLS chunks and wrote them back. On top of that, the EKS nodes pulled container images from ECR dozens of times an hour during scale outs. Everything worked. Then the finance team asked why the AWS bill had a line called *NAT Gateway* that cost more than the EC2 workers themselves.

Advik opened Cost Explorer and found it: about ₹2.2 lakh a month in NAT gateway data processing. The workers moved roughly 40 TB a month to and from S3, and every byte went out through the NAT gateway, which charges per GB processed, roughly ₹4 to ₹5 in Mumbai. The traffic never left AWS, yet the company paid as if it went to the internet. Advik had two weeks before the next budget review.

![Map of this topic. At the top is a black header node, VPC Endpoints, pointing to six parts. What endpoints are, reaching AWS services without NAT. Gateway endpoints, for S3 and DynamoDB, free. Policies, to lock down who and what. Interface endpoints, with network interfaces and private DNS. Advik's NAT bill, from ₹2.2 lakh to ₹22,000. And interview questions, what they really ask.](../images/aws-vpc-endpoints/1796033297013-695416613.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VPC Endpoints Are

> 💡 **In one line**
> 
> A VPC endpoint lets resources in a VPC reach AWS services such as S3, DynamoDB, ECR or STS over the AWS network using private routing, without an internet gateway, NAT gateway or public IP.

Without an endpoint, an instance in a private subnet reaches `s3.ap-south-1.amazonaws.com` by sending traffic to the NAT gateway, which sends it to the service's public endpoint. With an endpoint, the same request takes a private path. There are two main types, built very differently:

- **Gateway endpoints:** a target you add to route tables. Available for S3 and DynamoDB only. No hourly or data charge.
- **Interface endpoints:** elastic network interfaces with private IPs in your subnets, powered by PrivateLink, the topic you just finished. Available for most AWS services. Charged per Availability Zone per hour plus per GB.

A third type, the **Gateway Load Balancer endpoint**, sends traffic to a fleet of firewall appliances. It is used for network inspection rather than for reaching AWS services.

---

## 2. Gateway vs Interface Endpoints

|  | Gateway endpoint | Interface endpoint |
|---|---|---|
| Services | S3 and DynamoDB | Most AWS services, including S3 |
| How it works | Prefix list route in route tables | ENI with a private IP per subnet |
| Cost | Free | Per AZ per hour plus per GB processed |
| Security groups | Not supported, use endpoint policy | Yes, on the ENI |
| Reachable from on premises or peered VPCs | No | Yes, over VPN, Direct Connect, peering or TGW |
| DNS | Uses the normal public service name | Private DNS maps the service name to private IPs |
| Scope | Same Region only | Same Region, with cross Region support for some services |

The rule most teams follow: always add the free S3 and DynamoDB gateway endpoints to every VPC, then add interface endpoints only for services your private workloads call heavily or must reach without internet access at all.

---

## 3. How a Gateway Endpoint Routes Traffic

![Gateway endpoint path. Top row: a video worker in a private subnet sends a request to S3. The route table picks the most specific matching route, highlighted in yellow. That route is the S3 prefix list with the gateway endpoint as its target, also yellow. Second row: the gateway endpoint, which has no hourly charge, delivers the traffic to Amazon S3 buckets in ap-south-1, shown in black.](../images/aws-vpc-endpoints/1796033299286-80236090.png)

*The S3 prefix list route is more specific than 0.0.0.0/0, so S3 traffic skips the NAT gateway.*

When you associate a gateway endpoint with a route table, AWS adds a route whose destination is a **managed prefix list** of all S3 IP ranges in that Region. Because the prefix list routes are more specific than the default `0.0.0.0/0` route to the NAT gateway, S3 traffic now takes the endpoint path. No app change, no DNS change.

---

## 4. Creating the S3 Gateway Endpoint

```bash
aws ec2 create-vpc-endpoint \
  --vpc-endpoint-type Gateway \
  --vpc-id vpc-0c1d2e3f4a5b60789 \
  --service-name com.amazonaws.ap-south-1.s3 \
  --route-table-ids rtb-0d1e2f3a4b5c60799 rtb-0d1e2f3a4b5c60800 \
  --policy-document file://eppolicy.json \
  --query 'VpcEndpoint.[VpcEndpointId,VpcEndpointType,State]' \
  --output text
```

*Associate it with every private route table. A route table you forget keeps sending S3 traffic through NAT.*

```plaintext
vpce-0b1c2d3e4f5a60788	Gateway	available
```

Check that the route really landed in the route table. On Advik's account the output looked like this; your IDs will differ.

```bash
aws ec2 describe-route-tables \
  --route-table-ids rtb-0d1e2f3a4b5c60799 \
  --query 'RouteTables[0].Routes[].[DestinationCidrBlock,DestinationPrefixListId,GatewayId,NatGatewayId]' \
  --output text
```

```plaintext
10.40.0.0/16	None	local	None
0.0.0.0/0	None	None	nat-0a9b8c7d6e5f40321
None	pl-78a54011	vpce-0b1c2d3e4f5a60788	None
```

The third line is the new one: destination is the S3 prefix list, target is the endpoint.

---

## 5. Creating Interface Endpoints for ECR and Friends

The EKS nodes needed more than S3. Pulling an image from ECR calls the ECR API, the Docker registry endpoint and S3 for the image layers. Nodes also call STS for IAM roles and CloudWatch Logs for log shipping. Advik created the four interface endpoints with one small script.

```bash
#!/usr/bin/env bash
set -euo pipefail

VPC_ID="vpc-0c1d2e3f4a5b60789"
SUBNETS=(subnet-0a1b2c3d4e5f60711 subnet-0a1b2c3d4e5f60722)
SG_ID="sg-0e1f2a3b4c5d60733"

for svc in ecr.api ecr.dkr sts logs; do
  aws ec2 create-vpc-endpoint \
    --vpc-endpoint-type Interface \
    --vpc-id "$VPC_ID" \
    --service-name "com.amazonaws.ap-south-1.${svc}" \
    --subnet-ids "${SUBNETS[@]}" \
    --security-group-ids "$SG_ID" \
    --private-dns-enabled \
    --query 'VpcEndpoint.[ServiceName,VpcEndpointId,State]' \
    --output text
done
```

*The security group must allow inbound 443 from the VPC CIDR, because every call to these services is HTTPS.*

```plaintext
com.amazonaws.ap-south-1.ecr.api	vpce-0a11b22c33d44e551	pending
com.amazonaws.ap-south-1.ecr.dkr	vpce-0a11b22c33d44e552	pending
com.amazonaws.ap-south-1.sts	vpce-0a11b22c33d44e553	pending
com.amazonaws.ap-south-1.logs	vpce-0a11b22c33d44e554	pending
```

After a minute or two the endpoints turn `available`. With private DNS on, the normal service hostname now resolves to private IPs from inside the VPC:

```bash
dig +short api.ecr.ap-south-1.amazonaws.com
```

```plaintext
10.40.11.82
10.40.27.140
```

#### The DNS settings private DNS depends on

Private DNS only works when two VPC attributes are on: `enableDnsSupport` and `enableDnsHostnames`. The default VPC has both, but VPCs built by older templates often have hostnames switched off, and then endpoint creation with private DNS fails. Check them first.

```bash
aws ec2 describe-vpc-attribute --vpc-id vpc-0c1d2e3f4a5b60789 --attribute enableDnsHostnames --query 'EnableDnsHostnames.Value'
aws ec2 modify-vpc-attribute --vpc-id vpc-0c1d2e3f4a5b60789 --enable-dns-hostnames '{"Value":true}'
```

*The first command reads the setting, the second turns it on. Run the same check for enableDnsSupport.*

```plaintext
false
```

That `false` was exactly what Advik saw in the production VPC, which had been created by an old CloudFormation template three years earlier.

![Choosing an endpoint type. At the top, a private subnet calls an AWS service. It branches three ways. Gateway endpoint, for S3 or DynamoDB, in yellow. Interface endpoint, for services such as ECR, STS, CloudWatch Logs and SQS, in yellow. Interface endpoint for S3, when access comes from on premises or a peered network, in white. All three lead to the black outcome node: no NAT needed, traffic stays private.](../images/aws-vpc-endpoints/1796033300860-769522355.png)

*Free gateway endpoints first, interface endpoints for everything else your private workloads call.*

---

## 6. Endpoint Policies and Bucket Policies

An endpoint is also a control point. An **endpoint policy** limits what can be done through that endpoint. Advik allowed only the company's two video buckets, plus the AWS owned bucket that serves ECR image layers in Mumbai.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "OnlyCompanyBuckets",
      "Effect": "Allow",
      "Principal": "*",
      "Action": ["s3:GetObject", "s3:PutObject", "s3:ListBucket"],
      "Resource": [
        "arn:aws:s3:::lectures-raw-prod",
        "arn:aws:s3:::lectures-raw-prod/*",
        "arn:aws:s3:::lectures-hls-prod",
        "arn:aws:s3:::lectures-hls-prod/*"
      ]
    },
    {
      "Sid": "EcrImageLayers",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::prod-ap-south-1-starport-layer-bucket/*"
    }
  ]
}
```

*eppolicy.json: stops a compromised worker from copying data to some other S3 bucket through this endpoint.*

The other direction is a **bucket policy** that only accepts requests coming through the endpoint, using the `aws:SourceVpce` condition key.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyUnlessFromVpce",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": [
        "arn:aws:s3:::lectures-raw-prod",
        "arn:aws:s3:::lectures-raw-prod/*"
      ],
      "Condition": {
        "StringNotEquals": {
          "aws:SourceVpce": "vpce-0b1c2d3e4f5a60788"
        }
      }
    }
  ]
}
```

> **Note**
> 
> Test a deny like this carefully. It also blocks the S3 console and your laptop, because those requests do not come through the endpoint. Real policies usually add an exception for a break glass admin role.

---

## 7. Advik's Fix, Step by Step

1. **Measure:** in Cost Explorer, group NAT gateway cost by usage type to confirm data processing, not hours, is the problem.
2. **Gateway first:** add the free S3 and DynamoDB gateway endpoints to every private route table.
3. **Interface next:** add `ecr.api`, `ecr.dkr`, `sts` and `logs` in two Availability Zones.
4. **Lock down:** attach the endpoint policy and add the `aws:SourceVpce` bucket policy.
5. **Verify:** watch the NAT gateway `BytesOutToDestination` metric in CloudWatch drop the same night.
6. **Codify:** move everything into Terraform so every new VPC gets the endpoints by default.

```hcl
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.ap-south-1.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = var.private_route_table_ids
}

resource "aws_vpc_endpoint" "interface" {
  for_each = toset(["ecr.api", "ecr.dkr", "sts", "logs"])

  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.ap-south-1.${each.key}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = var.private_subnet_ids
  security_group_ids  = [var.endpoint_sg_id]
  private_dns_enabled = true
}
```

*One free gateway endpoint and four interface endpoints, the same setup Advik built by hand.*

The next bill told the story. NAT gateway charges fell from about ₹2.2 lakh to about ₹14,000, and the four interface endpoints cost about ₹8,000. A monthly total near ₹22,000, and the budget review took five minutes.

> 💡 **The real lesson**
> 
> NAT gateways charge for every GB they process, even when the destination is an AWS service in the same Region. Any private workload that talks a lot to S3 or ECR is quietly paying that tax until someone adds endpoints.

---

## 8. Common Myths

**✅ Pros**

- Reality: gateway endpoints for S3 and DynamoDB have no hourly or data charge.
- Reality: with gateway endpoints, apps keep using the normal S3 hostname.
- Reality: interface endpoints cost money per AZ, so add them where traffic justifies it.
- Reality: on premises servers need an interface endpoint, not a gateway endpoint.

**❌ Cons**

- Myth: every VPC endpoint is billed per hour.
- Myth: you must change app code or SDK settings to use an S3 endpoint.
- Myth: you should create an interface endpoint for every AWS service.
- Myth: a gateway endpoint works from on premises over Direct Connect.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Associating only one route table | Other subnets still pay NAT for S3 | Associate every private route table |
| ECR endpoints without the S3 endpoint | Image layer downloads still go through NAT | Always pair ECR endpoints with S3 |
| Endpoint policy without the ECR layer bucket | Image pulls fail with access denied | Allow the Region's starport layer bucket |
| No inbound 443 on the endpoint security group | SDK calls hang and time out | Allow 443 from the VPC CIDR |
| DNS hostnames switched off in the VPC | Private DNS cannot be enabled on the endpoint | Turn on enableDnsSupport and enableDnsHostnames |
| Expecting a gateway endpoint for a bucket in another Region | Traffic to that bucket still uses NAT | Gateway endpoints are same Region only |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Gateway vs interface endpoint? | Route table prefix list vs ENI, S3 and DynamoDB only vs most services, free vs paid |
| Why is the NAT bill high? | Per GB processing for AWS service traffic, fixed with endpoints |
| How do you restrict a bucket to the VPC? | Bucket policy with aws:SourceVpce, plus an endpoint policy |
| What does ECR need in a private cluster? | ecr.api, ecr.dkr, the S3 gateway endpoint, often sts and logs |
| Can on premises use a gateway endpoint? | No, use an S3 interface endpoint over VPN or Direct Connect |

#### A weak answer and a strong one

> VPC endpoints let you connect to AWS services privately.

> There are two kinds. Gateway endpoints exist for S3 and DynamoDB, add a prefix list route to the route table and cost nothing. Interface endpoints are PrivateLink ENIs with private DNS, available for most services and billed per AZ hour and per GB. I cut a ₹2.2 lakh monthly NAT bill to about ₹22,000 by adding the S3 gateway endpoint and ECR, STS and Logs interface endpoints.

The strong answer explains the mechanism behind each type, its cost and a real result with numbers.

---

## 11. Try This Today

- **List gateway services:** run `aws ec2 describe-vpc-endpoint-services --filters Name=service-type,Values=Gateway --query 'ServiceNames' --region ap-south-1`. The call is free, and you should see S3 and DynamoDB.
- **Create:** an S3 gateway endpoint in your default VPC and associate its main route table. It costs nothing.
- **Inspect:** run `aws ec2 describe-route-tables` and find the new route with a `pl-` destination.
- **Clean up:** delete it with `aws ec2 delete-vpc-endpoints` if you do not want to keep it, though leaving it is harmless.

---

## 12. Key Takeaways

- VPC endpoints let private workloads reach AWS services without NAT or the internet.
- Gateway endpoints are free, cover S3 and DynamoDB and work through route table prefix lists.
- Interface endpoints are PrivateLink ENIs with private DNS, billed per AZ hour and per GB.
- Endpoint policies and aws:SourceVpce bucket policies turn endpoints into a security control.
- Adding S3 and ECR endpoints is often the single biggest NAT gateway saving in an AWS account.
- Next up is **VPN**, which connects your office or data centre to a VPC over an encrypted tunnel across the internet.
