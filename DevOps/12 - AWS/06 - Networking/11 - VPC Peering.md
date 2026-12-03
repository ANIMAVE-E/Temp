# VPC Peering

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vpc-peering

Myra was a platform engineer at a healthtech company in Chennai that ran appointment booking for 600 clinics. The production app lived in one AWS account, in a VPC with the range `10.0.0.0/16` in the Mumbai region. The data team had its own AWS account and VPC, also in Mumbai, where nightly reporting jobs read about 200 GB from a PostgreSQL read replica.

The problem was how they read it. The replica was marked publicly accessible, and the reporting jobs reached it through a NAT gateway and over its public endpoint. That meant patient appointment data travelled through public IP addresses, a security group rule allowed port 5432 from the NAT gateway's Elastic IP, and the data team's account paid about ₹30,000 a month in NAT gateway processing charges for roughly 6 TB of traffic. An internal audit flagged it, and Myra was asked to make the database private within two weeks.

Myra's first attempt failed in ten seconds. The peering request failed because the data team's VPC also used `10.0.0.0/16`. Both teams had accepted the same default range when creating their VPCs. That failure turned out to be the most useful lesson of the whole project.

![Map of this topic. At the top is a black header node, VPC Peering, pointing to six parts. What peering is, a private VPC to VPC link. The rules, no overlapping ranges and no transit. Request and accept, peering connection states and accounts. Myra's data link, moving traffic off the public internet. Routes and security, needed on both sides every time. And interview questions, what they really ask.](../images/aws-vpc-peering/1796023469781-355380344.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VPC Peering Is

> 💡 **In one line**
> 
> VPC peering is a one to one private network connection between two VPCs, in the same or different accounts and regions, that lets resources in each VPC reach the other using private IP addresses as if they were on the same network.

A peering connection has an ID that starts with `pcx-`. It is not a gateway or an appliance you size or patch. AWS builds it into the existing VPC networking, so there is no single point of failure and no bandwidth bottleneck of its own. Traffic stays on the AWS global network and never crosses the public internet, and traffic between regions is encrypted.

There is no hourly charge for a peering connection. You pay normal data transfer: traffic inside the same Availability Zone is free, and traffic that crosses Availability Zones or regions is charged at the usual rates.

---

## 2. The Rules You Cannot Bend

- **No overlapping CIDRs:** the two VPCs cannot have overlapping IPv4 ranges. If they do, the request fails. This is what stopped Myra.
- **Not transitive:** if A is peered with B and B with C, A still cannot reach C through B. Every pair that needs to talk needs its own peering connection.
- **No edge to edge routing:** a VPC cannot use its peer's internet gateway, NAT gateway, VPN connection, Direct Connect link or gateway endpoint.
- **One connection per pair:** you cannot create two peering connections between the same two VPCs.
- **Quotas:** a VPC can have 50 active peering connections by default, adjustable up to 125.

![Peering is not transitive. Top row: VPC A, production, is peered with VPC B, shared services, and VPC B is peered with VPC C, analytics. Second row: traffic from A to C through B is dropped, because there is no transit through a peered VPC. The fix, shown as the black node, is to peer A and C directly or move to Transit Gateway.](../images/aws-vpc-peering/1796023471229-920157904.png)

*B is not a router. Peering only connects the two VPCs at each end.*

Non transitive peering gets expensive to manage fast. A full mesh of *n* VPCs needs *n(n-1)/2* connections.

| VPCs to connect | Peering connections for a full mesh | Practical choice |
|---|---|---|
| 2 | 1 | VPC peering |
| 3 | 3 | VPC peering |
| 5 | 10 | Peering works, but routes start to sprawl |
| 10 | 45 | Transit Gateway |
| 20 | 190 | Transit Gateway |

---

## 3. Request, Accept and the Connection States

Peering is a handshake. The **requester** VPC asks, and the owner of the **accepter** VPC must accept, even inside one account. Myra rebuilt the data team's VPC, which only had two instances, with `10.20.0.0/16`, then sent the request from the production account.

```bash
aws ec2 create-vpc-peering-connection \
  --vpc-id vpc-0a91c3e7d5b2f4086 \
  --peer-vpc-id vpc-07e4b2d9c1a6f3580 \
  --peer-owner-id 210987654321 \
  --peer-region ap-south-1
```

*`--peer-owner-id` is needed for another account and `--peer-region` for another region.*

A trimmed response from AWS CLI v2; your IDs and times will differ.

```plaintext
{
    "VpcPeeringConnection": {
        "AccepterVpcInfo": {
            "OwnerId": "210987654321",
            "VpcId": "vpc-07e4b2d9c1a6f3580",
            "Region": "ap-south-1"
        },
        "ExpirationTime": "2026-12-07T09:14:22+00:00",
        "RequesterVpcInfo": {
            "CidrBlock": "10.0.0.0/16",
            "OwnerId": "123456789012",
            "VpcId": "vpc-0a91c3e7d5b2f4086",
            "Region": "ap-south-1"
        },
        "Status": {
            "Code": "initiating-request",
            "Message": "Initiating Request to 210987654321"
        },
        "VpcPeeringConnectionId": "pcx-0f2d8a61c4b97e350"
    }
}
```

Notice `ExpirationTime`: a request not accepted within 7 days expires. The data team accepted it from their own account.

```bash
aws ec2 accept-vpc-peering-connection \
  --vpc-peering-connection-id pcx-0f2d8a61c4b97e350 \
  --profile data-team

aws ec2 describe-vpc-peering-connections \
  --vpc-peering-connection-ids pcx-0f2d8a61c4b97e350 \
  --query 'VpcPeeringConnections[0].Status.Code' --output text
```

```plaintext
active
```

| State | What it means |
|---|---|
| initiating-request | AWS is creating the request |
| pending-acceptance | Waiting for the accepter; expires after 7 days |
| failed | The request failed, for example because the CIDRs overlap |
| provisioning | Accepted and being set up |
| active | Ready, but traffic flows only after routes are added |
| rejected, expired, deleted | Not usable; create a new request if needed |

---

## 4. Routes and Security Groups: Both Sides, Every Time

An active peering connection carries nothing until both route tables know about it. Each side needs a route to the other side's CIDR with the `pcx-` ID as the target.

```bash
aws ec2 create-route \
  --route-table-id rtb-0c3e9a17b5d2f6084 \
  --destination-cidr-block 10.20.0.0/16 \
  --vpc-peering-connection-id pcx-0f2d8a61c4b97e350
```

*Run in the production account for the database subnets' route table, then the mirror command in the data account with destination 10.0.0.0/16.*

```plaintext
{
    "Return": true
}
```

![Path of one query across the peering connection. Top row: a reporting job at 10.20.33.14 in the analytics VPC sends traffic that matches the route table entry for 10.0.0.0/16 via pcx, then crosses the peering link on the private AWS network. Second row: db-sg in the app VPC allows 5432 from 10.20.32.0/20, and the packet reaches the RDS read replica at 10.0.21.37, which is private, shown as the black node.](../images/aws-vpc-peering/1796023470512-271593803.png)

*Route out, cross the peering link, pass the security group. The reply needs the mirror route on the other side.*

Then open the port. Myra allowed PostgreSQL only from the data team's private subnets, not the whole VPC range.

```bash
aws ec2 authorize-security-group-ingress \
  --group-id sg-0d8b3f1e6a2c97405 \
  --protocol tcp --port 5432 \
  --cidr 10.20.32.0/20
```

Within one region, a security group rule can also reference a security group in the peer VPC by ID. Across regions you must use CIDR ranges.

> **Note**
> 
> If instances use public DNS hostnames, turn on DNS resolution for the peering connection with `aws ec2 modify-vpc-peering-connection-options` and `AllowDnsResolutionFromRemoteVpc=true`. Then those hostnames resolve to private IPs across the link instead of public ones.

#### The same setup in Terraform

For two VPCs in the same account and region, one resource can request and accept together.

```hcl
resource "aws_vpc_peering_connection" "app_to_analytics" {
  vpc_id      = var.app_vpc_id
  peer_vpc_id = var.analytics_vpc_id
  auto_accept = true

  tags = {
    Name = "app-to-analytics"
  }
}

resource "aws_route" "app_to_analytics" {
  route_table_id            = var.app_route_table_id
  destination_cidr_block    = "10.20.0.0/16"
  vpc_peering_connection_id = aws_vpc_peering_connection.app_to_analytics.id
}

resource "aws_route" "analytics_to_app" {
  route_table_id            = var.analytics_route_table_id
  destination_cidr_block    = "10.0.0.0/16"
  vpc_peering_connection_id = aws_vpc_peering_connection.app_to_analytics.id
}
```

*Validated with `terraform validate`. Across accounts, the other account uses `aws_vpc_peering_connection_accepter` instead of `auto_accept`.*

---

## 5. Peering Compared with Other Options

|  | VPC peering | Transit Gateway | PrivateLink |
|---|---|---|---|
| Shape | One to one | Hub and spoke | One service to many consumers |
| Transitive | No | Yes, through route tables | Not applicable |
| Overlapping CIDRs | Not allowed | Not allowed for routed VPCs | Allowed |
| Cost model | Data transfer only | Per attachment hour plus per GB | Per endpoint hour plus per GB |
| Best for | A few VPCs that need full access | Many VPCs, VPN and Direct Connect | Exposing one service privately |

> 💡 **Think of it like a gate between two housing societies**
> 
> Peering is a private gate built between two societies next to each other. Residents of both can walk across. But if society B also has a gate to society C, residents of A cannot pass through B to reach C, and they cannot use B's main road exit either. Every pair of societies needs its own gate.

---

## 6. Myra's Fix, Step by Step

1. **Plan the ranges:** wrote a simple CIDR register: production 10.0.0.0/16, analytics 10.20.0.0/16, future VPCs 10.30 onwards. No team picks a range without it.
2. **Rebuild the small VPC:** recreated the analytics VPC with 10.20.0.0/16 and moved its two instances.
3. **Request and accept:** created the pcx from production and accepted it from the data account.
4. **Route both sides:** added 10.20.0.0/16 via pcx to the database route table, and 10.0.0.0/16 via pcx to the analytics private route table.
5. **Tighten security:** allowed 5432 from 10.20.32.0/20, removed the rule for the NAT gateway's Elastic IP, and turned off public access on the replica.
6. **Verify:** from a reporting host, `nc -zv -w 5 10.0.21.37 5432` succeeded, and the endpoint now resolved to a private address.

The first nightly run over the peering link finished 40 minutes faster, because traffic no longer went out through a NAT gateway and back in. The NAT processing charge for that traffic disappeared, leaving only small cross Availability Zone transfer costs. The audit item was closed in nine days, and the CIDR register stopped the next new VPC from repeating the overlap mistake.

---

## 7. Common Myths

**✅ Pros**

- Reality: peering has no hourly charge; you pay only data transfer across AZs or regions.
- Reality: peering is not transitive, so every pair needs its own connection.
- Reality: an active connection does nothing until routes exist on both sides.
- Reality: peering works across accounts and across regions.

**❌ Cons**

- Myth: peering is an expensive appliance billed per hour.
- Myth: peer A to B and B to C, and A can reach C.
- Myth: once a peering connection is active, traffic flows.
- Myth: both VPCs must be in the same account and region.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Every VPC on 10.0.0.0/16 | Peering fails with overlapping CIDRs | Keep a CIDR register before creating VPCs |
| Adding the route on one side only | Requests leave but replies never return | Add routes in both VPCs' route tables |
| Forgetting the security group | Routes are fine but connections time out | Allow the port from the peer's subnet range |
| Expecting to use the peer's NAT gateway | Internet traffic from the other VPC fails | Give each VPC its own egress, or use Transit Gateway |
| Building a 15 VPC mesh with peering | Over 100 connections and route sprawl | Move to Transit Gateway |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is VPC peering? | Private one to one link, same or cross account and region, no hourly charge |
| Is peering transitive? | No; also no edge to edge routing through the peer's gateways |
| Peering is active but nothing connects. Why? | Missing routes on either side, security groups, NACLs, DNS |
| Why might a peering request fail? | Overlapping CIDRs, or it expired after 7 days |
| Peering or Transit Gateway? | Few VPCs: peering; many VPCs or hybrid: Transit Gateway |

#### A weak answer and a strong one

> VPC peering connects two VPCs so they can talk to each other.

> VPC peering is a private one to one link between two VPCs, across accounts or regions, with no hourly fee. The CIDRs must not overlap, it is not transitive, and a VPC cannot use its peer's NAT or internet gateway. After acceptance you still add routes on both sides and open security groups. I used it to move a reporting workload off a public database endpoint, which removed a NAT gateway cost and made the replica private.

---

## 10. Try This Today

Everything here is free except a few rupees of instance time; use free tier instances in `ap-south-1`.

- **Create two VPCs:** lab-a with 10.1.0.0/16 and lab-b with 10.2.0.0/16, each with one subnet and one t3.micro or t2.micro instance.
- **Peer them:** create the peering connection from lab-a and accept it, then check the state is active.
- **Test before routing:** use Session Manager on the lab-a instance and run `ping` to the lab-b private IP. It fails.
- **Route and allow:** add routes on both sides and allow ICMP from 10.1.0.0/16 in lab-b's security group. Ping again and watch it work.
- **Clean up:** terminate the instances, delete the peering connection and both VPCs.

---

## 11. Key Takeaways

- VPC peering privately connects exactly two VPCs, across accounts and regions, with no hourly charge.
- CIDRs must not overlap, so plan IP ranges before you create VPCs.
- Peering is not transitive and does not share gateways between VPCs.
- Active is not enough: add routes on both sides and open security groups.
- A handful of VPCs suits peering; many VPCs need a hub.
- Next up is **Transit Gateway**, which connects many VPCs and on premises networks through one central hub with transitive routing.
