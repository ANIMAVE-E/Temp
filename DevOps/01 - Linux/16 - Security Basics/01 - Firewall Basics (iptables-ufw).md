# Firewall Basics (iptables/ufw)

*Linux › Security Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-firewall-basics-iptablesufw

Avni had moved from backend work to DevOps at a healthtech startup in Bengaluru that sent appointment reminders for about 300 clinics. The setup was small: two app servers and one data server, each a ₹1,800 a month cloud VPS. Redis ran in Docker on the data server as the reminder queue, published with `-p 6379:6379` so the app servers could reach it. Nobody had set a password, because "it is only for our servers".

One Monday at 7:40 AM the queue was empty. Around 14,000 reminders for the day had vanished, and a few strange keys holding cron like text had appeared in Redis. It was a well known automated attack on Redis servers left open to the internet. Avni spent the morning rebuilding the queue from the database, and reminders went out three hours late. Then the CTO asked a simple question: why could anyone on the internet talk to our Redis at all?

![Map of this topic. A black header node labelled Firewall Basics, iptables and ufw, points to a dashed box with six parts in two rows. netfilter, the kernel firewall. Chains and rules, first match wins. iptables, read, write and save. ufw, the friendly front end. The Docker gotcha, ports that skip ufw. Interview questions, what they ask, shown in grey.](../images/linux-firewall-basics-iptablesufw/1796022829123-833288917.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Linux Firewall Actually Is

> 💡 **In one line**
> 
> A Linux firewall is a set of rules inside the kernel's netfilter framework that looks at every network packet and decides to accept it, drop it or change it, and tools like iptables, nftables and ufw are simply ways to write those rules.

The real firewall lives in the kernel and is called **netfilter**. You never talk to it directly. You use a front end that turns your commands into kernel rules. Which one you meet depends on the distribution.

| Tool | What it is | Where you meet it |
|---|---|---|
| iptables | The classic rule tool, now usually running on the nftables backend | Everywhere, and in most tutorials and scripts |
| nftables (nft) | The modern framework and command that replaces iptables | Debian, RHEL 9 and newer under the hood |
| ufw | Uncomplicated Firewall, a simple front end that writes iptables rules | Ubuntu, installed but inactive by default |
| firewalld | Zone based front end, managed with firewall-cmd | RHEL, Rocky, AlmaLinux, Fedora |

```bash
sudo iptables -V
sudo ufw status
```

*Check which backend iptables uses, and whether ufw is on. Output from a fresh Ubuntu 24.04 server; your versions may differ.*

```plaintext
iptables v1.8.10 (nf_tables)
Status: inactive
```

`(nf_tables)` means the familiar iptables syntax is being translated into nftables rules. Your commands still work the same way.

---

## 2. How a Packet Travels Through netfilter

netfilter organises rules into **tables** and **chains**. The `filter` table decides accept or drop, and the `nat` table rewrites addresses. Chains are checkpoints a packet passes on its way through the host.

![Path of an incoming packet. A packet arrives on eth0 and passes PREROUTING, where Docker's DNAT rewrite happens. Then a yellow routing decision asks whether the packet is for this host. If yes, it goes to the yellow INPUT chain, where ufw host rules live, and then to a local process such as sshd or nginx, shown in black. If not, it goes to the FORWARD chain for routed and container traffic, then to POSTROUTING and out to the container, shown in black.](../images/linux-firewall-basics-iptablesufw/1796022829885-869046764.png)

*Traffic for the host goes through INPUT. Traffic for containers goes through FORWARD.*

- **INPUT:** packets addressed to this machine, such as SSH to sshd or HTTP to nginx.
- **OUTPUT:** packets created by this machine going out.
- **FORWARD:** packets passing through to somewhere else, including Docker containers on a bridge network.
- **Policy:** the default action when no rule in a chain matches, usually ACCEPT or DROP.

Inside a chain, rules are checked from top to bottom. The **first rule that matches decides**, and the rest are skipped. If nothing matches, the chain's policy applies.

![Rule order in the INPUT chain, in two rows. First row: a new packet enters INPUT, shown in black, then rule 1, loopback traffic is accepted, then rule 2, established connections are accepted. Second row: rule 3, port 22 from the office, then rule 4, ports 80 and 443, then a yellow node, policy DROP, when nothing matched.](../images/linux-firewall-basics-iptablesufw/1796022830710-161000625.png)

*Rules are checked in order. The first match wins, and the policy catches everything else.*

---

## 3. iptables: Reading and Writing Rules

#### See what is there

```bash
sudo iptables -S INPUT
sudo iptables -L INPUT -n -v --line-numbers
```

*`-S` prints rules in the same syntax you would type. `-L -n -v --line-numbers` lists them with packet counters and numbers, and `-n` skips slow DNS lookups.*

#### A minimal secure INPUT chain

```bash
sudo iptables -A INPUT -i lo -j ACCEPT
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 22 -s 203.0.113.10 -j ACCEPT
sudo iptables -A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 6379 -s 10.0.1.0/24 -j ACCEPT
sudo iptables -P INPUT DROP
```

*Order matters. SSH is allowed before the policy changes to DROP, so you do not lock yourself out.*

- **-A INPUT:** append a rule at the end of the chain. `-I INPUT 1` inserts at the top instead.
- **-i lo:** traffic on the loopback interface, which local programs rely on.
- **--ctstate ESTABLISHED,RELATED:** replies to connections already allowed, so outgoing requests get their answers back.
- **-s 203.0.113.10:** only this source address. Here, the office IP.
- **-j ACCEPT:** the target: what to do on a match. DROP discards silently, REJECT sends an error back.
- **-P INPUT DROP:** set the chain policy for anything not matched above.

```bash
sudo iptables -S INPUT
```

```plaintext
-P INPUT DROP
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -s 203.0.113.10/32 -p tcp -m tcp --dport 22 -j ACCEPT
-A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
-A INPUT -s 10.0.1.0/24 -p tcp -m tcp --dport 6379 -j ACCEPT
```

#### Make it survive a reboot

iptables rules live in kernel memory and disappear on reboot. On Ubuntu and Debian, the `iptables-persistent` package saves and reloads them.

```bash
sudo apt install iptables-persistent
sudo netfilter-persistent save
```

*Rules are written to `/etc/iptables/rules.v4` and `/etc/iptables/rules.v6` and restored at boot.*

---

## 4. ufw: The Friendly Front End

Most Ubuntu servers do not need hand written iptables. ufw gives you short, readable commands and writes the iptables rules for you. The example below assumes Redis installed directly on the host, not in Docker.

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 203.0.113.10 to any port 22 proto tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow from 10.0.1.0/24 to any port 6379 proto tcp
sudo ufw enable
```

*`ufw enable` warns that it may disrupt SSH connections. Make sure your SSH rule is in place before you answer y.*

```bash
sudo ufw status verbose
```

```plaintext
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), deny (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW IN    203.0.113.10
80/tcp                     ALLOW IN    Anywhere
443/tcp                    ALLOW IN    Anywhere
6379/tcp                   ALLOW IN    10.0.1.0/24
80/tcp (v6)                ALLOW IN    Anywhere (v6)
443/tcp (v6)               ALLOW IN    Anywhere (v6)
```

| Command | What it does |
|---|---|
| ufw status numbered | Lists rules with numbers for deleting |
| ufw delete 3 | Removes rule number 3 |
| ufw allow OpenSSH | Uses the app profile installed by openssh-server |
| ufw limit 22/tcp | Blocks an IP that opens 6 or more connections in 30 seconds |
| ufw deny from 198.51.100.77 | Blocks one address completely |
| ufw logging on | Writes blocked packets to /var/log/ufw.log |

```plaintext
2026-11-29T11:42:07.512304+05:30 data-1 kernel: [UFW BLOCK] IN=eth0 OUT= MAC=02:4f:1a:9c:33:10:02:11:6b:8e:a2:01:08:00 SRC=198.51.100.77 DST=10.0.1.15 LEN=44 TOS=0x00 PREC=0x00 TTL=242 ID=54321 PROTO=TCP SPT=48211 DPT=22 WINDOW=1024 RES=0x00 SYN URGP=0
```

*A blocked SSH attempt from the internet in /var/log/ufw.log. DPT is the port the attacker tried.*

> **Note**
> 
> Before enabling a firewall over SSH, give yourself an escape hatch. `echo "ufw disable" | sudo at now + 5 minutes` turns it off automatically if you get locked out. Remove the job with `atrm` once you confirm you can still log in. Cloud providers also offer a serial or browser console as a last resort.

---

## 5. The Docker Gotcha and the Cloud Layer

Here is the trap Avni fell into a second time. After the attack, Avni enabled ufw with no rule for 6379 and felt safe. A scan from home still showed port 6379 open.

> 💡 **Why ufw did not help**
> 
> When Docker publishes a port with `-p 6379:6379`, it adds its own rules in the nat table and the FORWARD chain. Traffic to the container is rewritten in PREROUTING and never passes through the INPUT chain, where ufw's rules live. So ufw shows the port as blocked while the internet can still reach it.

The fixes, from simplest to most flexible:

- **Publish on a private address only:** `-p 10.0.1.15:6379:6379` or `-p 127.0.0.1:6379:6379` so the port never listens on the public interface.
- **Do not publish at all:** put app and Redis on the same Docker network and connect by container name.
- **Use the DOCKER-USER chain:** Docker leaves this chain for your own rules, and it is checked before Docker's rules.

```bash
sudo ss -tlnp | grep 6379
```

*Always check what is actually listening. `0.0.0.0` means every interface, public included.*

```plaintext
LISTEN 0      4096         0.0.0.0:6379      0.0.0.0:*    users:(("docker-proxy",pid=2214,fd=7))
```

A host firewall is also only one layer. In the cloud, a network firewall sits in front of the server before packets even arrive.

| Layer | Examples | Good for |
|---|---|---|
| Cloud network firewall | AWS security groups and NACLs, Azure Network Security Groups, GCP VPC firewall rules | Blocking traffic before it reaches the server |
| Host firewall | ufw, firewalld, iptables, nftables | Rules that travel with the server, and protection inside the network |
| Service binding | Listen on 127.0.0.1 or a private IP | Nothing to block if the port is not public |
| Service authentication | Redis requirepass or ACL users, database passwords | Safety when another layer fails |

---

## 6. Avni's Data Server, Replayed Properly

Here is how Avni locked the data server down in about 30 minutes, without losing SSH access.

1. **List what listens:** `sudo ss -tlnp` shows Redis on `0.0.0.0:6379` through docker-proxy.
2. **Rebind Redis:** recreate the container with `-p 10.0.1.15:6379:6379` on the private network and set a strong password.
3. **Set an escape hatch:** schedule `ufw disable` with `at` for 5 minutes later.
4. **Apply the firewall:** run the script below for SSH from the office and web traffic. Redis needs no ufw rule, because Docker traffic skips INPUT anyway; the private binding, the password and the cloud firewall protect it.
5. **Test from outside:** a scan from a home connection now shows 6379 closed, while the app servers still connect.
6. **Add the cloud layer:** the provider firewall now allows only 22 from the office and 80 and 443 from anywhere.

```bash
#!/usr/bin/env bash
set -euo pipefail

OFFICE_IP="203.0.113.10"

ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow from "$OFFICE_IP" to any port 22 proto tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw logging on
ufw --force enable
ufw status verbose
```

*firewall.sh: run with sudo. `--force` skips the prompts so the same script works on every server.*

```bash
docker run -d --name redis --restart unless-stopped \
  -p 10.0.1.15:6379:6379 \
  redis:7.4 redis-server --requirepass "$REDIS_PASSWORD"
```

*Redis now listens only on the private address and asks for a password.*

Six months later the ufw log shows thousands of blocked probes a day on ports 22 and 6379, and not one has reached Redis. The reminders go out on time, and the same script now runs on every new server the team creates.

---

## 7. Common Myths

**✅ Pros**

- Reality: Docker published ports skip ufw's INPUT rules unless you bind or filter them properly.
- Reality: a cloud security group and a host firewall are two layers, and good setups use both.
- Reality: iptables rules vanish on reboot unless you save them with a tool like netfilter-persistent.
- Reality: internal services still need a password, because one open rule is enough for an attacker.

**❌ Cons**

- Myth: once ufw is active, every port it does not allow is closed.
- Myth: the cloud firewall is enough, so the host firewall is a waste of time.
- Myth: rules typed with iptables are permanent.
- Myth: a service behind a firewall does not need authentication.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Setting policy DROP before allowing SSH | You lock yourself out of the server | Allow SSH first, and keep an at job as an escape hatch |
| Forgetting the ESTABLISHED rule | Outgoing requests never get their replies | Allow ESTABLISHED,RELATED near the top |
| Publishing Docker ports on 0.0.0.0 | The port is open to the internet despite ufw | Bind to 127.0.0.1 or a private IP |
| Appending an ACCEPT after a broad DROP | The new rule never matches | Use -I to insert it above, or reorder |
| Opening ports to 0.0.0.0/0 for convenience | Databases and admin panels get scanned within minutes | Allow only the source IPs or subnets that need them |

---

## 9. Interview Questions on This Topic

Firewall questions appear in Linux, cloud and security rounds, often mixed with a Docker or AWS scenario.

| Question | What a strong answer includes |
|---|---|
| What is the difference between iptables and ufw? | netfilter in the kernel, iptables writes rules, ufw is a simpler front end |
| Explain INPUT, OUTPUT and FORWARD. | Traffic to the host, from the host and through the host |
| DROP versus REJECT? | DROP is silent, REJECT sends an error back to the sender |
| Why can a Docker port be open with ufw active? | Docker rules in nat and FORWARD bypass INPUT; bind to a private IP or use DOCKER-USER |
| Security group versus host firewall? | Cloud layer before the server, host layer on it; use both |

#### A weak answer and a strong one

> I use ufw to block ports. I enable it and allow what I need.

> Linux filtering happens in netfilter. iptables and nft write the rules, and ufw is a simpler front end on Ubuntu. Rules sit in chains like INPUT and FORWARD and the first match wins, with a default policy for the rest. I start from deny incoming, allow SSH only from known IPs, and add cloud security groups on top. One catch I learned the hard way: Docker published ports bypass ufw, so I bind them to private IPs.

The strong answer explains the layers, rule order, a safe default and a real gotcha from experience.

---

## 10. Try This Today

Use a free lab: a Multipass VM on a Mac, a VirtualBox VM, or a free tier Ubuntu instance you can reach through the cloud console if SSH breaks.

- **Start a test service:** run `python3 -m http.server 8080` and open it from your laptop or the host.
- **Turn on ufw:** allow SSH with `sudo ufw allow OpenSSH`, then `sudo ufw enable`. Port 8080 should now time out from outside.
- **Allow it:** `sudo ufw allow 8080/tcp`, test again, then `sudo ufw status numbered` and delete that rule.
- **Look underneath:** run `sudo iptables -S | grep ufw | head` to see the rules ufw generated.
- **Try the Docker gotcha:** if Docker is installed, run `docker run -d -p 8081:80 nginx` and confirm port 8081 is reachable even with no ufw rule. Then rerun it with `-p 127.0.0.1:8081:80`.

---

## 11. Key Takeaways

- netfilter is the firewall inside the kernel; iptables, nftables, ufw and firewalld are ways to write its rules.
- Rules live in chains like INPUT and FORWARD, the first match wins, and the policy handles the rest.
- Start with deny incoming, allow SSH from known IPs, then open only the ports you serve.
- Docker published ports bypass ufw, so bind them to private IPs or use DOCKER-USER.
- Use cloud firewalls, host firewalls, private bindings and passwords together.
- Next up is **SSH Key-Based Auth**, which secures the one port you leave open by replacing passwords with keys.
