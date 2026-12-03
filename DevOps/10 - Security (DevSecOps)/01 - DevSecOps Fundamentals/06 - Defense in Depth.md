# Defense in Depth

*Security (DevSecOps) › DevSecOps Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-defense-in-depth

Tara was a platform engineer at a home decor ecommerce company in Hyderabad with about 2.3 lakh registered customers. The team was proud of one thing: every request to the website went through AWS WAF. "We have a firewall," the CTO liked to say in planning meetings. Behind it, though, things were loose. A Jenkins server sat on a public IP with port 8080 open to the internet. The admin password was the company name followed by 123. Jenkins stored a long lived AWS access key for deployments, and the PostgreSQL database accepted connections from anywhere inside the VPC.

One Sunday night an automated scanner found Jenkins, guessed the password in under a minute and read the stored AWS key. From there the attacker reached the database and copied the customer table with names, phone numbers and addresses. Nobody noticed for 11 hours. The WAF had done its job perfectly, because the attacker never went through the website at all. The cleanup, forensics and customer notifications cost the company around ₹18 lakh and a lot of trust. Tara was asked to make sure one mistake could never again open the whole house.

![Map of this topic. A black header box reads Defense in Depth and points to six parts. The idea, many layers, no single wall. Network layer, only the right paths. Host layer, hardened servers. Kubernetes, default deny policies. Security at work, Tara's Jenkins breach. Interview questions, what they really ask.](../images/security-devsecops-defense-in-depth/1796024115354-267298127.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Defense in Depth Means

> 💡 **In one line**
> 
> Defense in depth is the practice of stacking several independent security controls at different layers, from the network edge to the data itself, so that when one control fails or is bypassed, the next one still stops or detects the attacker.

The term comes from military strategy, where an army sets up several lines instead of one wall, so an enemy who breaks the first line is slowed down and spotted. Security teams borrowed the idea decades ago. The US National Security Agency published guidance on it for information systems, and today it appears in almost every cloud security framework, including the AWS Well Architected security pillar, which says to apply security at all layers.

A popular way to picture it is the **Swiss cheese model**. Every control is a slice of cheese with holes in it, because every control has gaps: a misconfiguration, an unpatched bug, a phished password. An attack succeeds only when the holes in every slice line up. Add more independent slices and that becomes very unlikely.

> You do not need perfect controls. You need controls that fail for different reasons.

---

## 2. The Layers, From Edge to Data

Most teams think in five or six layers. Each layer has its own controls, its own owners and its own tools.

![Layers in two rows. Top row, left to right: a grey box, the internet, users and attackers. Then the edge layer with CloudFront and AWS WAF. Then the network layer with private subnets and security groups. The bottom row continues with the host layer with SSH keys, patches and ufw. Then the application layer with authentication and validation. Then the data layer in yellow with encryption and backups. Below it a black box reads detection across all, CloudTrail, GuardDuty and alerts.](../images/security-devsecops-defense-in-depth/1796024116130-801174350.png)

*Traffic has to pass every layer to reach the data, and detection watches all of them.*

| Layer | What it stops | Typical controls | Common tools |
|---|---|---|---|
| Identity | Stolen or guessed credentials | SSO, MFA, short lived roles, least privilege | IAM Identity Center, Okta, OIDC for CI |
| Edge | Floods and common web attacks | CDN, WAF rules, rate limits, DDoS protection | CloudFront, AWS WAF, AWS Shield, Cloudflare |
| Network | Reaching things that should be private | Private subnets, security groups, NACLs, network policies | VPC, Terraform, Kubernetes NetworkPolicy |
| Host | Taking over a server | Key only SSH, patching, host firewall, CIS benchmarks | sshd_config, ufw, unattended upgrades |
| Application | Abusing the app itself | Authentication, input validation, dependency scanning | OWASP guidance, Semgrep, Trivy, Dependabot |
| Data | Reading or destroying data | Encryption at rest and in transit, backups, masking | AWS KMS, TLS, RDS snapshots |
| Detection | Attacks going unnoticed | Audit logs, threat detection, alerting | CloudTrail, GuardDuty, Falco, SIEM |

Identity and detection are not really slices in a line. They cut across every layer. A stolen key bypasses the network, and an attacker who beats every preventive control can still be caught if someone is watching the logs.

---

## 3. Network Layer: Only the Right Paths Exist

The goal of the network layer is simple: a resource should be reachable only from the places that genuinely need it. Tara's database was reachable from the whole VPC, so any compromised machine could talk to it. The fix was a security group that allows PostgreSQL only from the application tier's security group, not from an IP range.

```hcl
variable "vpc_id" {
  type = string
}

variable "app_sg_id" {
  type = string
}

resource "aws_security_group" "db" {
  name        = "shop-db"
  description = "Postgres reachable only from the app tier"
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = var.app_sg_id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
  description                  = "Postgres from app servers only"
}
```

*Terraform with the AWS provider. The rule references the app security group, so only instances in that group can connect on port 5432.*

Security groups deny all inbound traffic by default, so this single rule is the only way in. The database also sits in a private subnet with no route from an internet gateway, which is a second, independent network control. To prove it works, test from two places:

```bash
nc -zv -w 3 10.0.21.15 5432
```

*Run once from an app server and once from any other machine, such as the Jenkins box.*

On Ubuntu with the OpenBSD netcat package, the app server prints the first line and every other machine prints the second:

```plaintext
Connection to 10.0.21.15 5432 port [tcp/postgresql] succeeded!
nc: connect to 10.0.21.15 port 5432 (tcp) timed out: Operation now in progress
```

---

## 4. Host Layer: Harden Every Server

Even inside a private network, every server should defend itself. If an attacker lands on one machine, a hardened neighbour should not be an easy next step. Two quick wins are key only SSH and a host firewall.

#### Lock down SSH

On Ubuntu 24.04 the main `/etc/ssh/sshd_config` includes every file in `/etc/ssh/sshd_config.d/` first, and for most settings the first value sshd reads wins. Putting rules in a file that sorts early keeps them from being overridden by a cloud image's own drop in file.

```plaintext
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
MaxAuthTries 3
AllowUsers deploy
```

*/etc/ssh/sshd_config.d/10-hardening.conf: no passwords, no root login, only the deploy user.*

```bash
sudo sshd -t && sudo systemctl reload ssh
```

*sshd -t tests the configuration and prints nothing when it is valid. Only then is the service reloaded, so a typo cannot lock you out.*

> **Note**
> 
> Keep your current SSH session open while you reload and test a new login from a second terminal. If the new login fails, you still have a way in to fix it.

#### Add a host firewall

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 10.0.0.0/16 to any port 22 proto tcp
sudo ufw allow 443/tcp
sudo ufw --force enable
sudo ufw status verbose
```

*SSH only from inside the VPC, HTTPS from anywhere, everything else dropped.*

On an Ubuntu 24.04 server the status looks like this:

```plaintext
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), disabled (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW IN    10.0.0.0/16
443/tcp                    ALLOW IN    Anywhere
443/tcp (v6)               ALLOW IN    Anywhere (v6)
```

Yes, this overlaps with the security group. That is the point. If someone later opens the security group by mistake, the host firewall still holds, and the reverse is also true.

---

## 5. Inside Kubernetes: Default Deny

By default every pod in a Kubernetes cluster can talk to every other pod. That is a flat network, exactly what hurt Tara. A NetworkPolicy adds a network layer inside the cluster. Note that policies only take effect when the cluster's network plugin supports them, such as Calico, Cilium or the Amazon VPC CNI with network policy turned on.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-ingress
  namespace: shop
spec:
  podSelector: {}
  policyTypes:
    - Ingress
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: postgres-from-api
  namespace: shop
spec:
  podSelector:
    matchLabels:
      app: postgres
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: shop-api
      ports:
        - protocol: TCP
          port: 5432
```

*The first policy blocks all inbound traffic to every pod in the namespace. The second opens port 5432 on the postgres pods, and only for pods labelled app: shop-api.*

The empty `podSelector: {}` selects every pod, which is what makes the first policy a default deny. From there you add narrow allow rules, one per real traffic path.

---

## 6. Application, Data and Detection Layers

Network and host controls stop attackers reaching things. The inner layers assume someone will get close anyway.

- **Application:** every endpoint checks authentication and authorisation, inputs are validated, and CI scans dependencies and images with tools like Trivy so known vulnerabilities do not ship.
- **Identity for pipelines:** CI uses OIDC to assume a short lived IAM role instead of storing access keys. GitHub Actions, GitLab CI and Jenkins with the right plugin all support this.
- **Data:** encryption at rest with AWS KMS, TLS in transit and automated backups kept in a separate account so one compromised account cannot delete them.
- **Detection:** CloudTrail records API calls, and GuardDuty flags unusual behaviour such as credentials used from an unexpected location or unusual login activity on supported Amazon RDS and Aurora databases.

None of these replaces the others. A perfectly validated app still leaks if its database is public, and a private database still leaks if the app has an injection bug.

---

## 7. Tara's Breach, Replayed With Layers

Tara mapped every step of the real attack and asked one question per step: which layer should have stopped this?

![The attack chain in two rows. Top row: find Jenkins, stopped by having no public port 8080. Guess login, stopped by SSO and MFA. Steal AWS keys, stopped by short lived roles. Bottom row: reach Postgres, stopped by allowing only the app tier. Copy customers, caught by GuardDuty, shown in yellow. Result in black: the attacker must beat every layer.](../images/security-devsecops-defense-in-depth/1796024116742-663804546.png)

*Each step of the old attack now meets its own independent control.*

1. **Edge and network:** move Jenkins into a private subnet and reach it only through the company VPN.
2. **Identity:** connect Jenkins to the company SSO with MFA and remove the shared admin password.
3. **Secrets:** delete the stored access key and let pipelines assume a short lived IAM role through OIDC.
4. **Network:** replace the VPC wide database rule with a security group rule that allows only the app tier.
5. **Host:** roll out key only SSH and ufw to every server through the base image.
6. **Detection:** turn on GuardDuty and send high severity findings to the on call channel within minutes.

> 💡 **What changed**
> 
> Tara did not make any single control perfect. Each step of the old attack now meets a different, independent control. A month later a penetration tester got a phished developer password, but SSO asked for MFA, and even the developer's laptop could not reach the database. The test report listed the finding as contained.

---

## 8. Common Myths

**✅ Pros**

- Reality: a WAF protects the website path only; attackers often come in another way.
- Reality: overlapping controls are intentional, because each fails for different reasons.
- Reality: start with the cheapest layers like SSH keys, security groups and MFA.
- Reality: detection is a layer too, because some attacks will get past prevention.

**❌ Cons**

- Myth: one strong firewall at the edge is enough.
- Myth: if two controls overlap, one of them is wasted money.
- Myth: defense in depth needs expensive enterprise products.
- Myth: if prevention is good enough, you do not need monitoring.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting everything inside the VPC | One compromised machine reaches every database | Allow traffic by security group, not by the whole VPC range |
| Exposing admin tools on public IPs | Scanners find Jenkins or dashboards within hours | Put admin tools behind a VPN or private access |
| Storing long lived cloud keys in CI | One leaked key opens the whole account | Use OIDC with short lived roles |
| Layers that share one weakness | One stolen password unlocks every layer | Make layers independent, with MFA and separate credentials |
| No alerting on the inner layers | A breach runs for hours unseen | Send GuardDuty and audit alerts to on call |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you think in systems or in single tools.

| Question | What a strong answer includes |
|---|---|
| What is defense in depth? | Independent controls at several layers so one failure is not a full breach |
| Name the layers for a cloud web app | Identity, edge, network, host, application, data, with detection across all |
| Why keep a host firewall if security groups exist? | Independent failure modes; one misconfiguration does not open the server |
| How do you apply it in Kubernetes? | Default deny NetworkPolicy, RBAC, pod security, image scanning, audit logs |
| How would you test it? | Try paths from places that should fail, run penetration tests, review alerts |

#### A weak answer and a strong one

> Defense in depth means using a lot of security tools, like a firewall and antivirus.

> Defense in depth means layering independent controls from the edge to the data so one failure is contained. After a breach where a public Jenkins server led to our database, we moved Jenkins behind the VPN, added SSO with MFA, replaced stored AWS keys with OIDC roles, limited Postgres to the app tier security group and turned on GuardDuty alerts. The key is that the layers fail for different reasons.

The strong answer explains the idea, walks through real layers and stresses independence. Counting tools is not the same as having depth.

---

## 11. Try This Today

Map and test the layers of something you run, using a free tier account or a local VM. Plan about 45 minutes.

- **Draw the path:** write every hop from the internet to your most important data: CDN, load balancer, server, database.
- **Name the controls:** for each hop, list the control that stops an attacker. Any hop with nothing is your first gap.
- **Harden one host:** on a free tier Ubuntu instance or a Multipass VM, add the SSH drop in file, run `sudo sshd -t` and enable ufw as shown above.
- **Test from the wrong place:** use `nc -zv` from a machine that should be blocked and confirm it times out.
- **Clean up:** terminate any cloud instance you launched so it does not keep running.

---

## 12. Key Takeaways

- Defense in depth stacks independent controls so one failure never exposes everything.
- Think in layers: identity, edge, network, host, application and data, with detection across all of them.
- Restrict database access by security group, harden SSH and run a host firewall even inside a private network.
- In Kubernetes, start with a default deny NetworkPolicy and add narrow allow rules.
- Layers must fail for different reasons; overlap is a feature, not waste.
- Next up is **Principle of Least Privilege**, which shows how to give every person, pipeline and service only the access it truly needs.
