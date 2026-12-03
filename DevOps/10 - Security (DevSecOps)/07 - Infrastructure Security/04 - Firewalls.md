# Firewalls

*Security (DevSecOps) › Infrastructure Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-firewalls

Viraj was the only DevOps engineer at an edtech startup in Pune with about 2.4 lakh students. Three weeks before a big mock test season, a backend developer opened Redis port 6379 to `0.0.0.0/0` in an AWS security group so they could debug a cache bug from home. The plan was to close it after ten minutes. Nobody did, and Redis protected mode had been switched off for the same test.

At 6:40 AM on a Monday, 1.8 lakh logged in students were suddenly thrown out of the app. Redis had been wiped by an automated scanner, and the only key left was a ransom note. Sessions came back after 52 minutes, but support got more than 3,000 tickets that morning. When Viraj went through the AWS account later that day, 9 of the 31 security groups allowed the whole internet on ports that had no business being public: SSH, MongoDB, Redis and an Elasticsearch port.

Nothing here needed a fancy security product. It needed firewalls that were set up with one rule in mind: deny everything, then allow only what a service truly needs. This lesson shows how Viraj rebuilt them.

![Map of this topic. A black header node reads Firewalls and points to six parts. What a firewall does: allow, deny and default deny. Host firewalls: ufw, nftables and firewalld. Stateless vs stateful: does it remember connections. Cloud firewalls: security groups, NACLs and NSGs. Layers of filtering: from the WAF down to the host. Interview questions: what they really ask.](../images/security-devsecops-firewalls/1796026493234-172483031.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Firewall Actually Does

> 💡 **In one line**
> 
> A firewall is a set of rules that decides which network traffic may enter or leave a machine or network, based on things like source address, destination port and protocol, and drops everything the rules do not allow.

Every packet carries a few facts a firewall can check: the source IP, the destination IP, the protocol (TCP, UDP, ICMP) and the ports. A rule says something like *allow TCP to port 443 from anywhere* or *allow TCP to port 22 only from 10.20.0.0/16*. Anything that matches no rule falls through to the **default policy**.

The single most important idea in this lesson is **default deny**. You start with everything blocked and open only the ports a service needs, from only the sources that need them. Viraj's Redis leak happened because one rule turned a private cache into a public one, and nothing else stood in the way.

- **Ingress:** traffic coming into the machine or network.
- **Egress:** traffic going out. Often left wide open, which is how stolen data leaves.
- **Allow list:** the rules that let specific traffic in. Keep it short and specific.
- **Blast radius:** how much damage one bad rule can do. A rule with `0.0.0.0/0` on a database port has the biggest possible radius.

---

## 2. Stateless vs Stateful Firewalls

This difference trips up a lot of engineers, so it is worth getting straight early.

A **stateless** firewall checks every packet on its own and remembers nothing. If you allow requests in on port 443, you must also write a rule that allows the replies out. Replies go to the client's *ephemeral port*, a random high port. Linux picks these from 32768 to 60999 by default, and other systems use other ranges, so AWS suggests allowing 1024 to 65535 for return traffic in stateless rules.

A **stateful** firewall keeps a connection tracking table. When it allows a new connection, it remembers it, and the reply packets are allowed back automatically. Linux does this with `conntrack`, and AWS security groups work the same way.

![How a stateful firewall decides, top to bottom. A packet arrives at the firewall. First check: is it a known connection in the state table? If yes, allow it, because reply traffic passes. If no, check whether it matches an allow rule on port, protocol and source. If yes, allow it and remember it by adding it to the state table. If no, drop it, because default deny wins. The drop node is black.](../images/security-devsecops-firewalls/1796026494702-765922018.png)

*Known connections pass straight through. New ones must match an allow rule or they are dropped.*

| Firewall | Stateful? | Rule types | Where it applies |
|---|---|---|---|
| AWS security group | Yes | Allow only | Each network interface, so each instance, task or pod ENI |
| AWS network ACL | No | Allow and deny, numbered, lowest number first | Whole subnet |
| Azure network security group | Yes | Allow and deny, priority 100 to 4096 | Subnet or network interface |
| GCP VPC firewall rules | Yes | Allow and deny, priority 0 to 65535 | VPC network, targeted by tags or service accounts |
| Linux nftables or iptables | Yes when you use conntrack rules | Accept, drop, reject | One host |
| AWS WAF | Works on HTTP requests | Managed and custom rule groups | CloudFront, ALB, API Gateway and similar |

---

## 3. Layers of Filtering From Edge to Host

A real setup does not rely on one firewall. Each layer catches a different kind of mistake, which is defense in depth applied to the network. Here is the path a student's request takes after Viraj's rebuild.

![Request path in two rows. First row, left to right: a student browser sends HTTPS on port 443, it reaches an ALB with AWS WAF that blocks bad HTTP requests, then the network ACL, a stateless subnet filter, highlighted in yellow. Second row: the security group, stateful and allowing traffic only from the ALB, then the host firewall, ufw or nftables, both yellow, and finally the app on port 8080 where the request is served, shown in black.](../images/security-devsecops-firewalls/1796026493866-478452160.png)

*Every layer only lets through what the next one expects.*

- **Web application firewall (WAF):** looks inside HTTP requests and blocks things like SQL injection patterns or floods from one IP. It works at layer 7.
- **Network ACL:** a coarse, stateless filter for a whole subnet. Good for blocking a bad IP range fast.
- **Security group:** the main firewall for each instance. Stateful, allow only, and it can reference other security groups.
- **Host firewall:** rules on the server itself. If someone misconfigures the cloud layer, this one still holds.

---

## 4. Find What Is Exposed Before Writing Rules

Start by asking two questions: what is listening on the server, and what can the internet actually reach? On an Ubuntu 22.04 app server, `ss` answers the first one. Your output will differ.

```bash
sudo ss -tlnp
```

*`-t` TCP, `-l` listening sockets only, `-n` numeric ports, `-p` show the process.*

```plaintext
State  Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
LISTEN 0      4096   127.0.0.53%lo:53        0.0.0.0:*     users:(("systemd-resolve",pid=512,fd=14))
LISTEN 0      128          0.0.0.0:22        0.0.0.0:*     users:(("sshd",pid=901,fd=3))
LISTEN 0      511          0.0.0.0:6379      0.0.0.0:*     users:(("redis-server",pid=1204,fd=6))
LISTEN 0      100                *:8080            *:*     users:(("java",pid=1388,fd=41))
```

`0.0.0.0:6379` means Redis listens on every interface. That alone is not a breach, but it means the firewall is the only thing protecting it. From a laptop outside AWS, `nmap` answers the second question. Only scan servers you own or have written permission to test.

```bash
nmap -Pn -p 22,80,443,6379,27017 203.0.113.25
```

```plaintext
Starting Nmap 7.95 ( https://nmap.org ) at 2026-11-30 10:12 IST
Nmap scan report for 203.0.113.25
Host is up (0.021s latency).

PORT      STATE    SERVICE
22/tcp    filtered ssh
80/tcp    open     http
443/tcp   open     https
6379/tcp  open     redis
27017/tcp filtered mongod

Nmap done: 1 IP address (1 host up) scanned in 2.41 seconds
```

**open** means a service answered. **filtered** means a firewall dropped the probe, which is what you want for every port except 80 and 443 on a public web server.

---

## 5. Host Firewalls: ufw and nftables

On Linux, the kernel's packet filter is **netfilter**. You talk to it through `nftables` (the modern tool), `iptables` (older, now often a compatibility layer over nftables), or friendly front ends: `ufw` on Ubuntu and `firewalld` on RHEL, Rocky and Fedora. Pick one front end per server, because two tools writing rules at once is a recipe for confusion.

#### ufw on Ubuntu

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 10.20.0.0/16 to any port 22 proto tcp
sudo ufw allow from 10.20.1.0/24 to any port 8080 proto tcp
sudo ufw enable
sudo ufw status verbose
```

*Default deny inbound, SSH only from inside the VPC, the app port only from the load balancer subnet. Add the SSH rule before `ufw enable` or you can lock yourself out.*

```plaintext
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), deny (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW IN    10.20.0.0/16
8080/tcp                   ALLOW IN    10.20.1.0/24
```

#### nftables directly

When you want one readable file that version control can track, write `/etc/nftables.conf` yourself. This is the same policy as above.

```plaintext
flush ruleset

table inet filter {
  chain input {
    type filter hook input priority filter; policy drop;
    ct state established,related accept
    ct state invalid drop
    iif "lo" accept
    ip protocol icmp accept
    meta l4proto ipv6-icmp accept
    tcp dport 22 ip saddr 10.20.0.0/16 accept
    tcp dport 8080 ip saddr 10.20.1.0/24 accept
    limit rate 5/minute log prefix "nft-drop: "
  }

  chain forward {
    type filter hook forward priority filter; policy drop;
  }

  chain output {
    type filter hook output priority filter; policy accept;
  }
}
```

*`policy drop` is default deny. `ct state established,related accept` is what makes it stateful. The last line logs a few dropped packets per minute so you can see what is being blocked.*

```bash
sudo nft -c -f /etc/nftables.conf
sudo systemctl enable --now nftables
sudo nft list ruleset | head -5
```

*`-c` checks the file without applying it. Always run it first on a remote server.*

---

## 6. Cloud Firewalls as Code

Clicking rules into the AWS console is how Viraj's company ended up with a forgotten debug rule. Viraj moved every security group into Terraform so each change goes through a pull request. The key trick is to allow traffic from *another security group* instead of from an IP range.

```hcl
resource "aws_security_group" "alb" {
  name        = "shop-alb-sg"
  description = "Public load balancer"
  vpc_id      = var.vpc_id
}

resource "aws_security_group" "app" {
  name        = "shop-app-sg"
  description = "App servers, reachable only from the ALB"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 8080
  to_port                      = 8080
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_out" {
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
```

*Only the load balancer is public. The app accepts port 8080 only from members of the ALB security group, whatever their IPs are. `ip_protocol = "-1"` means all protocols.*

The separate `aws_vpc_security_group_ingress_rule` and `egress_rule` resources are the style the AWS provider recommends today, because each rule gets its own ID and can be changed without rewriting the whole group. Note that AWS adds an allow all egress rule to new groups by default, but Terraform removes it unless you declare one, which is why both groups list their egress rules explicitly. Without `alb_to_app`, the load balancer could not even open a connection to its targets.

---

## 7. Viraj's Fix, Step by Step

Here is how the cleanup went. It took two working days for 31 security groups and 14 servers.

1. **Close the hole first:** delete the 6379 rule from `cache-debug` and rotate the Redis password, because it may have leaked.
2. **Audit every group:** run a script that lists groups open to `0.0.0.0/0` on risky ports.
3. **Import into Terraform:** bring every security group under code and review each rule with its owner.
4. **Replace IP ranges with group references:** app from ALB, cache from app, database from app.
5. **Add host firewalls:** ufw on every Ubuntu server with default deny, rolled out with Ansible.
6. **Remove public SSH:** move admin access to AWS Systems Manager Session Manager, so port 22 is closed everywhere.
7. **Audit every week:** run the same script in CI and alert on any output.

```bash
#!/usr/bin/env bash
set -euo pipefail

REGION="${1:-ap-south-1}"
RISKY_PORTS=(22 3306 5432 6379 9200 27017)

for port in "${RISKY_PORTS[@]}"; do
  aws ec2 describe-security-groups \
    --region "$REGION" \
    --filters "Name=ip-permission.cidr,Values=0.0.0.0/0" "Name=ip-permission.from-port,Values=${port}" \
    --query "SecurityGroups[].[GroupId,GroupName]" \
    --output text | while read -r id name; do
      echo "OPEN TO WORLD port=${port} sg=${id} name=${name}"
    done
done
```

*audit-open-sgs.sh. It needs read only EC2 permissions. It matches rules whose start port is one of the risky ports, so also review any rule that opens all ports.*

The first run on the old account printed this. After the fix it prints nothing, and empty output is the goal.

```plaintext
OPEN TO WORLD port=22 sg=sg-0a1b2c3d4e5f60718 name=bastion-old
OPEN TO WORLD port=22 sg=sg-07c1d2e3f4a5b6c7d name=jenkins
OPEN TO WORLD port=6379 sg=sg-0f9e8d7c6b5a40312 name=cache-debug
OPEN TO WORLD port=9200 sg=sg-0d4c3b2a190817263 name=search-dev
OPEN TO WORLD port=27017 sg=sg-0b8a7f6e5d4c3b2a1 name=mongo-reports
```

> 💡 **Why layers saved Viraj later**
> 
> Two months after the rebuild, a new developer again added a 0.0.0.0/0 rule on port 6379 in a pull request. Review caught it, but even if it had slipped through, the ufw rule on the cache server only accepted 6379 from the app subnet. One mistake no longer equals one outage.

---

## 8. Common Myths

**✅ Pros**

- Reality: a security group is a firewall, and it needs the same default deny thinking as any other.
- Reality: a password on Redis or MongoDB is a second lock, not a reason to leave the door facing the internet.
- Reality: egress rules matter, because stolen data and malware callbacks travel outbound.
- Reality: a host firewall still helps in the cloud when someone misconfigures the outer layer.

**❌ Cons**

- Myth: the cloud provider handles firewalls, so there is nothing to configure.
- Myth: a database with a password can safely be open to the internet.
- Myth: only inbound traffic is worth filtering.
- Myth: once you have security groups, host firewalls are pointless.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Opening a port to 0.0.0.0/0 "just for a test" | Scanners find it within hours and nobody closes it | Allow only your own IP with a /32 and set a reminder, or use Session Manager |
| Running ufw enable before allowing SSH | You lock yourself out of a remote server | Add the SSH rule first, or keep a console session open |
| Forgetting return traffic in a network ACL | Requests go in but replies are dropped, so connections hang | Allow the ephemeral port range for replies in stateless rules |
| Using IP ranges between tiers | Rules break when instances scale or change IPs | Reference security groups instead |
| Editing rules in the console | No review, no history, forgotten rules pile up | Manage rules in Terraform through pull requests |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Stateful vs stateless firewall? | Connection tracking, return traffic, security group vs network ACL as examples |
| Security group vs network ACL? | Instance level vs subnet level, allow only vs allow and deny, rule order, stateful vs stateless |
| How would you let app servers reach a database? | Database group allows the port only from the app security group, no public IPs |
| A connection times out. How do you check the firewall? | ss on the server, nmap or nc from the source, then each layer: NACL, security group, host firewall |
| What is a WAF and when do you need one? | Layer 7 filtering of HTTP requests in front of public web apps, not a replacement for network rules |

#### A weak answer and a strong one

> A firewall blocks hackers. In AWS we use security groups for that.

> A firewall applies allow rules on source, port and protocol and drops everything else by default. In AWS I use security groups as the main stateful layer and reference groups between tiers, so the database only accepts 5432 from the app group. Network ACLs are stateless subnet filters, so I keep them simple. We once had Redis open to the internet; I fixed it with Terraform managed rules, ufw on the hosts and a weekly audit script.

The strong answer explains how a firewall decides, names the right AWS pieces, and ends with a real fix the candidate can be questioned on.

---

## 11. Try This Today

This takes about 30 minutes on a free tier Ubuntu EC2 instance or a local Multipass VM.

- **Look:** run `sudo ss -tlnp` and list every listening port and its process.
- **Lock down:** set ufw to default deny, allow SSH only from your own IP, then `sudo ufw enable` and `sudo ufw status verbose`.
- **Test:** install nginx, then from your laptop run `nmap -Pn -p 22,80 <server-ip>` before and after `sudo ufw allow 80/tcp`.
- **Cloud side:** in the EC2 console, remove the SSH rule from the instance security group and watch nmap change from open to filtered.
- **Clean up:** terminate the instance so it does not keep running.

---

## 12. Key Takeaways

- A firewall is an allow list on source, destination, port and protocol, with default deny behind it.
- Stateful firewalls remember connections; stateless ones need explicit rules for return traffic.
- In AWS, security groups are stateful and per interface, and network ACLs are stateless and per subnet.
- Use layers: WAF at the edge, security groups per tier, and a host firewall on the server.
- Keep rules in code, reference security groups between tiers, and audit for 0.0.0.0/0 every week.
- Next up is **Network Segmentation**, which shows how to split a network into zones so one compromised server cannot reach everything else.
