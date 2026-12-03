# Security Groups

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-security-groups

Anika was the only cloud engineer at a logistics startup in Pune that tracked 9,000 delivery trucks for retail chains. The company was about to sign a ₹2.4 crore contract with a private bank, and the bank sent its security team to review the AWS account first. The review took one afternoon. The report came back with two findings marked critical: the production MySQL database on RDS accepted connections on port 3306 from `0.0.0.0/0`, and nine EC2 instances had port 22 open to the whole internet.

Anika checked one of those servers. `/var/log/auth.log` showed about 41,000 failed SSH logins in the last 24 hours, from addresses in dozens of countries. The account had 23 security groups, seventeen of them named `launch-wizard-1` to `launch-wizard-17`, and nobody knew which ones were still in use. The bank gave the team 72 hours to fix it or the deal would wait a quarter.

![Map of this topic. At the top is a black header node, Security Groups, pointing to six parts. What a group is, a firewall on each network interface. Chaining tiers, using groups as rule sources. Stateful rules, replies are allowed back. Audit and debug, finding 0.0.0.0/0 rules and testing with nc. CLI and Terraform, creating and changing rules. And interview questions, what they really ask.](../images/aws-security-groups/1796023129218-736922772.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Security Group Actually Is

> 💡 **In one line**
> 
> A security group is a stateful virtual firewall attached to a network interface in a VPC, holding allow rules only, that decides which traffic can reach the resource and which traffic it can send out.

Every EC2 instance, RDS database, load balancer, Lambda function in a VPC and EKS node gets traffic through an **elastic network interface** (ENI). Security groups attach to that ENI, not to the subnet and not to the whole VPC. Two instances in the same subnet can have completely different rules.

A security group belongs to one VPC. You can attach several groups to one ENI, and AWS combines all their rules into one big allow list. By default an ENI can have 5 security groups and each group can hold 60 inbound and 60 outbound rules. Both numbers are quotas you can raise through Service Quotas, within limits.

---

## 2. How Security Groups Work: Stateful and Allow Only

Two properties explain almost every security group behaviour you will see on the job.

- **Allow rules only:** there is no deny rule. If no rule matches a packet, it is dropped. You cannot block one bad IP address with a security group; that job belongs to network ACLs or AWS WAF.
- **Stateful:** when an inbound request is allowed, the reply is allowed out automatically, whatever the outbound rules say. The same works the other way: if an instance starts an outbound connection that is allowed, the reply comes back in without an inbound rule.

![Flow of one packet through a security group. Top row: a packet arrives, TCP to port 3306. The inbound rules are checked for any allow rule that matches. If nothing matches, the packet is dropped silently and the client sees a timeout. Second row: if a match is found, the connection is tracked, and the reply goes out with no outbound rule needed, shown as the final black node.](../images/aws-security-groups/1796023131287-758944978.png)

*Security groups remember allowed connections, so replies flow back without extra rules.*

The drop is silent. AWS does not send back a TCP reset, so the client waits until it gives up. That detail is very useful when debugging, as section 6 shows.

Here is how they compare with network ACLs, the next topic.

| Feature | Security group | Network ACL |
|---|---|---|
| Attached to | Network interface (instance, RDS, ALB) | Subnet |
| State | Stateful, replies allowed automatically | Stateless, replies need their own rule |
| Rule types | Allow only | Allow and deny |
| Rule order | All rules checked together | Lowest rule number first, first match wins |
| Default for a new one | No inbound, all outbound allowed | Custom NACL denies everything until you add rules |
| Can use another group as source | Yes | No, CIDR ranges only |

---

## 3. Rules and Defaults, Field by Field

Each rule has the same few fields. The console hides some of them behind friendly names like "MySQL/Aurora", but underneath it is always this.

| Field | Example | Meaning |
|---|---|---|
| Direction | Inbound or outbound | Traffic coming to the ENI or leaving it |
| Protocol | tcp, udp, icmp, or -1 | -1 means all protocols |
| Port range | 443, or 1024 to 65535 | Single port or a range |
| Source or destination | 10.0.0.0/16, sg-0c4f9e2a71b3d5e86, pl-xxxx | A CIDR, another security group or a prefix list |
| Description | app servers to MySQL | Free text; future you will thank you |

Know the defaults, because they surprise people:

- **A new security group:** has no inbound rules and one outbound rule allowing all traffic to `0.0.0.0/0`.
- **The default security group:** every VPC gets one named `default`. It allows inbound traffic only from members of itself and all outbound. You cannot delete it, and it is a bad place for real workloads.
- **The launch wizard:** the EC2 console creates groups named `launch-wizard-N` and often suggests SSH from anywhere. This is exactly how Anika's account filled up.

---

## 4. Creating Groups and Rules with the AWS CLI

The console is fine for learning, but on the job you will read and change groups from the CLI or Terraform. Start by creating a group for the application servers.

```bash
aws ec2 create-security-group \
  --group-name app-sg \
  --description "App servers behind the ALB" \
  --vpc-id vpc-0a7d3e5c91b24f6d8
```

*Every group needs a name, a description and the VPC it lives in.*

The CLI returns the new group ID. Output from AWS CLI v2; your IDs will differ.

```plaintext
{
    "GroupId": "sg-0b8e14c6d2a7f9035",
    "SecurityGroupArn": "arn:aws:ec2:ap-south-1:123456789012:security-group/sg-0b8e14c6d2a7f9035"
}
```

Now allow port 8080 only from the load balancer's group, instead of from an IP range.

```bash
aws ec2 authorize-security-group-ingress \
  --group-id sg-0b8e14c6d2a7f9035 \
  --protocol tcp \
  --port 8080 \
  --source-group sg-0e92d7a4c13f8b560
```

*`--source-group` means any ENI that carries the ALB's security group may connect.*

```plaintext
{
    "Return": true,
    "SecurityGroupRules": [
        {
            "SecurityGroupRuleId": "sgr-04f1a9c7e2b8d3605",
            "GroupId": "sg-0b8e14c6d2a7f9035",
            "GroupOwnerId": "123456789012",
            "IsEgress": false,
            "IpProtocol": "tcp",
            "FromPort": 8080,
            "ToPort": 8080,
            "ReferencedGroupInfo": {
                "GroupId": "sg-0e92d7a4c13f8b560",
                "UserId": "123456789012"
            }
        }
    ]
}
```

Every rule now has its own ID starting with `sgr-`. To remove a rule, revoke it by that ID.

```bash
aws ec2 revoke-security-group-ingress \
  --group-id sg-0b8e14c6d2a7f9035 \
  --security-group-rule-ids sgr-0d6c2b9a8e7f14352
```

> **Note**
> 
> Removing a rule does not always cut connections that are already open. Tracked connections can keep flowing until they close or time out, and the default idle timeout for an established TCP connection is 5 days. If you must cut an attacker's SSH session right now, stop the process on the instance or use a network ACL deny.

---

## 5. Chaining Tiers by Referencing Security Groups

This is the single most useful security group pattern. Instead of writing IP ranges, each tier allows traffic only from the security group of the tier in front of it.

![Three tier chain from top to bottom. Users on the internet send HTTPS on port 443. The load balancer carries alb-sg, which allows 443 from 0.0.0.0/0. The EC2 app instances carry app-sg, which allows 8080 only from alb-sg. The RDS MySQL database carries db-sg, which allows 3306 only from app-sg, shown as the final black node.](../images/aws-security-groups/1796023130363-579299552.png)

*Each tier trusts only the group in front of it, never an IP range.*

Why references beat CIDRs: Auto Scaling changes instances and private IPs all day. "3306 from app-sg" works for every new instance that launches with that group. "3306 from 10.0.0.0/16" quietly lets in every machine in the VPC, including a forgotten test box.

#### The same chain in Terraform

With AWS provider version 5 and later, the recommended style is one resource per rule, using `aws_vpc_security_group_ingress_rule` and `aws_vpc_security_group_egress_rule`.

```hcl
resource "aws_security_group" "app" {
  name        = "app-sg"
  description = "App servers behind the ALB"
  vpc_id      = var.vpc_id
}

resource "aws_security_group" "db" {
  name        = "db-sg"
  description = "RDS MySQL for the tracking service"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = var.alb_sg_id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
  description                  = "ALB to app on 8080"
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
  description                  = "App servers to MySQL"
}

resource "aws_vpc_security_group_egress_rule" "app_all_out" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "App servers to anywhere"
}
```

*Validated with `terraform validate`. Note that `ip_protocol = "-1"` takes no ports.*

One Terraform detail catches people: when Terraform creates an `aws_security_group`, it removes the default allow all outbound rule. If you want outbound traffic, you must declare it, as the last resource does.

> 💡 **Think of it like an office building**
> 
> The ALB group is the front gate that lets in any visitor with a pass. The app group is the office floor that lets in only people who came through the front gate. The database group is the server room that opens only for people already working on the office floor. Nobody walks from the street straight into the server room.

---

## 6. Auditing and Debugging Security Groups

#### Find groups open to the world on SSH

```bash
aws ec2 describe-security-groups \
  --filters Name=ip-permission.cidr,Values=0.0.0.0/0 Name=ip-permission.from-port,Values=22 \
  --query 'SecurityGroups[].[GroupId,GroupName]' \
  --output table
```

This is roughly what Anika saw on the first day. Your group IDs will differ.

```plaintext
--------------------------------------------
|          DescribeSecurityGroups          |
+-----------------------+------------------+
|  sg-0a1b2c3d4e5f60718 |  launch-wizard-3 |
|  sg-07c9e1f2a3b4d5c68 |  launch-wizard-9 |
|  sg-0f5e4d3c2b1a09876 |  bastion-old     |
+-----------------------+------------------+
```

#### List every rule in one group

```bash
aws ec2 describe-security-group-rules \
  --filters Name=group-id,Values=sg-0c4f9e2a71b3d5e86 \
  --query 'SecurityGroupRules[].[IsEgress,IpProtocol,FromPort,ToPort,CidrIpv4,ReferencedGroupInfo.GroupId]' \
  --output text
```

```plaintext
False	tcp	3306	3306	0.0.0.0/0	None
True	-1	-1	-1	0.0.0.0/0	None
```

*Line one is the critical finding: MySQL open to anywhere. Line two is the normal allow all outbound rule.*

#### Timeout or refused? Let the client tell you

From an app server, test the database port with `nc`. These outputs come from the OpenBSD netcat that ships with Ubuntu.

```bash
nc -zv -w 5 10.0.12.47 3306
```

```plaintext
nc: connect to 10.0.12.47 port 3306 (tcp) timed out: Operation now in progress

nc: connect to 10.0.12.47 port 3306 (tcp) failed: Connection refused

Connection to 10.0.12.47 3306 port [tcp/mysql] succeeded!
```

- **Timed out:** something dropped the packet silently. Suspect a security group, a network ACL or a route.
- **Connection refused:** the network path is open, but nothing is listening on that port. Look at the service, not the firewall.
- **Succeeded:** the path and the listener are both fine. The problem is higher up, such as credentials or TLS.

For harder cases, **VPC Reachability Analyzer** names the exact security group or ACL blocking a path, and **VPC Flow Logs** show ACCEPT and REJECT records for real traffic.

---

## 7. Anika's Fix, Step by Step

Anika finished in under two days, without a single minute of downtime.

1. **Inventory:** ran the 0.0.0.0/0 filter for ports 22 and 3306 and listed which ENIs used each group with `aws ec2 describe-network-interfaces --filters Name=group-id,Values=<id>`.
2. **Remove SSH from the internet:** attached an instance role with the `AmazonSSMManagedInstanceCore` policy (the SSM agent was already on the Ubuntu and Amazon Linux AMIs), tested `aws ssm start-session`, then revoked every port 22 rule.
3. **Build the chain:** created alb-sg, app-sg and db-sg in Terraform, with app-sg allowing 8080 only from alb-sg and db-sg allowing 3306 only from app-sg.
4. **Swap, then revoke:** attached db-sg to the RDS instance alongside the old group, confirmed the app still connected, then removed the old group.
5. **Delete the clutter:** deleted unused launch-wizard groups. AWS refuses to delete a group still in use, which kept this safe.
6. **Prove it:** re-ran the audit commands and attached the empty output to the reply to the bank.

The next day `auth.log` showed zero failed SSH logins, because port 22 was no longer reachable from outside at all. The 23 groups became 6, each with a description on every rule. The bank's team re-ran its scan, found only port 443 open on the load balancer, and the contract was signed that week.

---

## 8. Common Myths

**✅ Pros**

- Reality: security groups allow only. To block a specific IP you need a network ACL or AWS WAF.
- Reality: an allowed request gets its reply back automatically, because the group is stateful.
- Reality: groups attach to network interfaces, so two instances in one subnet can have different rules.

**❌ Cons**

- Myth: you can add a deny rule to a security group for a bad IP.
- Myth: every inbound rule needs a matching outbound rule for replies.
- Myth: a security group protects a whole subnet.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| SSH or RDP open to 0.0.0.0/0 | Bots try thousands of passwords a day | Use Session Manager, or allow only a VPN or office CIDR |
| Database port open to the VPC CIDR | Any machine in the VPC can reach the database | Allow the port only from the app tier's security group |
| Putting workloads in the default group | Unrelated resources can all talk to each other | Create a named group per tier and leave default unused |
| Rules without descriptions | Nobody dares to delete anything later | Describe every rule with who and why |
| Forgetting egress in Terraform | Instances cannot reach package repos or APIs | Declare an aws_vpc_security_group_egress_rule |

---

## 10. Interview Questions on This Topic

Security groups come up in nearly every AWS round, often as a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| What is a security group? | Stateful, allow only, attached to ENIs, scoped to one VPC |
| Security group vs network ACL? | ENI vs subnet, stateful vs stateless, allow only vs allow and deny, evaluation order |
| How do you let only the app tier reach RDS? | Inbound 3306 on db-sg with app-sg as the source, not a CIDR |
| An app gets a timeout to the database. What do you check? | Security groups both sides, NACLs, routes, then Reachability Analyzer and flow logs |
| How do you block one attacking IP? | Not possible in a security group; use a NACL deny or AWS WAF |

#### A weak answer and a strong one

> A security group is a firewall for EC2 where you open the ports you need.

> A security group is a stateful, allow only firewall attached to network interfaces in a VPC, so replies to allowed traffic flow back automatically. I chain tiers by reference: the ALB group allows 443 from anywhere, the app group allows 8080 only from the ALB group, and the database group allows 3306 only from the app group. In my last role I removed every port 22 rule by moving the team to Session Manager, and the audit found nothing open except 443 on the load balancer.

---

## 11. Try This Today

Everything here fits in the AWS free tier. Use the Mumbai region `ap-south-1` or any region near you.

- **Launch two t3.micro or t2.micro instances:** in the default VPC: one called web and one called db. Give each its own new security group.
- **Break it on purpose:** from web, run `nc -zv -w 5 <db private IP> 3306`. You will see a timeout because db-sg has no inbound rule.
- **Fix it the right way:** add inbound 3306 on db-sg with web's security group as the source, install MariaDB on db, and run the test again until it succeeds.
- **Clean up:** terminate both instances and delete the two groups so nothing keeps running.

---

## 12. Key Takeaways

- A security group is a stateful firewall attached to network interfaces, with allow rules only.
- New groups allow nothing in and everything out; Terraform removes that outbound rule unless you declare it.
- Chain tiers by referencing security groups instead of IP ranges, so scaling never breaks the rules.
- A timeout points to a firewall or route; connection refused points to the service.
- Session Manager removes the need to open port 22 to anyone.
- Next up is **Network ACLs**, which adds a stateless, subnet level firewall with real deny rules on top of security groups.
