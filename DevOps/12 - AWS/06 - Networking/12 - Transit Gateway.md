# Transit Gateway

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-transit-gateway

Aarav was a cloud engineer at a payroll software company in Hyderabad that paid salaries for about 1,200 businesses. Over four years the AWS footprint had grown to 14 VPCs across five accounts: production, staging, six dev and QA environments, shared services for CI and logging, a security tooling VPC and a few more. They were all connected with VPC peering, one connection at a time, whenever someone needed two of them to talk.

By mid 2026 there were 38 peering connections and more than 50 route tables holding peering routes. A full mesh of 14 VPCs would need 91 connections, and nobody could say for sure which VPC could reach which. Adding a new VPC took Aarav about two days of peering requests, acceptances and route updates. Then an audit question arrived that nobody could answer quickly: can any dev VPC reach the production payroll database? It took a week of reading route tables to prove that one could, through a forgotten peering created for a data migration.

AWS Transit Gateway was built for exactly this moment, when point to point links stop being manageable. This lesson shows how it works, how its route tables keep environments apart, and how Aarav replaced the mesh.

![Map of this topic. At the top is a black header node, Transit Gateway, pointing to six parts. A regional hub, one router for many networks. CLI and Terraform, attach and route. Route tables, associate and propagate. Aarav's 91 peerings, 14 VPCs and one hub. Prod and dev apart, one table per group. And interview questions, what they really ask.](../images/aws-transit-gateway/1796033878905-324738871.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Transit Gateway Is

> 💡 **In one line**
> 
> AWS Transit Gateway is a managed regional router that connects many VPCs, VPN connections and Direct Connect gateways through one hub, with its own route tables deciding which network can reach which.

Instead of every VPC connecting to every other VPC, each network connects once to the Transit Gateway. That connection is called an **attachment**. The Transit Gateway then routes traffic between attachments based on its route tables, which you control.

The main attachment types are:

- **VPC:** the most common. You choose one subnet per Availability Zone, and the Transit Gateway places a network interface in each.
- **Site-to-Site VPN:** an IPsec VPN from your office or data centre, terminated on the Transit Gateway instead of on each VPC.
- **Direct Connect gateway:** brings a private Direct Connect link to the hub.
- **Peering:** connects two Transit Gateways, in the same Region or in different Regions.
- **Connect:** uses GRE tunnels and BGP for SD-WAN appliances running in a VPC.

A Transit Gateway is regional. Within its Region, one hub can take thousands of attachments, and VPCs from other accounts can attach after you share it with AWS Resource Access Manager (RAM).

---

## 2. Why Peering Stops Scaling

VPC peering is a good, cheap way to connect two VPCs. The problem is that it is not transitive. If A peers with B and B peers with C, A still cannot reach C through B. Every pair that needs to talk needs its own peering, so the number of links grows quickly.

| VPCs | Full mesh peerings, n(n-1)/2 | Transit Gateway attachments |
|---|---|---|
| 3 | 3 | 3 |
| 6 | 15 | 6 |
| 14 | 91 | 14 |
| 30 | 435 | 30 |

|  | VPC peering | Transit Gateway |
|---|---|---|
| Topology | Point to point between two VPCs | Hub and spoke through one router |
| Transitive routing | No | Yes, controlled by route tables |
| VPN and Direct Connect sharing | No, each VPC needs its own | Yes, attach once and route to many VPCs |
| Cost | No hourly charge; data transfer charges apply | Hourly charge per attachment plus a per GB processing charge |
| Bandwidth | No aggregate limit on the peering itself | Up to 100 Gbps burst per VPC attachment |
| Best for | A few VPCs that rarely change | Many VPCs, many accounts, hybrid networks |

> **Note**
> 
> Neither option fixes overlapping CIDR ranges. Plan non overlapping address space before you build a hub, or you will be stuck with complex NAT later.

---

## 3. Attachments, Route Tables, Association and Propagation

Transit Gateway routing rests on two words that interviewers love to ask about.

- **Association:** each attachment is associated with exactly one Transit Gateway route table. Traffic arriving from that attachment is looked up in that table.
- **Propagation:** an attachment can propagate its routes into one or many route tables. For a VPC, that means its CIDR appears in those tables automatically.
- **Static routes:** you can add routes by hand, including **blackhole** routes that drop traffic on purpose. Peering attachments between Transit Gateways only support static routes.

There is one more piece people forget. The Transit Gateway does not change the route tables inside your VPCs. Each VPC still needs a route that sends traffic for other networks to the Transit Gateway.

![Path of one packet in three rows. First row: the payroll app at 10.10.4.15 in the payroll VPC, then the VPC route table sending 10.0.0.0/8 to the Transit Gateway. Second row, in yellow: the payroll attachment, associated with the prod-rt route table, then the prod-rt lookup that finds 10.30.0.0/16 as a propagated route. Third row: the shared services attachment with a network interface in each zone, then in black, the CI runner at 10.30.2.8 receives the packet.](../images/aws-transit-gateway/1796033879826-165266656.png)

*The VPC route sends traffic to the hub, the associated table picks the next attachment, and that attachment delivers it.*

---

## 4. Building It with the AWS CLI

First create the Transit Gateway. Turning off the default association and propagation forces you to place every attachment deliberately, which is the safer choice for segmented networks.

```bash
aws ec2 create-transit-gateway \
  --description "core-hub-mumbai" \
  --options AmazonSideAsn=64512,DefaultRouteTableAssociation=disable,DefaultRouteTablePropagation=disable,AutoAcceptSharedAttachments=enable,DnsSupport=enable,VpnEcmpSupport=enable \
  --tag-specifications 'ResourceType=transit-gateway,Tags=[{Key=Name,Value=core-hub}]' \
  --query 'TransitGateway.[TransitGatewayId,State]' --output text
```

```plaintext
tgw-0e3a7c9d1b5f28406	pending
```

Attach a VPC using small dedicated subnets, one per zone, then create a route table, associate the attachment and enable propagation:

```bash
aws ec2 create-transit-gateway-vpc-attachment \
  --transit-gateway-id tgw-0e3a7c9d1b5f28406 \
  --vpc-id vpc-0a1c5e9b3d7f24608 \
  --subnet-ids subnet-0b2d4f6a8c1e39507 subnet-0c3e5a7b9d2f41608

aws ec2 create-transit-gateway-route-table \
  --transit-gateway-id tgw-0e3a7c9d1b5f28406

aws ec2 associate-transit-gateway-route-table \
  --transit-gateway-route-table-id tgw-rtb-07d2f4a6c8e1b3905 \
  --transit-gateway-attachment-id tgw-attach-0f1b3d5e7a9c24806

aws ec2 enable-transit-gateway-route-table-propagation \
  --transit-gateway-route-table-id tgw-rtb-07d2f4a6c8e1b3905 \
  --transit-gateway-attachment-id tgw-attach-0f1b3d5e7a9c24806
```

*Attach, create the table, associate the attachment with it, then propagate the VPC's CIDR into it.*

Now check what the table actually contains. This is the command Aarav runs most often:

```bash
aws ec2 search-transit-gateway-routes \
  --transit-gateway-route-table-id tgw-rtb-07d2f4a6c8e1b3905 \
  --filters Name=state,Values=active,blackhole \
  --query 'Routes[].[DestinationCidrBlock,Type,State]' \
  --output text
```

```plaintext
10.10.0.0/16	propagated	active
10.11.0.0/16	propagated	active
10.30.0.0/16	propagated	active
10.40.0.0/14	static	blackhole
```

The static blackhole route for `10.40.0.0/14` covers the dev ranges and makes the intent explicit: production traffic aimed at them is dropped at the hub. Longest prefix match still applies, so a more specific dev route propagated into this table by mistake would win. Treat the blackhole as a safety net and keep propagation under control. Finally, each VPC route table needs a route to the hub:

```bash
aws ec2 create-route \
  --route-table-id rtb-0d6f8a1c3e5b72904 \
  --destination-cidr-block 10.0.0.0/8 \
  --transit-gateway-id tgw-0e3a7c9d1b5f28406
```

---

## 5. The Same Hub in Terraform

In practice the hub lives in a network account, and spoke VPCs attach from their own accounts through RAM. Here is the core for one production VPC:

```hcl
resource "aws_ec2_transit_gateway" "core" {
  description                     = "core-hub-mumbai"
  amazon_side_asn                 = 64512
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  auto_accept_shared_attachments  = "enable"

  tags = {
    Name = "core-hub"
  }
}

resource "aws_ec2_transit_gateway_route_table" "prod" {
  transit_gateway_id = aws_ec2_transit_gateway.core.id
}

resource "aws_ec2_transit_gateway_vpc_attachment" "payroll" {
  transit_gateway_id = aws_ec2_transit_gateway.core.id
  vpc_id             = aws_vpc.payroll.id
  subnet_ids         = [aws_subnet.tgw_a.id, aws_subnet.tgw_b.id]

  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false
}

resource "aws_ec2_transit_gateway_route_table_association" "payroll" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.payroll.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.prod.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "payroll_to_prod" {
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.payroll.id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.prod.id
}

resource "aws_route" "payroll_to_hub" {
  route_table_id         = aws_route_table.payroll_private.id
  destination_cidr_block = "10.0.0.0/8"
  transit_gateway_id     = aws_ec2_transit_gateway.core.id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.payroll]
}
```

*The `depends_on` matters: a VPC route to a Transit Gateway fails until the VPC is attached.*

---

## 6. Keeping Prod and Dev Apart

The audit question from Aarav's story has a clean answer with Transit Gateway: use separate route tables, and only propagate what each group is allowed to reach.

![Segmentation with three Transit Gateway route tables. Top row: prod VPCs for payroll, API and database; the shared services VPC for CI, DNS and logging; and dev and QA VPCs, six test setups. Each is associated with its own table in yellow: prod VPCs with prod-rt, which has routes to prod and shared; shared services with shared-rt, which has routes to every VPC; dev and QA with nonprod-rt, which has routes to dev and shared. Both prod-rt and nonprod-rt lead to the black outcome: prod and dev never meet, because there is no route between them.](../images/aws-transit-gateway/1796033880703-316856164.png)

*Each attachment is associated with one table, and propagation decides what each table can see.*

- **prod-rt:** associated with production VPCs; gets propagations from production and shared services only.
- **nonprod-rt:** associated with dev and QA VPCs; gets propagations from dev, QA and shared services only.
- **shared-rt:** associated with shared services; gets propagations from everything, so CI can deploy everywhere.

> 💡 **Routing is not a firewall**
> 
> Separate route tables decide where packets can go, but they do not inspect anything. Keep security groups and network ACLs tight in every VPC, and if you need inspection, send traffic through an inspection VPC with appliance mode turned on for that attachment.

---

## 7. Aarav's Migration, Step by Step

1. **Map the address space:** listed all 14 CIDRs and confirmed none overlapped.
2. **Build the hub:** created the Transit Gateway in the network account with default association and propagation off, and shared it through RAM.
3. **Create three tables:** prod-rt, nonprod-rt and shared-rt, with a blackhole route for the dev ranges in prod-rt.
4. **Attach one VPC at a time:** dedicated `/28` attachment subnets in each zone, association and propagation set in Terraform.
5. **Switch routes:** added the `10.0.0.0/8` route to the Transit Gateway, then deleted the matching peering for that VPC pair.
6. **Move the office VPN:** terminated it on the hub once instead of on four separate VPCs.
7. **Prove isolation:** ran `search-transit-gateway-routes` on prod-rt and saw no dev CIDRs except the blackhole.

The migration took three weeks with no downtime. Adding a new VPC now takes about 20 minutes: one attachment, one association, the right propagations. The next audit asked the same question about dev reaching production, and Aarav answered it in five minutes with one command output. The monthly bill did go up, since attachments are charged by the hour and peering is not, but the team agreed the time saved and the clear audit trail were worth it.

---

## 8. Common Myths

**✅ Pros**

- Reality: Transit Gateway gives transitive routing, but only where its route tables allow it.
- Reality: it costs more than peering per connection, and pays off when the number of networks grows.
- Reality: VPC route tables still need routes to the Transit Gateway; nothing is added to them for you.
- Reality: separate route tables give segmentation; security groups and inspection still do the filtering.

**❌ Cons**

- Myth: once attached, every VPC can reach every other VPC.
- Myth: Transit Gateway is always cheaper than VPC peering.
- Myth: attaching a VPC updates its subnet route tables automatically.
- Myth: route table segmentation replaces a firewall.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving default association and propagation on | Every attachment lands in one table and can reach everything | Disable defaults and place each attachment deliberately |
| Attaching only one zone's subnet | Instances in other zones cannot use the attachment | Pick one attachment subnet in every zone you use |
| Forgetting the VPC route | Traffic never reaches the hub | Add a route to the Transit Gateway in each VPC route table |
| Overlapping CIDRs | Propagated routes clash and traffic goes to the wrong VPC | Plan non overlapping ranges before attaching |
| No appliance mode for an inspection VPC | Return traffic hits a different firewall and gets dropped | Enable appliance mode on the inspection attachment |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Transit Gateway vs VPC peering? | Transitive hub vs point to point, n(n-1)/2 growth, cost trade off |
| Association vs propagation? | One associated table per attachment for lookups; propagation adds routes to many tables |
| How do you stop dev reaching prod? | Separate route tables, selective propagation, blackhole routes, plus security groups |
| How do you share a Transit Gateway across accounts? | AWS RAM, with auto accept or manual acceptance of attachments |
| Traffic from a new VPC does not arrive. What do you check? | VPC route to tgw, association, propagation, subnets in every zone, security groups |

#### A weak answer and a strong one

> Transit Gateway connects many VPCs together so they can all talk to each other.

> Transit Gateway is a regional hub router. Each VPC, VPN or Direct Connect gateway attaches once, and its route tables decide who reaches whom. Each attachment is associated with one table and can propagate into several, so I keep prod, non prod and shared services in separate tables with a blackhole for dev ranges in prod. At my last company that replaced 38 peerings across 14 VPCs, and new VPCs went from two days to 20 minutes.

The strong answer explains association and propagation correctly, shows the segmentation design and backs it with real numbers.

---

## 11. Try This Today

The first two steps are free. The last one costs a small amount for an hour of attachments, so delete everything when done.

- **Free:** write the Terraform from section 5 for two VPCs and two route tables, then run `terraform init` and `terraform validate` without any AWS credentials.
- **Free:** on paper, list your own VPCs and CIDRs, and design which route table each attachment would use and which propagations it would get.
- **Optional, low cost:** create a Transit Gateway and two VPC attachments, launch two small instances, ping one from the other, then remove the propagation and watch the ping stop. Delete the attachments and the Transit Gateway afterwards.

---

## 12. Key Takeaways

- Transit Gateway is a regional hub that connects VPCs, VPNs, Direct Connect gateways and other Transit Gateways.
- Peering needs n(n-1)/2 links for a full mesh; a hub needs one attachment per network.
- Each attachment is associated with one route table and can propagate into many.
- VPC route tables still need explicit routes to the Transit Gateway.
- Separate route tables and blackhole routes keep prod and dev apart; security groups still filter traffic.
- Next up is **PrivateLink**, which exposes a single service privately to other VPCs without connecting whole networks.
