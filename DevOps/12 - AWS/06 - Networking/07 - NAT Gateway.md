# NAT Gateway

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-nat-gateway

Kartik was the only DevOps engineer at an edtech company in Pune that turned recorded lectures into short revision videos. Twenty four worker servers pulled raw video from S3, transcoded it and pushed the results back. During a security review the team moved all of them into private subnets with no public IPs. That part went well. The trouble was that the workers also called a payment partner's API to unlock paid courses, and the partner only accepted requests from IP addresses on an allow list.

Kartik created one NAT gateway in `ap-south-1a`, pointed every private subnet at it, sent its Elastic IP to the partner and called it done. Three weeks later two things happened in the same week. A short networking problem in that one zone cut outbound access for all 24 workers, including the 12 sitting in `ap-south-1b`, and course unlocks failed for 35 minutes. Then the monthly bill arrived with a line nobody expected: about 9,200 GB of NAT gateway data processing, close to ₹44,000, almost all of it video going to and from S3.

Neither problem was a bug in AWS. Both came from not knowing how a NAT gateway works, where it lives and what it charges for. This lesson covers exactly that.

![Map of this topic. At the top is a black header node, NAT Gateway, pointing to six parts. Outbound only access, private servers reach out. CLI and Terraform, create, route and verify. How a packet travels, private subnet to internet. Kartik's NAT bill, 9 TB through one zone. Zones, limits and cost, one per AZ, ports and GB. And interview questions, what they really ask.](../images/aws-nat-gateway/1796033516824-960438450.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a NAT Gateway Is

> 💡 **In one line**
> 
> A NAT gateway is a managed AWS service that lets instances in private subnets start connections to the internet or other networks, while nothing outside can start a connection back to them.

NAT stands for **Network Address Translation**. A server in a private subnet has only a private IP like `10.0.11.24`, which means nothing on the internet. When that server calls an outside API, the NAT gateway replaces the private source address with its own public address, remembers the mapping, and sends the reply back to the right server when it returns.

Three facts shape everything else in this lesson:

- **It is outbound only:** connections must start from inside. A NAT gateway never accepts a new inbound connection, so your private servers stay unreachable.
- **It is zonal:** a standard NAT gateway is created in one subnet, which means one Availability Zone. If that zone has trouble, so does the gateway.
- **It is fully managed:** AWS patches it, scales it from 5 Gbps up to 100 Gbps automatically, and you never log in to it. You pay per hour and per GB it processes.

---

## 2. How a Packet Travels Through It

Follow one request from a worker to the payment API. The NAT gateway sits in a **public** subnet, and the private subnet's route table sends all internet bound traffic to it.

![Flow of one outbound request from top to bottom. A worker at 10.0.11.24 in a private subnet with no public IP sends a packet. The private route table sends 0.0.0.0/0 to the NAT gateway. The NAT gateway, highlighted in yellow, rewrites the source address to its Elastic IP 13.235.41.87. The public route table sends 0.0.0.0/0 to the internet gateway. The internet gateway sends it out to the payment API. At the bottom, in black, the reply comes back and the NAT gateway maps it to 10.0.11.24.](../images/aws-nat-gateway/1796033517669-288660799.png)

*Two route tables do the work: private to NAT, then public to the internet gateway.*

The partner's server sees the request coming from `13.235.41.87`, the NAT gateway's Elastic IP. That is why a NAT gateway is the standard answer when a third party asks for a fixed IP to allow list.

Two route tables are involved, and both must be right:

| Route table | Destination | Target | Why |
|---|---|---|---|
| Private (workers) | 10.0.0.0/16 | local | Talk to anything inside the VPC |
| Private (workers) | 0.0.0.0/0 | nat-0b7e2c4a9d1f36508 | Everything else goes through the NAT gateway |
| Public (NAT lives here) | 10.0.0.0/16 | local | Return traffic reaches private subnets |
| Public (NAT lives here) | 0.0.0.0/0 | igw-0e5a8c1d3b7f29604 | The NAT gateway itself reaches the internet |

---

## 3. Public vs Private NAT Gateways

When you create a NAT gateway you pick a connectivity type. Most people only ever use the public one, but the private type solves a real problem in large networks.

|  | Public NAT gateway | Private NAT gateway | Internet gateway |
|---|---|---|---|
| Where it sits | Public subnet | Any subnet | Attached to the VPC |
| Elastic IP needed | Yes, one per gateway | No, uses a private IP | No |
| Reaches the internet | Yes, through an internet gateway | No | Yes |
| Typical use | Private servers calling outside APIs | Overlapping CIDRs via Transit Gateway or VPN | Public subnets with public IPs |
| Inbound connections from outside | Never | Never | Yes, if security groups allow |
| Cost | Per hour plus per GB | Per hour plus per GB | No charge for the gateway |

A **private NAT gateway** translates to a private IP from its subnet. Teams use it when a VPC must reach an on premises network or another VPC whose address range overlaps or must not see the original range.

> **Note**
> 
> Security groups cannot be attached to a NAT gateway. Control what goes through it with the security groups on your instances and the network ACLs on the subnets.

---

## 4. Creating One with the AWS CLI and Terraform

Here is the minimum to give one private subnet outbound access. The subnet and route table IDs come from your own VPC.

```bash
EIP_ALLOC=$(aws ec2 allocate-address --domain vpc --query AllocationId --output text)

NAT_ID=$(aws ec2 create-nat-gateway \
  --subnet-id subnet-0a3c9e1b7d2f45806 \
  --allocation-id "$EIP_ALLOC" \
  --tag-specifications 'ResourceType=natgateway,Tags=[{Key=Name,Value=nat-1a}]' \
  --query NatGateway.NatGatewayId --output text)

aws ec2 wait nat-gateway-available --nat-gateway-ids "$NAT_ID"

aws ec2 create-route \
  --route-table-id rtb-0d4f7a2c9e1b38605 \
  --destination-cidr-block 0.0.0.0/0 \
  --nat-gateway-id "$NAT_ID"
```

*Allocate an Elastic IP, create the NAT gateway in a **public** subnet, wait until it is ready, then add the default route to the **private** route table.*

The gateway takes a minute or two to move from `pending` to `available`, which is why the `wait` command matters in scripts. Then check it:

```bash
aws ec2 describe-nat-gateways \
  --filter Name=vpc-id,Values=vpc-07c2e9a4b1d3f5806 \
  --query 'NatGateways[].[NatGatewayId,SubnetId,State,NatGatewayAddresses[0].PublicIp]' \
  --output text
```

```plaintext
nat-0b7e2c4a9d1f36508	subnet-0a3c9e1b7d2f45806	available	13.235.41.87
```

Finally, prove it from a private server. This command asks an AWS service which IP the request came from. On one of Kartik's workers the output looks like this; your IP will differ:

```bash
curl -s https://checkip.amazonaws.com
```

```plaintext
13.235.41.87
```

#### The same thing in Terraform

In real projects this lives in code. This version creates one NAT gateway per zone and adds the route to each zone's own private route table.

```hcl
locals {
  zones = ["ap-south-1a", "ap-south-1b"]
}

resource "aws_eip" "nat" {
  for_each = toset(local.zones)
  domain   = "vpc"

  tags = {
    Name = "nat-${each.key}"
  }
}

resource "aws_nat_gateway" "this" {
  for_each      = toset(local.zones)
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags = {
    Name = "nat-${each.key}"
  }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_route" "private_default" {
  for_each               = toset(local.zones)
  route_table_id         = aws_route_table.private[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[each.key].id
}
```

*`depends_on` makes sure the internet gateway exists first, because a public NAT gateway is useless without it.*

---

## 5. One per Zone, and the Cost Trap

Kartik's two problems map to two design rules.

#### Rule one: one NAT gateway per Availability Zone

When every private subnet points to a single NAT gateway in `ap-south-1a`, servers in `ap-south-1b` depend on a zone they do not even run in. They also pay inter zone data transfer on every byte they send. The fix is a NAT gateway in each zone, with each zone's private route table pointing to its own gateway.

![High availability NAT design. Top row: private subnet 1a with 12 worker servers and private subnet 1b with 12 worker servers. Middle row: NAT gateway 1a in a public subnet with its own Elastic IP, NAT gateway 1b in a public subnet with its own Elastic IP, both in yellow, and an S3 gateway endpoint that is free and skips the NAT. Each private subnet sends internet traffic to the NAT gateway in its own zone, and sends S3 traffic over dashed lines to the S3 gateway endpoint. Both NAT gateways connect to the internet gateway at the bottom, in black, with two IPs on the partner's allow list.](../images/aws-nat-gateway/1796033519520-530962495.png)

*Each zone uses its own NAT gateway, and S3 traffic never touches a NAT at all.*

#### Rule two: keep bulk AWS traffic off the NAT

A NAT gateway charges for every GB it processes, in both directions. In the Mumbai Region that is about $0.056 per GB at the time of writing, on top of the hourly charge. Kartik's workers moved about 9 TB of video to and from S3 through the NAT every month. A **gateway VPC endpoint** for S3 has no hourly or data charge and sends that traffic straight to S3 over the AWS network.

```hcl
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.ap-south-1.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [for rt in aws_route_table.private : rt.id]
}
```

*The endpoint adds an S3 prefix list route to each private route table. That route is more specific than `0.0.0.0/0`, so S3 traffic takes it.*

> 💡 **The question to ask about any NAT bill**
> 
> Which destinations make up the GB? Traffic to S3 and DynamoDB can use free gateway endpoints, many other AWS services offer interface endpoints, and a large monthly NAT line usually means AWS to AWS traffic is taking the long way round.

---

## 6. Limits, Metrics and Troubleshooting

A NAT gateway is managed, but it still has limits you can hit under load.

| Limit or behaviour | Value | What you see when you hit it |
|---|---|---|
| Bandwidth | Starts at 5 Gbps, scales to 100 Gbps | Rarely a problem for most workloads |
| Connections per destination | About 55,000 at once per NAT IP to one IP, port and protocol | ErrorPortAllocation goes above zero, new connections fail |
| Idle timeout | 350 seconds | Long idle connections get reset, IdleTimeoutCount rises |
| Extra IPs | Secondary IPs can be added, up to 8 per gateway within your quota | More ports to busy destinations |
| Security groups | Not supported | Use instance security groups and network ACLs |

The metrics live in CloudWatch under the `AWS/NATGateway` namespace. This checks port allocation errors over the last day:

```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/NATGateway \
  --metric-name ErrorPortAllocation \
  --dimensions Name=NatGatewayId,Value=nat-0b7e2c4a9d1f36508 \
  --start-time 2026-11-29T00:00:00Z --end-time 2026-11-30T00:00:00Z \
  --period 86400 --statistics Sum
```

```plaintext
{
    "Label": "ErrorPortAllocation",
    "Datapoints": [
        {
            "Timestamp": "2026-11-29T00:00:00+00:00",
            "Sum": 0.0,
            "Unit": "Count"
        }
    ]
}
```

Other useful metrics are `BytesOutToDestination` and `BytesInFromDestination` for cost questions, `ActiveConnectionCount` for load, and `PacketsDropCount` for drops. When a private server cannot reach the internet, check in this order: the private route table has `0.0.0.0/0` to the NAT, the NAT is in a public subnet, that public subnet routes `0.0.0.0/0` to an internet gateway, and the instance security group and subnet ACLs allow the traffic out and back.

---

## 7. Kartik's Fix, Step by Step

Here is what Kartik changed over one afternoon, all in Terraform:

1. **Second NAT gateway:** created `nat-1b` in the public subnet of `ap-south-1b` with its own Elastic IP.
2. **Per zone routes:** gave each zone its own private route table, each pointing `0.0.0.0/0` at the NAT in the same zone.
3. **Allow list:** sent the second Elastic IP to the payment partner before switching any traffic.
4. **S3 endpoint:** added a gateway endpoint for S3 to both private route tables.
5. **Proof:** ran `curl -s https://checkip.amazonaws.com` from one worker in each zone and saw two different NAT IPs.
6. **Alarms:** added CloudWatch alarms on `ErrorPortAllocation` and a daily check on `BytesOutToDestination`.

The next month NAT data processing fell from about 9,200 GB to about 600 GB, roughly ₹2,900, because video now went to S3 through the free endpoint. Two gateways cost about ₹7,000 in hourly charges instead of ₹3,500, so the NAT line dropped from about ₹47,500 to about ₹10,000. A later zone issue in `ap-south-1a` no longer touched the workers in `ap-south-1b`.

---

## 8. Common Myths

**✅ Pros**

- Reality: a NAT gateway is outbound only; nothing outside can start a connection through it.
- Reality: a standard NAT gateway lives in one zone, so resilient designs use one per zone.
- Reality: data processing is charged per GB, often more than the hourly charge.
- Reality: S3 and DynamoDB traffic can skip the NAT entirely with free gateway endpoints.

**❌ Cons**

- Myth: a NAT gateway exposes private servers to the internet.
- Myth: one NAT gateway covers the whole Region safely.
- Myth: you only pay for the hours it runs.
- Myth: all traffic from a private subnet must go through the NAT.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating the NAT gateway in a private subnet | It has no route to an internet gateway, so nothing works | Always place a public NAT gateway in a public subnet |
| Adding the NAT route to the public route table | Public instances lose direct internet access | Add 0.0.0.0/0 to nat only in private route tables |
| One NAT gateway for every zone | One zone failure cuts outbound for all, plus cross zone charges | One NAT gateway per zone with per zone route tables |
| Sending S3 traffic through the NAT | Huge per GB processing charges | Add an S3 gateway endpoint |
| Deleting the NAT but keeping the Elastic IP | An unused public IPv4 address keeps billing | Release the Elastic IP after deleting the gateway |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does a NAT gateway do? | Outbound only translation for private subnets, source rewritten to its IP, replies mapped back |
| Where does it live and what does it need? | Public subnet, Elastic IP, internet gateway, private route 0.0.0.0/0 to nat |
| How do you make it highly available? | One per Availability Zone, each zone's private route table points to its own |
| Your NAT bill is huge. What do you check? | BytesOutToDestination, gateway endpoints for S3 and DynamoDB, cross zone traffic |
| NAT gateway vs NAT instance? | Managed and scaling vs self managed EC2 with source/destination check off |
| Connections fail under load. Why? | Port exhaustion to one destination, ErrorPortAllocation, add secondary IPs |

#### A weak answer and a strong one

> A NAT gateway gives internet to private subnets. You create it and add it to the route table.

> A NAT gateway lets private subnets start outbound connections while staying unreachable from outside. A public one sits in a public subnet with an Elastic IP and uses the internet gateway, and each zone gets its own so one zone failure does not cut everyone off. It charges per hour and per GB, so I keep S3 traffic on a gateway endpoint. On my last project that took our NAT processing from about 9 TB to 600 GB a month.

The strong answer covers placement, high availability and cost, and ends with a real number. That invites the interviewer to ask about the S3 endpoint, which the candidate can explain well.

---

## 11. Try This Today

Most of this is free. The last step costs a few rupees if you choose to run it.

- **Free:** write the Terraform from section 4 for a VPC with two public and two private subnets, then run `terraform init` and `terraform validate`. No AWS account is needed for that.
- **Free:** open the AWS Pricing Calculator, add a NAT gateway in Asia Pacific (Mumbai) and compare 100 GB and 5 TB of monthly data processing.
- **Free:** in the VPC console, check every private route table in your account and note which NAT gateway and zone each one points to.
- **Optional, about ₹5:** create a NAT gateway for 15 minutes, run `curl -s https://checkip.amazonaws.com` from a private instance, then delete the gateway and release the Elastic IP.

---

## 12. Key Takeaways

- A NAT gateway gives private subnets outbound only access by rewriting the source IP to its own.
- A public NAT gateway lives in a public subnet with an Elastic IP and needs an internet gateway; private subnets route 0.0.0.0/0 to it.
- It is zonal, so production designs run one per Availability Zone with per zone route tables.
- It charges per hour and per GB processed; gateway endpoints keep S3 and DynamoDB traffic off it.
- Watch ErrorPortAllocation and the byte metrics in CloudWatch to catch port exhaustion and cost surprises.
- Next up is **NAT Instance**, which shows how to build the same outbound path on your own EC2 instance and when that cheaper, hands on option still makes sense.
