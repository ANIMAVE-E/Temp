# Security Groups

*Terraform › Terraform with AWS*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-security-groups

Advik ran the platform team at a fantasy sports company in Noida. On match days traffic jumped from about 4,000 to 3 lakh concurrent users within an hour, so over three years engineers had opened ports in a hurry during many late night incidents. By the time Advik joined, the Mumbai account had 46 security groups, most named things like `launch-wizard-17`, and nobody knew which ones were still in use.

Then the payment partner's quarterly scan came back with two red findings: a Redis node reachable on port 6379 from the entire internet, and SSH open to `0.0.0.0/0` on eleven instances. Someone had opened Redis "for ten minutes" while debugging a leaderboard bug before a big final and never closed it. The partner gave the company seven days to fix it or lose UPI payments. Advik spent the first two days just working out which group belonged to which server. The real fix was to rebuild every rule in Terraform, where each one has a name, a reason and a code review.

![Map of this topic. A black header node, Security Groups, points to a dashed group of six parts. What a security group is, a stateful firewall. Chaining groups, ALB to app to database. How rules are checked, allow only with default deny. Rule resources, inline or separate, and for_each. Your first group, ingress and egress rules. And interview questions, what they really ask.](../images/terraform-security-groups/1796031767720-248959635.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Security Group Is

> 💡 **In one line**
> 
> A security group is a stateful virtual firewall attached to a network interface, such as an EC2 instance, an RDS database or a load balancer, that only lets in and out the traffic its rules explicitly allow.

In the last two topics you built a VPC and split it into subnets. Subnets and route tables decide where traffic *can* go. Security groups decide what traffic is *allowed* to reach each resource. Every security group belongs to one VPC, and every ENI in that VPC has at least one group attached.

A new security group created by Terraform starts with no rules at all, so nothing can get in and nothing can get out. You add allow rules one by one. There are no deny rules. Anything not allowed is dropped.

---

## 2. How Rules Are Checked

Four behaviours explain almost every security group puzzle you will debug.

- **Stateful:** if inbound traffic is allowed, the reply goes back out automatically, even with zero egress rules. The same is true for replies to outbound requests.
- **Allow only:** you cannot write "deny this IP". To block something specific you use a network ACL or AWS WAF.
- **Combined:** if an ENI has three groups, all their rules are merged. One permissive group opens the door for the others.
- **Silent drop:** blocked packets are dropped, not rejected, so the client sees a timeout. *Connection refused* means the packet got through but nothing was listening.

![How a security group checks a packet, from top to bottom. A white node, New inbound packet, TCP 6379 from 10.20.1.15, points to a yellow check node, Any rule allows it, with all attached groups combined. Below it, on the no branch, a grey node, Dropped silently, the client sees a timeout. On the yes branch, a black node, Delivered, with the reply allowed automatically.](../images/terraform-security-groups/1796031773481-924806633.png)

*Allowed traffic gets its reply for free. Everything else disappears without an answer.*

|  | Security group | Network ACL |
|---|---|---|
| Attached to | Network interfaces (instances, RDS, ALB) | Subnets |
| State | Stateful, replies allowed automatically | Stateless, replies need their own rule |
| Rule types | Allow only | Allow and deny |
| Rule order | All rules checked together | Numbered, lowest number wins |
| Can reference other groups | Yes | No, only CIDR ranges |
| Default limits | 60 inbound and 60 outbound rules, 5 groups per ENI | 20 rules each way per ACL |

Most teams leave network ACLs at their default allow all and do the real work in security groups, because referencing other groups is far easier than tracking IP ranges.

---

## 3. Your First Security Group in Terraform

Current AWS provider versions recommend one resource for the group and separate resources for each rule: `aws_vpc_security_group_ingress_rule` and `aws_vpc_security_group_egress_rule`. Each rule gets its own id, tags and description.

```hcl
resource "aws_security_group" "alb" {
  name        = "prod-alb"
  description = "Public HTTPS into the load balancer"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "prod-alb"
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  description       = "HTTPS from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Forward to app servers"
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}
```

*The load balancer group: HTTPS in from anyone, and out only to the app servers on 8080.*

- **name and description:** both force a new group if changed, so pick them carefully. The description shows in the console and audit reports.
- **cidr_ipv4:** one range per rule. Use `cidr_ipv6` for IPv6 sources.
- **referenced_security_group_id:** allows traffic from anything wearing that group instead of an IP range.
- **ip_protocol:** `tcp`, `udp`, `icmp`, or `-1` for all protocols. With `-1` you leave out the ports.

> **Note**
> 
> When AWS creates a security group it adds an allow all egress rule, but Terraform removes it when it creates the group. If your instance suddenly cannot reach package mirrors or APIs, check that you wrote an egress rule.

---

## 4. Chaining Groups: ALB to App to Database

The most useful habit in this topic is referencing groups instead of IP ranges. The app accepts traffic only from things in the ALB group, and the database only from things in the app group. When Auto Scaling adds ten new app servers with new IPs on a match day, no rule changes.

```hcl
resource "aws_security_group" "app" {
  name        = "prod-app"
  description = "App servers behind the ALB"
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_all" {
  security_group_id = aws_security_group.app.id
  description       = "Outbound via NAT for APIs and updates"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "db" {
  name        = "prod-db"
  description = "PostgreSQL and Redis, app access only"
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "db_postgres" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "db_redis" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 6379
  to_port                      = 6379
  ip_protocol                  = "tcp"
}
```

*The data group has no egress rule at all. Being stateful, it can still answer the app's queries.*

![Security group chain. A black node, Users on the internet, 0.0.0.0/0, points to the first row: a white node, prod-alb group, allows 443 from anywhere, which points to a yellow node, prod-app group, allows 8080 from prod-alb. The app group points down to the second row with two white nodes: prod-db group, allows 5432 from prod-app, and prod-redis group, allows 6379 from prod-app.](../images/terraform-security-groups/1796031770357-502371578.png)

*Each layer trusts only the layer in front of it. Only the load balancer faces the internet.*

In Advik's real setup PostgreSQL and Redis had separate groups, as the diagram shows. The code puts both ports in one group to keep the example short.

---

## 5. Inline Rules or Separate Rule Resources

You will still see the older style everywhere, with `ingress` and `egress` blocks inside `aws_security_group`. Know both, but never mix them on the same group, or Terraform and the two styles keep overwriting each other on every apply.

|  | Inline ingress and egress blocks | Separate rule resources |
|---|---|---|
| Where rules live | Inside aws_security_group | aws_vpc_security_group_ingress_rule and egress_rule |
| Rule ids, tags | No | Yes, each rule has its own id and tags |
| Changing one rule | Plan shows the whole group updating | Plan shows only that rule |
| Other modules adding rules | Clashes with the inline list | Works, each rule is its own resource |
| Status in AWS provider 6.x | Still supported, discouraged for new code | Recommended |

Because `name` and `description` force replacement, and a group in use cannot be deleted, teams often add a lifecycle rule so the new group exists before the old one is removed:

```hcl
resource "aws_security_group" "worker" {
  name_prefix = "prod-worker-"
  description = "Background workers"
  vpc_id      = aws_vpc.main.id

  lifecycle {
    create_before_destroy = true
  }
}
```

*name_prefix lets AWS add a unique suffix, so the old and new groups can exist side by side.*

---

## 6. Many Rules with for_each, and Checking the Result

Advik's admin dashboard needed access from two places only: the Noida office and the company VPN. A map and `for_each` produce one clearly described rule per source.

```hcl
variable "admin_cidrs" {
  type = map(string)
  default = {
    noida-office = "203.0.113.0/28"
    company-vpn  = "198.51.100.10/32"
  }
}

resource "aws_vpc_security_group_ingress_rule" "admin_https" {
  for_each = var.admin_cidrs

  security_group_id = aws_security_group.app.id
  description       = "Admin HTTPS from ${each.key}"
  cidr_ipv4         = each.value
  from_port         = 8443
  to_port           = 8443
  ip_protocol       = "tcp"
}
```

*One rule per office or VPN range, each labelled with where it comes from.*

After the apply, read the rules back with the AWS CLI. These are read only calls. On Advik's account the database group looked like this; your ids will differ:

```bash
aws ec2 describe-security-group-rules \
  --filters Name=group-id,Values=sg-0d3e5f7a9b1c2d4e6 \
  --query 'SecurityGroupRules[].[IsEgress,IpProtocol,FromPort,ToPort,CidrIpv4,ReferencedGroupInfo.GroupId]' \
  --output text
```

*Lists direction, protocol, ports, CIDR and referenced group for every rule in one group.*

```plaintext
False	tcp	5432	5432	None	sg-0b12c4d5e6f7a8b90
False	tcp	6379	6379	None	sg-0b12c4d5e6f7a8b90
```

Two inbound rules, both from the app group, no CIDR and no egress. This audit query finds any inbound rule open to the whole internet across the account:

```bash
aws ec2 describe-security-group-rules \
  --query 'SecurityGroupRules[?CidrIpv4==`"0.0.0.0/0"` && IsEgress==`false`].[GroupId,FromPort,ToPort]' \
  --output text
```

*Before the fix this listed the Redis and SSH rules. After it, only the ALB on 443 remains.*

```plaintext
sg-0a4c6e8f0b2d4f6a8	443	443
```

---

## 7. Advik's Rules, Rebuilt Properly

1. **Inventory:** list every group with `aws ec2 describe-security-groups` and map each to the servers using it.
2. **Write the chain:** `prod-alb`, `prod-app`, `prod-db` and `prod-redis` in Terraform, with group references instead of IP ranges.
3. **Remove SSH entirely:** engineers connect through AWS Systems Manager Session Manager, which needs no inbound port at all.
4. **Swap and test:** attach the new groups, then from an app server run `nc -zv -w 3` against Redis and PostgreSQL; from anywhere else it times out.
5. **Delete the old groups:** all 46 console groups removed once nothing used them.
6. **Guard the future:** the audit query runs in CI, and console changes to groups are blocked by IAM for everyone except the break glass role.

```plaintext
Connection to 10.20.16.40 6379 port [tcp/*] succeeded!
nc: connect to 10.20.16.40 port 6379 (tcp) timed out: Operation now in progress
```

The first line is from an app server on Ubuntu 24.04, the second from a host outside the app group.

> 💡 **What changed**
> 
> The rules did not get cleverer. They got owners. Every port that is open now has a description, a pull request and a reviewer, and the rule that opens Redis to the world cannot be added quietly at 2 AM any more.

---

## 8. Common Myths

**✅ Pros**

- Reality: security groups are stateful, so replies to allowed traffic need no extra rule.
- Reality: blocking one specific IP needs a network ACL or AWS WAF, not a security group.
- Reality: referencing another group scales better than listing IP addresses.
- Reality: Terraform removes the default allow all egress rule, so you write egress yourself.

**❌ Cons**

- Myth: you must add an outbound rule for every response.
- Myth: you can add a deny rule to a security group.
- Myth: private IP ranges in rules are always more secure than group references.
- Myth: new groups from Terraform can reach the internet by default.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Opening 22 or 6379 to 0.0.0.0/0 | Scanners find it within hours | Use Session Manager and group references |
| Mixing inline and separate rules | Rules flip back and forth on every apply | Pick separate rule resources and stick to them |
| Editing groups in the console | Terraform drift and unknown owners | Change rules only through code review |
| Changing description in place | Plan replaces the group and the delete hangs | Use name_prefix with create_before_destroy |
| Reading a timeout as an app bug | Hours spent in app logs | Timeout means blocked; refused means nothing listening |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Security group or network ACL? | Stateful vs stateless, allow only vs allow and deny, ENI vs subnet |
| How do you let only the app reach the database? | Ingress rule on the database group referencing the app group |
| Why does a new Terraform group block outbound traffic? | Terraform removes the default egress rule; add one explicitly |
| Inline rules or separate resources? | Separate resources, never mix them on one group |
| Timeout vs connection refused? | Timeout is usually a dropped packet; refused means no listener |

#### A weak answer and a strong one

> A security group is a firewall. I open the ports I need, like 22 and 443, to 0.0.0.0/0.

> A security group is a stateful, allow only firewall on each network interface. I build a chain in Terraform: the ALB group allows 443 from the internet, the app group allows 8080 only from the ALB group, and the database group allows 5432 only from the app group, all as separate rule resources with descriptions. SSH is replaced by Session Manager, and a CI query fails the build if any inbound rule opens to 0.0.0.0/0 except the ALB.

The strong answer shows layered design, the right Terraform resources and a control that stops mistakes coming back. That is what interviewers at payment and gaming companies listen for.

---

## 11. Try This Today

Security groups are free. A `t3.micro` or `t4g.micro` instance is covered by the free tier on eligible accounts; check your account before launching.

- **Build the chain:** create the `alb`, `app` and `db` groups from this lesson in the VPC you built two topics ago.
- **Read it back:** run the `describe-security-group-rules` command and confirm the database group has only group references.
- **Feel statefulness:** launch one small instance in the `app` group with no egress rule, and notice that `sudo apt update` hangs. Add the egress rule, apply, and try again.
- **Run the audit query:** check your own account for inbound rules open to `0.0.0.0/0`.
- **Clean up:** run `terraform destroy` and terminate the instance.

---

## 12. Key Takeaways

- A security group is a stateful, allow only firewall attached to network interfaces, and blocked traffic shows up as a timeout.
- Chain groups by reference: internet to ALB, ALB to app, app to database. Only the load balancer faces the internet.
- Use aws_security_group with separate aws_vpc_security_group_ingress_rule and egress_rule resources, and never mix in inline rules.
- Terraform removes the default egress rule, so write the outbound rules each group needs.
- Replace SSH with Session Manager and run an audit for 0.0.0.0/0 rules in CI.
- Next up is **IAM**, which moves from network access to identity access: who and what is allowed to call AWS APIs, written as Terraform roles and policies.
