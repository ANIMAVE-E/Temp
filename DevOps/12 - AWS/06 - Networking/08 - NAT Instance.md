# NAT Instance

*AWS › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-nat-instance

Charvi ran infrastructure for a 14 person SaaS startup in Jaipur that sold billing software to clinics. Production lived in one VPC, and three more VPCs held dev, QA and a sales demo setup. Each of those three had its own NAT gateway, copied from the production Terraform. Together the non production VPCs pushed maybe 20 GB a month to the internet, mostly package downloads, yet the three NAT gateways cost about ₹10,500 a month just for being switched on.

The founders asked Charvi to cut cloud spend by ₹8,000 a month before the next funding round. Charvi decided to replace the three NAT gateways with small EC2 instances doing the same job. The first attempt took a Saturday afternoon. The instance launched, the route was added, and the private servers still could not reach anything. Two hours of checking security groups later, the cause turned out to be a single checkbox that every NAT instance needs and almost nobody remembers.

This lesson builds a NAT instance properly, explains that checkbox, and helps you decide when a NAT instance is the right call and when it is not.

![Map of this topic. At the top is a black header node, NAT Instance, pointing to six parts. Your own NAT box, an EC2 instance doing translation. Linux setup, ip_forward and iptables. Source/dest check, which must be turned off. Charvi's dev bill, three idle NAT gateways. Gateway vs instance, cost, effort and limits. And interview questions, what they really ask.](../images/aws-nat-instance/1796033692444-62054657.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a NAT Instance Is

> 💡 **In one line**
> 
> A NAT instance is an ordinary EC2 instance in a public subnet, configured with Linux IP forwarding and NAT rules, that private subnets use as their route to the internet instead of a managed NAT gateway.

It does the same job as the NAT gateway from the previous topic: private servers send internet bound traffic to it, it rewrites the source address to its own public IP, and it sends replies back to the right server. The difference is who runs it. With a NAT gateway, AWS does everything. With a NAT instance, you choose the instance type, install the rules, patch the OS, watch its health and handle failure.

AWS used to publish a ready made NAT AMI, but it was built on the original Amazon Linux AMI, which reached end of support in 2023. Today you build your own on Amazon Linux 2023 or another current distribution, or use a community image that you have reviewed.

---

## 2. How Traffic Flows Through It

![Flow through a NAT instance in three rows. First row: a server at 10.1.12.7 in a private subnet, then the private route table sending 0.0.0.0/0 to the NAT instance's network interface. Second row, in yellow: the NAT instance with source/destination check off, then the Linux kernel with ip_forward and an iptables MASQUERADE rule. Third row: the internet gateway, where the source is now 3.110.84.21, and in black, the reply returns and connection tracking maps it back to the private server.](../images/aws-nat-instance/1796033693900-383179784.png)

*The route sends traffic to the instance, and the Linux kernel does the translation.*

Three things must all be true for this to work:

- **The route:** the private route table sends `0.0.0.0/0` to the NAT instance's network interface (ENI).
- **The AWS setting:** source/destination check is disabled on that instance.
- **The Linux setup:** IP forwarding is on, and an iptables rule masquerades outgoing traffic behind the instance's own address. Linux connection tracking remembers each mapping so replies go back to the right private server.

---

## 3. Source/Destination Check, the Setting Everyone Misses

By default, every EC2 network interface drops any packet where the instance is neither the source nor the destination. That is a sensible safety rule for normal servers. A NAT instance, though, handles packets whose source is a private server and whose destination is somewhere on the internet. With the check on, AWS silently drops them. That was Charvi's lost Saturday.

```bash
aws ec2 modify-instance-attribute \
  --instance-id i-0c4e8a2f7b1d39605 \
  --no-source-dest-check

aws ec2 describe-instances \
  --instance-ids i-0c4e8a2f7b1d39605 \
  --query 'Reservations[0].Instances[0].SourceDestCheck'
```

*Turn the check off, then confirm it. The second command prints the current value.*

```plaintext
false
```

> **Note**
> 
> No error appears anywhere when the check is still on. Packets just vanish. If a new NAT instance does not work, check this setting before anything else.

---

## 4. Building One on Amazon Linux 2023

Launch a small instance, for example `t4g.nano` on the arm64 Amazon Linux 2023 AMI, in a public subnet. This user data script turns it into a NAT box on first boot:

```bash
#!/bin/bash
set -euo pipefail

dnf install -y iptables-services
systemctl enable --now iptables

echo "net.ipv4.ip_forward=1" > /etc/sysctl.d/custom-ip-forwarding.conf
sysctl -p /etc/sysctl.d/custom-ip-forwarding.conf

IFACE=$(ip route show default | awk '{print $5; exit}')
iptables -t nat -A POSTROUTING -o "$IFACE" -j MASQUERADE
iptables -F FORWARD
service iptables save
```

*Install the iptables service, enable IP forwarding permanently, masquerade traffic leaving the main interface, clear the default FORWARD reject rule and save the rules so they survive a reboot.*

Line by line, the important parts:

- **net.ipv4.ip_forward=1:** lets the kernel pass packets from one host to another. Without it, Linux only accepts packets meant for itself.
- **IFACE:** finds the interface used by the default route. On Nitro instances it is usually `ens5`, but reading it is safer than guessing.
- **MASQUERADE:** rewrites the source address of outgoing packets to the instance's own address.
- **iptables -F FORWARD:** removes the reject rule that the iptables service adds to the FORWARD chain by default.

After boot, connect with Session Manager and check the result. On an Amazon Linux 2023 instance it looks like this:

```bash
sysctl net.ipv4.ip_forward
sudo iptables -t nat -S POSTROUTING
```

```plaintext
net.ipv4.ip_forward = 1
-P POSTROUTING ACCEPT
-A POSTROUTING -o ens5 -j MASQUERADE
```

---

## 5. Wiring It In with the CLI and Terraform

The private route table must point at the NAT instance's network interface:

```bash
aws ec2 create-route \
  --route-table-id rtb-08e1c5a7d2b4f9603 \
  --destination-cidr-block 0.0.0.0/0 \
  --network-interface-id eni-0a9d3f6c1e7b25804
```

```plaintext
{
    "Return": true
}
```

In Terraform, the same setup fits in a few resources. The security group lets the whole VPC send traffic in, and an Elastic IP keeps the public address fixed across stops and starts.

```hcl
data "aws_ssm_parameter" "al2023_arm" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64"
}

resource "aws_security_group" "nat" {
  name   = "dev-nat"
  vpc_id = aws_vpc.dev.id
}

resource "aws_vpc_security_group_ingress_rule" "from_vpc" {
  security_group_id = aws_security_group.nat.id
  cidr_ipv4         = "10.1.0.0/16"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "to_internet" {
  security_group_id = aws_security_group.nat.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_instance" "nat" {
  ami                    = data.aws_ssm_parameter.al2023_arm.value
  instance_type          = "t4g.nano"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.nat.id]
  source_dest_check      = false
  user_data              = file("${path.module}/nat-user-data.sh")

  tags = {
    Name = "dev-nat"
  }
}

resource "aws_eip" "nat" {
  domain   = "vpc"
  instance = aws_instance.nat.id
}

resource "aws_route" "private_default" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  network_interface_id   = aws_instance.nat.primary_network_interface_id
}
```

*`source_dest_check = false` is the Terraform version of the checkbox from section 3.*

---

## 6. NAT Instance vs NAT Gateway

|  | NAT instance | NAT gateway |
|---|---|---|
| Who manages it | You: OS patches, rules, monitoring | AWS |
| Availability | One instance; failover is your job | Managed within its zone |
| Bandwidth | Depends on instance type; small types burst then drop | 5 Gbps scaling to 100 Gbps |
| Cost | Instance, EBS and public IPv4 charges | Hourly charge plus per GB processed |
| Security groups | Yes, attach like any instance | Not supported |
| Extras | Port forwarding, custom rules, can double as a proxy | None, it only does NAT |
| Source/dest check | Must be disabled | Not applicable |

The decision usually comes down to two questions: how much traffic and how critical it is, and whether your team can look after one more server.

![Decision flow from top to bottom. It starts with need outbound access, which NAT to use? First yellow decision: production or heavy traffic? If yes, use a NAT gateway, one per AZ, managed, shown in black. If no, second yellow decision: can you patch and monitor it? If yes, use a NAT instance, a t4g.nano with its own Elastic IP, shown in black. If no, use a NAT gateway and pay to skip the upkeep.](../images/aws-nat-instance/1796033695137-953707528.png)

*NAT instances fit small, low risk environments. Production usually belongs on NAT gateways.*

> 💡 **Where the savings really come from**
> 
> A NAT instance has no per GB processing charge, so it shines when traffic is low and steady. For production, the hours you spend patching, monitoring and recovering an instance often cost more than the NAT gateway bill you saved.

Small burstable instances such as `t4g.nano` have a low baseline network bandwidth and only burst higher for short periods. That is fine for package downloads in dev, and a real limit for a busy production service.

---

## 7. Charvi's Fix, Step by Step

1. **Write the user data:** the script from section 4, saved as `nat-user-data.sh` in the shared Terraform module.
2. **Swap the module:** dev, QA and demo VPCs used the NAT instance module; production kept its NAT gateways untouched.
3. **Disable the check:** `source_dest_check = false` in Terraform, so nobody has to remember it again.
4. **Pin the IP:** attach an Elastic IP so the address stays the same after a stop and start.
5. **Test from inside:** `curl -s https://checkip.amazonaws.com` from a dev server returned `3.110.84.21`, the NAT instance's Elastic IP.
6. **Watch it:** a CloudWatch alarm on the instance status check, with automatic recovery enabled, and patching through Systems Manager Patch Manager every week.

Each NAT instance cost about ₹660 a month including the public IPv4 address and a small EBS volume, so the three environments dropped from about ₹10,500 to about ₹2,000. That was a saving of roughly ₹8,500, a little over the target, and production kept its managed gateways.

---

## 8. Common Myths

**✅ Pros**

- Reality: NAT instances still work and are fully supported; you just build and run them yourself.
- Reality: a NAT instance can be cheaper only when traffic is low and someone owns its upkeep.
- Reality: security groups do apply to a NAT instance, unlike a NAT gateway.
- Reality: an instance only becomes a NAT after IP forwarding, NAT rules and the check change.

**❌ Cons**

- Myth: NAT instances are deprecated and cannot be used anymore.
- Myth: a NAT instance is always the cheaper choice.
- Myth: a NAT instance ignores security groups like a NAT gateway.
- Myth: any EC2 instance in a public subnet works as a NAT.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving source/dest check on | All forwarded packets are silently dropped | Disable it in Terraform with source_dest_check = false |
| Setting ip_forward only with sysctl -w | Forwarding stops after a reboot | Write it to a file in /etc/sysctl.d |
| Not saving iptables rules | The MASQUERADE rule disappears on reboot | Run service iptables save |
| Security group allows nothing from the VPC | Private servers cannot reach the instance | Allow inbound from the private CIDR ranges |
| Using an auto assigned public IP | The IP changes after stop and start, breaking allow lists | Attach an Elastic IP |
| Using it for heavy production traffic | Bandwidth limits and a single point of failure | Use a NAT gateway per zone for production |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a NAT instance? | EC2 in a public subnet with IP forwarding and MASQUERADE, used as the route for private subnets |
| Why disable source/destination check? | EC2 drops packets not addressed to or from the instance; a NAT forwards other hosts' traffic |
| NAT instance or NAT gateway? | Managed and scalable vs cheap and hands on; production vs low traffic environments |
| How do you make a NAT instance resilient? | Status check alarms with recovery, one per zone, or an Auto Scaling group that updates the route |
| Private servers cannot reach the internet through it. What do you check? | Route to the ENI, source/dest check, ip_forward, iptables rule, security group |

#### A weak answer and a strong one

> A NAT instance is an old way of doing NAT. Now everyone uses NAT gateways.

> A NAT instance is an EC2 instance in a public subnet with IP forwarding on, an iptables MASQUERADE rule and source/destination check disabled, so it can forward traffic that is not its own. I would not use it for busy production traffic because it is a single point of failure and its bandwidth depends on the instance type. For our dev and QA VPCs, a t4g.nano NAT instance replaced three NAT gateways and saved about ₹8,500 a month.

The strong answer shows the candidate understands the mechanism, knows its limits and has made a real cost decision with it.

---

## 11. Try This Today

This fits in the AWS free tier or free credits for new accounts. Delete everything when you finish, because public IPv4 addresses are billed by the hour.

- **Build:** create a VPC with one public and one private subnet. Launch an Amazon Linux 2023 instance in the public subnet with the user data from section 4.
- **Break it:** add the `0.0.0.0/0` route to its ENI but leave source/destination check on. From a private instance, run `curl -s --max-time 5 https://checkip.amazonaws.com` and watch it time out.
- **Fix it:** disable the check with `aws ec2 modify-instance-attribute --no-source-dest-check` and run the same curl. You should see the NAT instance's public IP.
- **Clean up:** terminate both instances, delete the VPC and release any Elastic IP.

---

## 12. Key Takeaways

- A NAT instance is an EC2 instance you configure to translate traffic for private subnets.
- It needs three things: a route to its ENI, source/destination check disabled and Linux NAT setup.
- On Amazon Linux 2023 that means ip_forward in /etc/sysctl.d and a saved iptables MASQUERADE rule.
- It suits low traffic, non production VPCs; production usually belongs on NAT gateways per zone.
- You own its patching, monitoring, bandwidth limits and failover.
- Next up is **Security Groups**, which explains the stateful firewall around every instance, including the rules a NAT instance needs.
