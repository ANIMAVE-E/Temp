# Network ACLs

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-network-acls

Reyansh was an SRE at a ticket booking platform in Hyderabad. On the night the cricket league opened bookings for its final, traffic was expected to hit 40,000 users in the first ten minutes. At 11:02 PM the login API started returning errors. The dashboards showed about 1,800 requests per second coming from a few hundred addresses, all inside two small ranges, trying stolen passwords against real accounts.

Reyansh's first instinct was to block those ranges in the security group of the load balancer. There was no deny option. Security groups only allow. Under pressure, Reyansh created a fresh network ACL, added one inbound rule for port 443, attached it to the public subnets, and watched the whole site go dark. For six minutes nobody could load a page, and about 1,200 checkouts failed before the change was rolled back.

The tool was right. The way it was used was wrong. Network ACLs are stateless, and that one word explains both the outage and the fix.

![Map of this topic. At the top is a black header node, Network ACLs, pointing to six parts. What a NACL is, a firewall on each subnet. CLI and Terraform, entries and rule numbers. Stateless and ordered, first match wins. Blocking an attacker, Reyansh's ticket launch. Ephemeral ports, the reply traffic trap. And interview questions, what they really ask.](../images/aws-network-acls/1796023294883-794100987.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Network ACL Is

> 💡 **In one line**
> 
> A network access control list (NACL) is a stateless firewall attached to a subnet, with numbered allow and deny rules that are checked in order for every packet entering or leaving that subnet.

Every subnet in a VPC is associated with exactly one network ACL. One NACL can serve many subnets. Because it sits at the subnet boundary, a NACL rule applies to every instance, load balancer node and database in that subnet at once, whatever security groups they carry.

Traffic coming from outside passes the NACL first, then the security group on the network interface. Traffic between two instances in the same subnet does not cross the subnet boundary, so the NACL never sees it.

---

## 2. Stateless and Ordered: How Rules Are Checked

Two properties make NACLs behave very differently from security groups.

- **Stateless:** the NACL remembers nothing. A request allowed in does not mean its reply is allowed out. Inbound and outbound are checked separately, every time.
- **Numbered rules, first match wins:** rules are checked from the lowest number upwards. The first rule that matches decides allow or deny, and the rest are skipped. The last rule, shown as `*`, denies anything nothing else matched, and you cannot change or remove it.

![Rule evaluation for one packet from 203.0.113.45 to port 443. Rule 90, deny 203.0.113.0 slash 24, is checked first. On a match the packet is dropped and later rules are never checked. With no match, rule 100, allow tcp 443 from anywhere, is checked. On a match the packet is allowed into the subnet and the security group checks next, shown as the black node. With no match, the final star rule denies everything else.](../images/aws-network-acls/1796023296371-182396439.png)

*Rule numbers decide everything. A deny at 90 beats an allow at 100.*

Rule numbers run from 1 to 32766. Leave gaps, such as 100, 110, 120, so you can slot a new rule in between later without renumbering. A NACL holds 20 inbound and 20 outbound rules by default, and the quota can be raised to 40 per direction, so it is built for a handful of broad rules, not long block lists.

|  | Default NACL | Custom NACL you create |
|---|---|---|
| Created by | AWS, with every VPC | You |
| Inbound out of the box | Rule 100 allows all, then * | Only * deny all |
| Outbound out of the box | Rule 100 allows all, then * | Only * deny all |
| Used by | Every subnet not linked to another NACL | Subnets you associate with it |
| Effect when attached | Nothing blocked | Everything blocked until you add rules |

That last row is exactly what took Reyansh's site down. A custom NACL starts by denying everything in both directions.

---

## 3. Ephemeral Ports: The Reply Traffic Trap

When a browser connects to your load balancer on port 443, the browser's side of the connection uses a random high **ephemeral port**, such as 51544. The reply travels back to that port. A security group lets the reply out automatically. A NACL does not, so you need an outbound rule for the ephemeral range.

![Request and reply through a NACL. Top row: a client request from port 51544 to port 443 reaches the NACL inbound rules, where rule 100 allows 443, then the security group, which allows 443 and tracks the connection. Second row: the reply from the ALB goes to port 51544, hits the NACL outbound rules, which must allow 1024 to 65535, and the reply reaches the client and the page loads, shown as the black node.](../images/aws-network-acls/1796023295589-869408495.png)

*The security group remembers the request. The NACL does not, so the reply needs its own rule.*

Which range should you open? It depends on who started the connection.

| Client or service | Ephemeral port range it uses |
|---|---|
| Most Linux kernels | 32768 to 60999 |
| Windows Server 2008 and later | 49152 to 65535 |
| Elastic Load Balancing | 1024 to 65535 |
| NAT gateway | 1024 to 65535 |
| Browsers on the internet | Anything, depends on the user's OS |

Because internet clients can use any range, AWS's own examples open `1024-65535` outbound for replies. The same trap works the other way: if instances in a private subnet call out through a NAT gateway, for example to run `apt update`, the private subnet's NACL needs an inbound rule for the ephemeral range, or the responses never get back in.

> **Note**
> 
> NACLs do not filter some traffic at all: the Amazon DNS resolver, the instance metadata service at 169.254.169.254, the Amazon Time Sync Service and DHCP. So DNS keeps working even under a strict NACL.

---

## 4. Managing NACLs with the CLI and Terraform

#### Create a NACL

```bash
aws ec2 create-network-acl \
  --vpc-id vpc-0f3a9c27d41b8e605 \
  --tag-specifications 'ResourceType=network-acl,Tags=[{Key=Name,Value=public-web-nacl}]'
```

A trimmed version of the response from AWS CLI v2; your IDs will differ. Notice the two `32767` entries: that is the `*` deny rule, one per direction.

```plaintext
{
    "NetworkAcl": {
        "Associations": [],
        "Entries": [
            {
                "CidrBlock": "0.0.0.0/0",
                "Egress": true,
                "Protocol": "-1",
                "RuleAction": "deny",
                "RuleNumber": 32767
            },
            {
                "CidrBlock": "0.0.0.0/0",
                "Egress": false,
                "Protocol": "-1",
                "RuleAction": "deny",
                "RuleNumber": 32767
            }
        ],
        "IsDefault": false,
        "NetworkAclId": "acl-0c71e5b4a9d2f3086",
        "VpcId": "vpc-0f3a9c27d41b8e605",
        "OwnerId": "123456789012"
    }
}
```

#### Add a deny before the allow

```bash
aws ec2 create-network-acl-entry \
  --network-acl-id acl-0c71e5b4a9d2f3086 \
  --ingress --rule-number 90 \
  --protocol tcp --port-range From=443,To=443 \
  --cidr-block 203.0.113.0/24 \
  --rule-action deny
```

*Rule 90 is lower than the allow at 100, so it is checked first. The command prints nothing on success.*

#### Read the rules back

```bash
aws ec2 describe-network-acls \
  --network-acl-ids acl-0c71e5b4a9d2f3086 \
  --query 'NetworkAcls[0].Entries[?Egress==`false`].[RuleNumber,Protocol,RuleAction,CidrBlock]' \
  --output text
```

```plaintext
90	6	deny	203.0.113.0/24
100	6	allow	0.0.0.0/0
32767	-1	deny	0.0.0.0/0
```

*Protocol 6 is TCP and -1 means all protocols.*

#### The same NACL in Terraform

```hcl
resource "aws_network_acl" "public" {
  vpc_id     = var.vpc_id
  subnet_ids = var.public_subnet_ids

  tags = {
    Name = "public-web-nacl"
  }
}

resource "aws_network_acl_rule" "deny_bot_range" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 90
  egress         = false
  protocol       = "tcp"
  rule_action    = "deny"
  cidr_block     = "203.0.113.0/24"
  from_port      = 443
  to_port        = 443
}

resource "aws_network_acl_rule" "allow_https_in" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 100
  egress         = false
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

resource "aws_network_acl_rule" "allow_replies_out" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 100
  egress         = true
  protocol       = "tcp"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}
```

*Validated with `terraform validate`. Inbound and outbound rules can reuse the same rule number because they are separate lists.*

---

## 5. Reyansh's Fix, Step by Step

After the rollback, Reyansh rebuilt the change properly in a staging VPC first, then applied it to production at 11:31 PM.

1. **Find the source:** read the load balancer access logs and confirmed the bad traffic came from two /24 ranges.
2. **Copy the working rules:** created the new NACL with allow 443 inbound at 100 and allow 1024 to 65535 outbound at 100, matching what the default NACL had been letting through.
3. **Add the denies first in order:** deny rules at 80 and 90 for the two ranges, below the allow.
4. **Test in staging:** loaded the site through the new NACL and checked that a test client in a denied range timed out.
5. **Swap the association:** ran `aws ec2 replace-network-acl-association` for each public subnet, one at a time, watching the error rate after each.
6. **Plan the long term fix:** raised a ticket for an AWS WAF rate based rule, because attackers change IP ranges and a NACL only holds a few rules.

Within two minutes of the swap, the login errors stopped. Because NACLs are stateless, the deny also cut the bot connections that were already open, which a security group change would not have done. The booking window ran its full hour with 41,000 tickets sold, and the next launch had the WAF rule ready from the start.

---

## 6. Debugging NACL Problems

NACL problems look like any other network block: the client sees a timeout. Three tools narrow it down.

- **VPC Flow Logs:** records show ACCEPT or REJECT for each flow. If the inbound request shows ACCEPT and the outbound reply shows REJECT, it is almost always a missing ephemeral port rule on a NACL, since security groups never reject replies.
- **VPC Reachability Analyzer:** checks the configured path between two resources and names the NACL rule that blocks it.
- **describe-network-acls:** with a filter on `association.subnet-id` tells you which NACL a subnet actually uses.

```bash
aws ec2 describe-network-acls \
  --filters Name=association.subnet-id,Values=subnet-0a4d8e21c7f93b516 \
  --query 'NetworkAcls[0].NetworkAclId' --output text
```

```plaintext
acl-0c71e5b4a9d2f3086
```

> 💡 **Think of it like a society gate**
> 
> The NACL is the guard at the society gate with a printed list: residents in, these two vehicles never. The guard does not remember who went in, so people leaving are checked against the list again. The security group is the door of each flat, which remembers who it let in and lets them walk out freely.

---

## 7. Common Myths

**✅ Pros**

- Reality: NACLs are stateless, so replies need their own rule in the other direction.
- Reality: a NACL deny cuts existing connections too, because every packet is checked again.
- Reality: the default NACL allows everything; security groups do most of the real filtering.
- Reality: with 20 rules per direction by default, NACLs suit broad rules, while WAF handles large IP lists.

**❌ Cons**

- Myth: allowing port 443 inbound is enough for a website to work.
- Myth: blocking an IP in a NACL only affects new connections.
- Myth: a new VPC is locked down because it has a NACL.
- Myth: a NACL is a good place to block thousands of bad IPs.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Attaching an empty custom NACL | Every subnet using it goes offline | Add allow rules first, then associate |
| No outbound ephemeral rule | Requests arrive but replies are dropped | Allow tcp 1024 to 65535 outbound |
| Deny rule numbered above the allow | The allow matches first and the deny never runs | Give denies lower numbers than allows |
| Numbering rules 1, 2, 3 | No room to insert a rule later | Use steps of 10 or 100 |
| Forgetting private subnets call out | apt and API calls through NAT hang | Allow ephemeral ports inbound on private subnets |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a network ACL? | Subnet level, stateless, allow and deny, numbered rules, first match wins |
| Security group vs NACL? | ENI vs subnet, stateful vs stateless, allow only vs allow and deny |
| Why do NACLs need ephemeral port rules? | Stateless, so replies to client high ports need explicit rules |
| How do you block an attacking IP range fast? | Low numbered NACL deny, then WAF for the long term |
| Inbound ACCEPT and outbound REJECT in flow logs? | Missing outbound ephemeral rule on the NACL |

#### A weak answer and a strong one

> A NACL is like a security group but for subnets.

> A NACL is a stateless firewall on the subnet with numbered allow and deny rules, where the lowest matching number wins and a final star rule denies the rest. Because it is stateless, a public subnet needs inbound 443 and outbound 1024 to 65535 for replies. I use it for broad guardrails and quick denies, like blocking an abusive /24 during a launch, and leave detailed filtering to security groups and WAF.

---

## 10. Try This Today

This costs nothing beyond a free tier instance. Use `ap-south-1` or any nearby region.

- **Launch:** a t3.micro or t2.micro Ubuntu instance in a public subnet with nginx installed and a security group allowing port 80 from your IP.
- **Break it:** create a custom NACL, add only inbound tcp 80 from your IP at rule 100, and associate it with the subnet. The page times out.
- **Fix it:** add outbound tcp 1024 to 65535 to `0.0.0.0/0` at rule 100. The page loads.
- **Block yourself:** add an inbound deny for your IP at rule 90 and watch an open page stop working immediately.
- **Clean up:** re-associate the subnet with the default NACL, delete the custom one and terminate the instance. Keep SSH out of this lab and use Session Manager instead.

---

## 11. Key Takeaways

- A NACL is a stateless firewall on a subnet with numbered allow and deny rules.
- The lowest matching rule number wins, and the final * rule denies everything else.
- The default NACL allows all traffic; a new custom NACL denies all until you add rules.
- Stateless means replies need ephemeral port rules, usually tcp 1024 to 65535.
- Use NACLs for broad guardrails and quick denies, security groups for detailed rules and WAF for large IP lists.
- Next up is **VPC Peering**, which connects two VPCs privately so their resources can talk without going over the internet.
