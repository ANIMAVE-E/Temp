# Route Tables

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-route-tables

Samar was a platform engineer at a logistics company in Gurugram that printed shipping labels for about 60,000 parcels a day. A new partner courier ran its label service in its own AWS VPC, and on a Tuesday evening the two VPCs were connected with a VPC peering connection. Samar accepted the peering, added a route for the partner's range `10.20.0.0/16` to the route table marked *Main*, and went home.

At 9:40 PM the warehouse in Manesar called. Every label request to the new courier was timing out. Samar checked the security groups three times, then the partner's network ACLs, then the peering status, which said *Active*. By the time the real cause turned up, 40 minutes and about 2,300 parcels later, the answer was almost embarrassing. The app subnets did not use the main route table at all. They were explicitly associated with two custom tables, one per Availability Zone, and neither had the new route.

Route tables are where every connectivity decision in a VPC actually happens. This lesson shows how they work, how a subnet picks one, and how to audit them so a route never goes into the wrong table again.

![Map of this topic. At the top is a black header node, Route Tables, pointing to six parts. Routes and targets, destination and next hop. CLI and Terraform, create, associate and audit. Main vs custom, who uses which table. A missing route, Samar's stuck shipments. Longest prefix match, how AWS picks a route. And interview questions, what they really ask.](../images/aws-route-tables/1796033228947-142490099.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Route Table Is

> 💡 **In one line**
> 
> A route table is a set of rules attached to subnets that tells the VPC router where to send each packet, by matching the packet's destination IP against a list of destination ranges, each pointing to a target.

Every VPC has an implicit router. You never see it or manage it; you only give it instructions through route tables. Each instruction, called a **route**, has two parts: a **destination**, which is a CIDR range like `0.0.0.0/0` or `10.20.0.0/16`, and a **target**, which is where matching traffic goes next.

Every route table also has a `local` route for the VPC's own CIDR block. It lets every subnet in the VPC reach every other subnet, and you cannot delete it. Three rules hold everywhere:

- Each subnet is associated with exactly one route table at a time.
- One route table can be associated with many subnets.
- Routes only control where traffic goes. Whether it is allowed is the job of security groups and network ACLs.

---

## 2. Targets You Will Meet

You can recognise a target by its ID prefix. These are the ones that appear in almost every real VPC.

| Target | ID prefix | Typical destination | Used for |
|---|---|---|---|
| Local | local | The VPC CIDR, e.g. 10.0.0.0/16 | Traffic inside the VPC, always present |
| Internet gateway | igw- | 0.0.0.0/0 and ::/0 | Public subnets |
| NAT gateway | nat- | 0.0.0.0/0 | Outbound internet for private subnets |
| VPC peering connection | pcx- | The other VPC's CIDR | Private traffic to one other VPC |
| Transit gateway | tgw- | Many VPC and on premises ranges | Hub for many VPCs and VPNs |
| Virtual private gateway | vgw- | Office or data centre ranges | Site to Site VPN, Direct Connect |
| Gateway VPC endpoint | vpce- with a pl- prefix list | S3 or DynamoDB prefix list | Reaching S3 or DynamoDB without NAT |
| Egress only internet gateway | eigw- | ::/0 | Outbound only IPv6 |

Each route table holds up to 50 non propagated routes by default, a quota you can raise. Routes learned from a virtual private gateway, called **propagated routes**, appear automatically if you turn on route propagation for that table.

---

## 3. Main and Custom Route Tables

When you create a VPC, AWS creates a **main route table** with only the local route. Any subnet you do not explicitly associate with another table uses the main one, silently. A **custom route table** is one you create and associate with chosen subnets yourself.

![How a packet finds its route. A packet leaves an instance in subnet app-1a. The yellow question node asks whether the subnet has an explicit association with a table. If yes, the custom route table private-rt-1a is used. If no, the grey main route table is used silently. Either way the next step, also yellow, is longest prefix match, where the most specific route wins. The black final node is the next hop target: local, nat, pcx or igw.](../images/aws-route-tables/1796033244900-965030048.png)

*The table a subnet uses depends only on its association, never on its name.*

This is the trap that caught Samar. The route went into the main table, but the app subnets had explicit associations, so the main table did not apply to them. A good habit is to leave the main route table with only the local route and explicitly associate every subnet with a named table. Then a subnet someone creates in a hurry lands somewhere safe and private by default.

Private subnets usually get one route table per Availability Zone, because each zone has its own NAT gateway. That is why Samar had two tables to update, not one.

> **Note**
> 
> A route table can also be associated with an internet gateway or a virtual private gateway instead of a subnet. This is called a gateway route table, and teams use it to push incoming traffic through a firewall appliance before it reaches a subnet.

---

## 4. Longest Prefix Match: How AWS Picks a Route

A packet's destination often matches more than one route. AWS always picks the **most specific** route, the one with the longest prefix. A `/24` beats a `/16`, and a `/16` beats `/0`.

![Longest prefix match for a packet to 10.20.4.15 from an app server. Three routes sit side by side. The grey 10.0.0.0/16 local route does not match. The yellow 10.20.0.0/16 route to pcx matches with 16 bits. The white 0.0.0.0/0 route to nat matches with 0 bits. The black result node says the packet is sent over the peering, because the most specific route wins.](../images/aws-route-tables/1796033249015-487280450.png)

*0.0.0.0/0 matches every address, so it is only ever the fallback.*

Order does not matter. Unlike network ACL rules, routes have no numbers and are not read top to bottom. If two routes have exactly the same destination, a static route you added wins over a propagated one.

> 💡 **Why this matters on call**
> 
> When traffic goes somewhere unexpected, list every route in the subnet's real route table and find the longest one that matches the destination IP. That single exercise explains most strange routing, including traffic leaking out through NAT because the more specific route was never added.

---

## 5. Working With Route Tables in the AWS CLI

The outputs below are from AWS CLI v2 in ap-south-1; your IDs will differ.

#### Read the routes of one table

```bash
aws ec2 describe-route-tables \
  --route-table-ids rtb-0a7c3e91d5b24f608 \
  --query 'RouteTables[0].Routes[].[DestinationCidrBlock,GatewayId||NatGatewayId||VpcPeeringConnectionId,State]' \
  --output text
```

*Different targets live in different fields, so the query joins them with `||`.*

```plaintext
10.0.0.0/16	local	active
0.0.0.0/0	nat-04e9b1c7a3d52f816	active
```

#### Add the peering route

```bash
aws ec2 create-route \
  --route-table-id rtb-0a7c3e91d5b24f608 \
  --destination-cidr-block 10.20.0.0/16 \
  --vpc-peering-connection-id pcx-0f61b8d2c9a47e350
```

```plaintext
{
    "Return": true
}
```

#### Associate a subnet, or move it to another table

```bash
aws ec2 associate-route-table \
  --route-table-id rtb-0a7c3e91d5b24f608 \
  --subnet-id subnet-0c2d9e7a4b1f36508
```

```plaintext
{
    "AssociationId": "rtbassoc-0b3f8e1a6c2d9475e",
    "AssociationState": {
        "State": "associated"
    }
}
```

To switch a subnet that already has an association, use `replace-route-table-association` with that association ID. To change where an existing route points, use `replace-route` instead of deleting and recreating it.

#### Find broken routes

```bash
aws ec2 describe-route-tables \
  --filters Name=route.state,Values=blackhole \
  --query 'RouteTables[].RouteTableId' --output text
```

A route turns **blackhole** when its target is gone, for example a deleted NAT gateway or peering connection. Traffic matching it is dropped silently, so this check belongs in every network review.

#### Which table does each subnet really use?

```bash
#!/usr/bin/env bash
set -euo pipefail

vpc_id="$1"

main_rt=$(aws ec2 describe-route-tables \
  --filters "Name=vpc-id,Values=${vpc_id}" "Name=association.main,Values=true" \
  --query 'RouteTables[0].RouteTableId' --output text)

for subnet in $(aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=${vpc_id}" \
  --query 'Subnets[].SubnetId' --output text); do
  rt=$(aws ec2 describe-route-tables \
    --filters "Name=association.subnet-id,Values=${subnet}" \
    --query 'RouteTables[0].RouteTableId' --output text)
  if [[ "$rt" == "None" ]]; then
    echo "${subnet} uses ${main_rt} (main, implicit)"
  else
    echo "${subnet} uses ${rt} (explicit)"
  fi
done
```

*Saved as `which-rt.sh` and checked with shellcheck. Run it as `./which-rt.sh vpc-0c4e1a7b9d2f53816`.*

```plaintext
subnet-07b2e9c4a1f3d5068 uses rtb-05d1a8c3e7b29f604 (explicit)
subnet-0c2d9e7a4b1f36508 uses rtb-0a7c3e91d5b24f608 (explicit)
subnet-0e8b4a2c7d1f95063 uses rtb-09f2c6e1b8a3d4705 (explicit)
subnet-0b5c1e8a3f2d76049 uses rtb-0e4a7d2c9b1f38506 (main, implicit)
```

---

## 6. Route Tables in Terraform

Samar's long term fix was to stop editing routes by hand. This module creates one private route table per zone and puts the same routes in every one of them, so no table can be forgotten.

```hcl
resource "aws_route_table" "private" {
  for_each = var.app_subnet_ids
  vpc_id   = var.vpc_id

  tags = {
    Name = "private-rt-${each.key}"
  }
}

resource "aws_route" "internet_via_nat" {
  for_each               = aws_route_table.private
  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = var.nat_gateway_ids[each.key]
}

resource "aws_route" "partner_vpc" {
  for_each                  = aws_route_table.private
  route_table_id            = each.value.id
  destination_cidr_block    = "10.20.0.0/16"
  vpc_peering_connection_id = var.peering_id
}

resource "aws_route_table_association" "app" {
  for_each       = var.app_subnet_ids
  subnet_id      = each.value
  route_table_id = aws_route_table.private[each.key].id
}
```

*Variables omitted for space. `app_subnet_ids` and `nat_gateway_ids` are maps keyed by zone, such as 1a and 1b. Checked with `terraform validate`.*

- **for_each over zones:** adding a third zone adds a table, both routes and the association automatically.
- **Separate aws_route resources:** each route is its own resource. Do not also put inline `route` blocks in the same table, because the two styles overwrite each other.
- **A NAT per zone:** each table points at the NAT gateway in its own zone, so one zone failing does not cut the others off.

---

## 7. Samar's Fix, Step by Step

1. **Find the real table:** ran `describe-route-tables` filtered by the app subnet's ID and saw `private-rt-1a`, not the main table.
2. **Add the route where it matters:** `create-route` for `10.20.0.0/16` to the peering in `private-rt-1a`. Labels from zone 1a started printing.
3. **Check every zone:** half the requests still failed. `private-rt-1b` needed the same route.
4. **Clean up:** removed the stray route from the main table, which should hold only the local route.
5. **Ask the other side:** confirmed the partner VPC had a route back to `10.0.0.0/16`. Peering needs routes in both VPCs.
6. **Codify it:** moved the routes into the Terraform module above, so a new route lands in every zone's table in one change.

At 10:24 PM the backlog of 2,300 labels cleared in four minutes. The next week the courier added a second label region, and Samar's change was a two line pull request that updated both tables together.

---

## 8. Common Myths

**✅ Pros**

- Reality: a subnet uses the main table only when it has no explicit association.
- Reality: routes are matched by longest prefix, not by their order in the list.
- Reality: a route only says where traffic goes. Security groups and NACLs still decide if it is allowed.
- Reality: a peering or VPN needs routes on both sides before replies can come back.

**❌ Cons**

- Myth: adding a route to the main table updates every subnet in the VPC.
- Myth: the first route in the list wins, like a firewall rule.
- Myth: if the route exists, traffic will always get through.
- Myth: one route on your side is enough to reach a peered VPC.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Editing the main table for app subnets | Subnets with explicit associations never see the route | Check the subnet's real table before editing |
| Updating one zone's table only | Traffic from the other zones still fails | Manage per zone tables together with for_each |
| Leaving an internet route in the main table | Every new subnet becomes public by default | Keep the main table local only |
| Ignoring blackhole routes | Traffic is dropped silently after a target is deleted | Search for route.state blackhole regularly |
| Mixing inline routes and aws_route | Terraform keeps flipping routes on every apply | Pick one style per route table |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a route table? | Destination and target pairs that tell the VPC router the next hop for each subnet's traffic |
| What is the main route table? | Created with the VPC, used by any subnet without an explicit association |
| Two routes match. Which wins? | The longest prefix; for identical prefixes, static beats propagated |
| What is a blackhole route? | A route whose target was deleted, so matching traffic is dropped |
| Peering is active but nothing connects. What do you check? | Routes in both VPCs' real subnet tables, then security groups and NACLs |

#### A weak answer and a strong one

> A route table decides where traffic goes. You add routes to it, like a route to the internet gateway.

> A route table holds destination and target pairs, and each subnet uses exactly one, either through an explicit association or the main table by default. AWS picks the most specific matching route, so a /16 to a peering beats 0.0.0.0/0 to NAT. I once added a peering route to the main table while the app subnets had their own per zone tables, so now I always check which table a subnet really uses and manage every zone's table together in Terraform.

The strong answer covers associations, longest prefix match and a real failure, which is exactly what follow up questions dig into.

---

## 11. Try This Today

Route tables are free, so you can explore them in a few minutes with no instances at all.

- **Create:** a VPC with `10.0.0.0/16` and three subnets.
- **Associate:** two subnets with a new custom route table and leave the third alone.
- **Audit:** run the `which-rt.sh` script from section 5 and confirm the third subnet reports the main table.
- **Predict:** add a route for `10.50.0.0/16` to any target you have and write down which route a packet to `10.50.1.9` and to `8.8.8.8` would use.
- **Clean up:** delete the VPC when you are done.

---

## 12. Key Takeaways

- A route is a destination CIDR and a target; every table also has a local route for the VPC that you cannot delete.
- Each subnet uses exactly one route table: its explicit association, or the main table if it has none.
- AWS picks the most specific matching route, so 0.0.0.0/0 is only ever the fallback.
- Blackhole routes drop traffic silently after a target is deleted, so search for them.
- Keep the main table local only, and manage per zone tables together in code.
- Next up is **Internet Gateway**, which explains the component behind every 0.0.0.0/0 route in a public subnet and how it maps public IPs to private ones.
