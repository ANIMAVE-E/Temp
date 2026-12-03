# Security Groups

*Security (DevSecOps) › Infrastructure Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-security-groups

Pihu was an SRE at an edtech company in Hyderabad that ran online mock tests for engineering entrance exams. On the Sunday of the biggest mock test of the year, 40,000 students were writing the paper at the same time. At 10:47 AM every one of them was logged out. Sessions lived in a Redis server on EC2, and every key in it had vanished.

The cause took Pihu an hour to find. Eight months earlier, someone had added a security group rule allowing port 6379 from `0.0.0.0/0` so a vendor could debug a caching issue. The rule was meant to be temporary. An automated scanner on the internet found the open Redis, ran `FLUSHALL` and tried to plant a cron job. The test restarted after 35 minutes, and the support team answered 6,000 angry emails that week.

When Pihu audited the account the next day, there were 214 security groups. Thirty seven of them allowed the whole internet on ports other than 443. Nobody knew who had added most of them, or why.

![Map of this topic. At the top is a black header node, Security Groups, pointing to a dashed box with six parts. How they work, stateful allow lists. Auditing what is open, with the CLI, AWS Config and flow logs. Tiered design, groups that reference groups. Closing port 22, Pihu's Redis incident fix. Writing them in Terraform, one rule per resource. And interview questions, what they really ask.](../images/security-devsecops-security-groups/1796025106688-418850917.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Security Group Is

> 💡 **In one line**
> 
> A security group is a stateful virtual firewall attached to a network interface in AWS, made only of allow rules, so any traffic you do not explicitly allow in is dropped, and replies to allowed traffic are let back out automatically.

Security groups sit on the elastic network interface (ENI) of an EC2 instance, an RDS database, a load balancer, a Lambda function in a VPC or an EKS node. They are often the only thing standing between a service and the internet, which makes them one of the most important controls in any AWS account.

- **Allow only:** there are no deny rules. If nothing matches, the packet is dropped.
- **Stateful:** if a request is allowed in, the response goes out without any outbound rule, and the other way round.
- **Default for a new group:** no inbound rules and one rule allowing all outbound traffic. Terraform removes that outbound rule unless you add it back.
- **Sources:** a CIDR range, a prefix list or another security group.
- **Limits:** by default 60 inbound and 60 outbound rules per group and 5 groups per network interface, both adjustable through Service Quotas.

---

## 2. How a Packet Is Checked

Inside a VPC, two layers can filter traffic. The network ACL works at the subnet edge and the security group works at the network interface.

![How a packet is checked. In the first row, left to right, a packet arrives, TCP to port 6379. It first passes the network ACL, which works at subnet level and is stateless. Then it reaches the security group, highlighted in yellow, which works at ENI level and is stateful. Below, it splits into two outcomes: a black node, a rule matches, so it is delivered and the reply is allowed back; and a grey node, no rule matches, so it is silently dropped.](../images/security-devsecops-security-groups/1796025108035-368500155.png)

*Both layers must allow a packet, but only the security group remembers the connection.*

|  | Security group (AWS) | Network ACL (AWS) | NSG (Azure) | Firewall rules (GCP) |
|---|---|---|---|---|
| Attached to | Network interface | Subnet | Subnet or NIC | VPC network, by tag or service account |
| State | Stateful | Stateless | Stateful | Stateful |
| Rule types | Allow only | Allow and deny | Allow and deny | Allow and deny |
| Rule order | All rules evaluated together | Lowest number first | Priority number | Priority number |
| Reference other groups | Yes, by group ID | No | Application security groups | Tags or service accounts |

Because security groups are stateful and attach to each resource, they are where most of your real access decisions live. Network ACLs are a coarse second layer, useful for blocking a known bad range across a whole subnet.

---

## 3. Tiered Design: Groups That Reference Groups

The biggest upgrade most teams can make is to stop using IP ranges between their own tiers. Instead, allow traffic from a **security group**. Any instance that carries the source group is allowed, whatever its IP, and nothing else is.

![Three tier design in two rows. In the first row, the internet, students on phones and laptops, reaches the exam-alb group, which allows 443 from 0.0.0.0/0. In the second row, the ALB reaches the exam-app group, highlighted in yellow, which allows 8080 only from exam-alb. The app reaches the exam-cache group, shown in black, which allows 6379 only from exam-app.](../images/security-devsecops-security-groups/1796025107383-424801675.png)

*Only the load balancer faces the internet. Every other tier trusts a group, not an IP range.*

With this design, autoscaling can launch 50 new app servers and they reach Redis straight away, because they carry `exam-app`. A developer laptop on the office VPN cannot, because it does not. Referencing works within a VPC and across peered VPCs in the same Region.

> A rule that says "from exam-app" describes intent. A rule that says "from 10.0.0.0/8" describes a guess.

---

## 4. Writing Security Groups in Terraform

Use the separate rule resources `aws_vpc_security_group_ingress_rule` and `aws_vpc_security_group_egress_rule`, one rule per resource. They give each rule its own ID and description, and avoid the conflicts you get by mixing inline rules with standalone ones.

```hcl
resource "aws_security_group" "app" {
  name        = "exam-app"
  description = "App servers behind the ALB"
  vpc_id      = var.vpc_id
}

resource "aws_security_group" "cache" {
  name        = "exam-cache"
  description = "Redis, reachable only from app servers"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  description                  = "App port from the ALB only"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_to_cache" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.cache.id
  from_port                    = 6379
  to_port                      = 6379
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "cache_from_app" {
  security_group_id            = aws_security_group.cache.id
  description                  = "Redis from app servers only"
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 6379
  to_port                      = 6379
  ip_protocol                  = "tcp"
}
```

*Part of Pihu's new layout: the cache only accepts Redis from the app group, and the app only accepts traffic from the ALB group.*

- **referenced_security_group_id:** the source is a group, not an IP range.
- **description:** every rule says why it exists, so the next audit does not have to guess.
- **Explicit egress:** the app may talk to Redis and HTTPS endpoints only, which limits what malware could reach if a server is compromised.

---

## 5. Auditing What Is Open

Before fixing anything, Pihu needed a list. This script prints every inbound rule open to the whole IPv4 internet on any port other than 443, in the two Regions the company uses. It only reads, so it is safe to run with read only credentials.

```bash
#!/usr/bin/env bash
set -euo pipefail

query="SecurityGroupRules[?CidrIpv4=='0.0.0.0/0' && !IsEgress && to_string(FromPort)!='443'].[GroupId,FromPort,ToPort]"

for region in ap-south-1 ap-southeast-1; do
  echo "== ${region}"
  aws ec2 describe-security-group-rules --region "${region}" --query "${query}" --output text
done
```

*open-sgs.sh: `describe-security-group-rules` returns one entry per rule, and the JMESPath filter keeps world open inbound rules except 443.*

On an account like Pihu's the output looks like this; a port of -1 means the rule allows all traffic.

```plaintext
== ap-south-1
sg-0c4e7a91d2b3f5a68	6379	6379
sg-0c4e7a91d2b3f5a68	22	22
sg-0a8b7c6d5e4f3a291	3306	3306
sg-03f5b7d9e1a2c4b68	-1	-1
== ap-southeast-1
sg-0e2d4f6a8b1c3e597	22	22
```

The script misses IPv6 rules, so run it again with `CidrIpv6=='::/0'`. For continuous checks, enable AWS Config managed rules such as `restricted-ssh`, `restricted-common-ports` and `vpc-default-security-group-closed`, and turn on AWS Security Hub so findings land in one place.

#### Seeing who is knocking

VPC Flow Logs record accepted and rejected connections at the network interface. With flow logs sent to CloudWatch Logs, this Logs Insights query lists the sources that tried Redis and were rejected.

```plaintext
fields @timestamp, srcAddr, dstPort, action
| filter dstPort = 6379 and action = "REJECT"
| stats count(*) as attempts by srcAddr
| sort attempts desc
| limit 5
```

*CloudWatch Logs Insights query on a VPC flow log group.*

A week after the fix, the result showed hundreds of attempts from a handful of internet addresses. Those probes had been arriving all along; the only difference was that the security group now turned them away.

---

## 6. Closing Port 22 for Good

SSH from `0.0.0.0/0` is the most common risky rule in AWS. The best fix is not a narrower CIDR but no inbound SSH at all. AWS Systems Manager Session Manager gives a shell over an outbound HTTPS connection from the SSM agent.

```bash
aws ssm start-session --target i-0b7d3e5f9a1c2d468 --region ap-south-1
```

*Needs the SSM agent on the instance, an instance profile with the AmazonSSMManagedInstanceCore policy, and outbound 443 to the SSM endpoints.*

```plaintext
Starting session with SessionId: pihu-0d8f2a6c41b9e7305
sh-5.2$
```

Every session is tied to an IAM identity and can be logged to CloudWatch Logs or S3, which is far better evidence than a shared SSH key. Once Session Manager works, remove the port 22 rule.

```bash
aws ec2 revoke-security-group-ingress --group-id sg-0c4e7a91d2b3f5a68 --security-group-rule-ids sgr-0b1c2d3e4f5a6b7c8 --region ap-south-1
```

---

## 7. Pihu's Fix, Step by Step

1. **Stop the bleeding:** revoked the 6379 rule, restored sessions from the app side and added a Redis password and TLS.
2. **List everything open:** ran the audit script and tagged each of the 37 world open groups with an owner.
3. **Redesign the tiers:** rebuilt ALB, app and cache groups in Terraform with group references instead of CIDRs.
4. **Remove SSH:** moved the whole team to Session Manager and deleted every port 22 rule.
5. **Lock the defaults:** stripped all rules from each VPC's default group so nothing could use it by accident.
6. **Watch continuously:** enabled AWS Config rules and Security Hub, plus flow logs on the data subnets.
7. **Block in review:** the Checkov check for SSH from the internet now fails any pull request that tries it.

At the next quarterly pen test, the external scan found exactly one open port on the whole account: 443 on the load balancer. The mock test season finished without a single logout incident.

> 💡 **What changed**
> 
> Pihu did not add a smarter firewall. Each tier now trusts a named group instead of an address range, nobody needs inbound SSH, and every rule has an owner and a reason. Temporary rules became impossible to forget because the pipeline and AWS Config both watch for them.

---

## 8. Common Myths

**✅ Pros**

- Reality: a private subnet without a public route helps, but a wide rule still exposes the service to everything inside the VPC and peered networks.
- Reality: security groups have no deny rules; you block by not allowing.
- Reality: stateful means reply traffic is automatic, so you do not need wide outbound rules for responses.
- Reality: temporary rules are the ones most often forgotten; add an owner tag and an expiry review.

**❌ Cons**

- Myth: the instance is in a private subnet, so 0.0.0.0/0 on the group is harmless.
- Myth: you can add a deny rule to a security group to block one bad IP.
- Myth: you must open high outbound ports so replies can get back.
- Myth: a quick temporary rule is fine because someone will remove it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| SSH or RDP open to 0.0.0.0/0 | Constant brute force attempts and real breaches | Session Manager, or a VPN range at most |
| Databases and caches open to the internet | Data wiped or stolen by automated scanners | Allow only from the app tier's group |
| Using the VPC default group | Unrelated resources can talk to each other | Remove its rules and create purpose built groups |
| Rules without descriptions | Nobody dares delete anything during audits | Describe every rule and tag an owner |
| Forgetting IPv6 | ::/0 rules stay open after IPv4 is fixed | Audit CidrIpv6 rules as well |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Security group vs network ACL? | Stateful vs stateless, ENI vs subnet, allow only vs allow and deny, rule order |
| How do you block a single IP? | Not possible in a security group; use a NACL deny or AWS WAF |
| How do you connect app and DB tiers? | Reference the app group as the DB rule's source, not a CIDR |
| How do you avoid SSH exposure? | Session Manager, IAM based access, session logging, no port 22 |
| How do you find risky rules? | describe-security-group-rules, AWS Config rules, Security Hub, flow logs |

#### A weak answer and a strong one

> Security groups are firewalls in AWS. I open the ports the application needs.

> A security group is a stateful allow list on the network interface, so replies are automatic and unmatched traffic is dropped. Only the load balancer accepts the internet on 443; the app group accepts 8080 from the load balancer's group, and the database accepts 5432 from the app group. We use Session Manager instead of SSH, describe every rule, and AWS Config flags anything open to 0.0.0.0/0.

The strong answer explains the behaviour, shows a real tiered layout using group references, and adds how risky rules are prevented and detected.

---

## 11. Try This Today

About 30 minutes on an AWS free tier account; delete everything afterwards.

- **Build two groups:** create `lab-app` and `lab-db` in the default VPC, and allow 5432 into `lab-db` only from `lab-app`.
- **Audit:** run `aws ec2 describe-security-group-rules --filters Name=group-id,Values=<lab-db id>` and find the `ReferencedGroupInfo` field.
- **Run the script:** run the audit script from section 5 against your own account and explain every line it prints.
- **Try Session Manager:** launch a free tier Amazon Linux 2023 instance with the AmazonSSMManagedInstanceCore role and no inbound rules, then connect with `aws ssm start-session`.

---

## 12. Key Takeaways

- Security groups are stateful allow lists on network interfaces; unmatched traffic is dropped and replies are automatic.
- Only the internet facing tier should accept 0.0.0.0/0, and usually only on 443.
- Reference security groups between tiers instead of IP ranges.
- Replace inbound SSH with Session Manager and describe every rule you keep.
- Audit with describe-security-group-rules and keep watching with AWS Config, Security Hub and flow logs.
- Next up is **Firewalls**, which looks at network firewalls, web application firewalls and how they work alongside security groups.
