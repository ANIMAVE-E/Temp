# Firewall Rules

*Google Cloud › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-firewall-rules

Reyansh joined an edtech company in Hyderabad as its first DevOps engineer. The platform ran live classes for about 3 lakh students on 30 Compute Engine VMs, all in the `default` network that Google Cloud creates with every new project. Over two years, developers had added firewall rules whenever something did not connect. Nobody removed any of them.

One rule, `allow-all-temp`, opened every TCP port to `0.0.0.0/0`. A developer had added it during a late night debugging session and forgotten it. Fourteen hours later an internet scanner found Redis listening on port 6379 with no password. By morning 12 VMs were mining cryptocurrency at 100% CPU, the live class servers were lagging, and the month's bill was heading ₹1.8 lakh over budget. Reyansh shut the rule down in two minutes. Fixing the whole design properly took a week, and it started with understanding how Google Cloud firewall rules really work.

![Map of this topic. At the top is Firewall Rules. Below it are six parts: what they are, stateful and enforced at every VM. Parts of a rule, direction, priority and action. How rules are judged, priority and implied rules. Tags versus service accounts, choosing targets. Debugging rules, logs and insights. And interview questions, what they really ask.](../images/gcp-firewall-rules/1796026941874-491631457.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Firewall Rules Actually Are

> 💡 **In one line**
> 
> VPC firewall rules are stateful allow or deny rules defined once for a whole VPC network and enforced by Google Cloud at the network interface of every VM, deciding which connections may enter and leave each instance.

There is no firewall appliance sitting in front of your subnet. The rules live at the VPC level, which is a global resource, and Google's network applies them right next to each VM. A rule you create in one place protects VMs in every region of that network.

Rules are **stateful**. If a rule allows a connection in one direction, the replies are allowed back automatically. You never write a second rule for return traffic.

Google now groups VPC firewall rules, network firewall policies and hierarchical firewall policies under the name **Cloud NGFW**. This lesson covers the classic VPC rules that every project starts with.

---

## 2. The Parts of a Rule

| Part | Options | Default if you leave it out |
|---|---|---|
| Direction | INGRESS (coming in) or EGRESS (going out) | INGRESS |
| Priority | 0 to 65535, lower number wins | 1000 |
| Action | ALLOW or DENY | ALLOW |
| Target | All instances, network tags, or service accounts | All instances in the network |
| Source or destination | IP ranges, source tags or source service accounts for ingress; destination ranges for egress | Required for ingress rules |
| Protocols and ports | tcp:22, udp:53, icmp, or all | All protocols |
| Enforcement | Enabled or disabled | Enabled |
| Logging | On or off, with or without metadata | Off |

Every VPC also has two **implied rules** you cannot see or delete: allow all egress and deny all ingress, both at priority 65535, the lowest. So a brand new custom VPC lets VMs talk out but lets nothing in, not even from another VM in the same network.

The `default` network is different. It ships with four extra rules at priority 65534: `default-allow-internal`, `default-allow-ssh`, `default-allow-rdp` and `default-allow-icmp`. The SSH and RDP ones allow `0.0.0.0/0`, which is why production should never live there.

---

## 3. How Google Evaluates Rules

When a packet reaches a VM, Google checks the rules that apply to that VM and direction. Here is the order for the Redis packet that hurt Reyansh's team.

![Rule evaluation in two rows. Top row: a packet arrives on tcp:6379 from the internet. First the question, is it a reply to a known flow; if so it is allowed. Otherwise, match by priority, highlighted in yellow, from 0 first to 65535 last. Bottom row: on a same priority tie, deny beats allow. If nothing matched, the implied deny ingress rule drops it, shown in black.](../images/gcp-firewall-rules/1796026942626-118262636.png)

*The first matching rule by priority wins. At a tie, deny wins.*

- **Highest priority match wins:** the matching rule with the lowest number decides. Later rules are not checked.
- **Deny wins ties:** an allow and a deny with the same priority means deny.
- **Always allowed:** some traffic is never blocked by VPC rules, such as a VM talking to the metadata server at 169.254.169.254.
- **Higher levels first:** hierarchical firewall policies at organisation and folder level are checked before VPC rules. That is the next topic.

---

## 4. Writing Real Rules with gcloud

Reyansh moved the platform to a new custom mode VPC called `learnly-vpc` and started from nothing. First, external load balancer health checks, which come from two Google ranges.

```bash
gcloud compute firewall-rules create allow-lb-health-checks \
  --network=learnly-vpc \
  --direction=INGRESS \
  --action=ALLOW \
  --rules=tcp:8080 \
  --source-ranges=35.191.0.0/16,130.211.0.0/22 \
  --target-service-accounts=web-sa@learnly-prod.iam.gserviceaccount.com
```

*Without this rule, the load balancer marks every backend unhealthy and users see 502 errors.*

Next, SSH only through Identity Aware Proxy. IAP TCP forwarding connects from `35.235.240.0/20`, so no VM needs port 22 open to the internet.

```bash
gcloud compute firewall-rules create allow-iap-ssh \
  --network=learnly-vpc \
  --direction=INGRESS \
  --action=ALLOW \
  --rules=tcp:22 \
  --source-ranges=35.235.240.0/20 \
  --enable-logging
```

Then the hardening step that would have stopped the miner phoning home: deny all egress at a low priority, and allow only what the app needs above it.

```bash
gcloud compute firewall-rules create deny-all-egress \
  --network=learnly-vpc \
  --direction=EGRESS \
  --priority=65000 \
  --action=DENY \
  --rules=all \
  --destination-ranges=0.0.0.0/0 \
  --enable-logging

gcloud compute firewall-rules create allow-egress-https \
  --network=learnly-vpc \
  --direction=EGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=tcp:443 \
  --destination-ranges=0.0.0.0/0

gcloud compute firewall-rules create allow-egress-internal \
  --network=learnly-vpc \
  --direction=EGRESS \
  --priority=1000 \
  --action=ALLOW \
  --rules=all \
  --destination-ranges=10.20.0.0/16
```

*HTTPS out and internal traffic are allowed at 1000. Everything else, like a mining pool on port 3333, hits the deny at 65000.*

> **Note**
> 
> Test egress lockdown in staging first. Apps often call things you forgot, such as NTP, a package mirror on port 80 or an SMTP relay, and they fail quietly.

---

## 5. Targets: Network Tags vs Service Accounts

A rule can target VMs by network tag (a label like `web`) or by the service account the VM runs as. They look similar but are not equally safe.

|  | Network tags | Service accounts |
|---|---|---|
| Who can change it | Anyone who can edit the instance | Needs permission to use that service account |
| Change on a running VM | Yes, instantly | Only by stopping the VM |
| Good for | Quick grouping in dev and test | Production security boundaries |
| Mixing in one rule | Cannot mix with service account targets or sources | Cannot mix with tag targets or sources |

Reyansh gave each tier its own service account and wrote rules between them. The database accepts Postgres only from the API tier, wherever those VMs run.

![Tier to tier rules in two rows. Top row: the load balancer, whose health checks come from 35.191.0.0/16 and 130.211.0.0/22, reaches web VMs running as web-sa on tcp:8080, which reach API VMs running as api-sa on tcp:9000. Bottom row: the database VM running as db-sa accepts tcp:5432 only from api-sa, and everything else is dropped by the implied deny ingress rule, shown in black. The three tiers with rules are highlighted in yellow.](../images/gcp-firewall-rules/1796026943456-628815265.png)

*Each tier trusts only the tier in front of it. Nothing else gets in.*

```hcl
resource "google_compute_firewall" "db_from_api" {
  name      = "allow-db-from-api"
  network   = google_compute_network.learnly.id
  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "tcp"
    ports    = ["5432"]
  }

  source_service_accounts = ["api-sa@learnly-prod.iam.gserviceaccount.com"]
  target_service_accounts = ["db-sa@learnly-prod.iam.gserviceaccount.com"]

  log_config {
    metadata = "INCLUDE_ALL_METADATA"
  }
}
```

*The same rule in Terraform. Every firewall change now goes through a pull request.*

> 💡 **Least privilege, in practice**
> 
> Start from deny everything, then add one rule per real flow: who talks to whom, on which port. If you cannot name the flow a rule exists for, it probably should not exist. That single habit would have stopped allow-all-temp from ever being created.

---

## 6. Seeing and Debugging Rules

```bash
gcloud compute firewall-rules list --filter="network:learnly-vpc"
```

On Reyansh's new network the output looks like this; your rules will differ.

```plaintext
NAME                    NETWORK      DIRECTION  PRIORITY  ALLOW     DENY  DISABLED
allow-db-from-api       learnly-vpc  INGRESS    1000      tcp:5432        False
allow-egress-https      learnly-vpc  EGRESS     1000      tcp:443         False
allow-egress-internal   learnly-vpc  EGRESS     1000      all             False
allow-iap-ssh           learnly-vpc  INGRESS    1000      tcp:22          False
allow-lb-health-checks  learnly-vpc  INGRESS    1000      tcp:8080        False
deny-all-egress         learnly-vpc  EGRESS     65000           all   False
```

With logging on, every connection a rule allows or denies becomes a log entry. This shows what the egress deny is blocking.

```bash
gcloud logging read \
  'logName:"compute.googleapis.com%2Ffirewall" AND jsonPayload.rule_details.reference:"firewall:deny-all-egress"' \
  --limit=3 \
  --format="table(timestamp,jsonPayload.connection.src_ip,jsonPayload.connection.dest_ip,jsonPayload.connection.dest_port,jsonPayload.disposition)"
```

```plaintext
TIMESTAMP                       SRC_IP       DEST_IP         DEST_PORT  DISPOSITION
2026-11-27T09:14:02.381Z        10.20.1.14   91.189.91.81    80         DENIED
2026-11-27T09:13:47.902Z        10.20.1.14   91.189.91.81    80         DENIED
2026-11-27T09:12:55.117Z        10.20.2.7    162.159.200.1   123        DENIED
```

Two real finds in three lines: package updates over port 80 and NTP on port 123 needed their own allow rules. For deeper checks, **Firewall Insights** in Network Intelligence Center points out shadowed and unused rules, and **Connectivity Tests** tells you which rule would block a given path before you change anything.

---

## 7. Reyansh's Network, Fixed Properly

1. **Stop the bleeding:** disable `allow-all-temp` with `gcloud compute firewall-rules update allow-all-temp --disabled`, then delete it.
2. **Rebuild in a custom VPC:** no default rules, implied deny ingress from day one.
3. **One service account per tier:** web, API and database rules target service accounts, not tags.
4. **Close SSH to the world:** SSH only from the IAP range, with logging on.
5. **Lock egress:** deny all at 65000, allow HTTPS, internal, NTP and the package mirror at 1000.
6. **Put rules in Terraform:** every change reviewed in a pull request, so no rule appears at midnight again.

A month later the same scanners still hit the public load balancer IP every few minutes. They found only port 443 behind it. The CPU graphs stayed flat, and the bill came back down to its normal ₹3.2 lakh.

---

## 8. Common Myths

**✅ Pros**

- Reality: rules are stateful, so replies to allowed connections come back on their own.
- Reality: firewall rules belong to the VPC network and apply in every region.
- Reality: a new custom VPC denies all ingress until you add rules.
- Reality: service account targets are safer than tags for production.

**❌ Cons**

- Myth: you need a separate rule for the return traffic.
- Myth: firewall rules are per subnet or per region.
- Myth: VMs in the same VPC can always reach each other.
- Myth: network tags are a strong security boundary.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Temporary allow all rules | They stay forever and expose services | Open one port to one source, and delete it after |
| Running production in the default network | SSH and RDP are open to 0.0.0.0/0 | Use a custom VPC with your own rules |
| Forgetting health check ranges | Load balancer shows all backends unhealthy | Allow 35.191.0.0/16 and 130.211.0.0/22 |
| Deny at 0.0.0.0/0 with high priority | Internal traffic is blocked too | Give the deny a low priority and allow internal above it |
| Logging off everywhere | No evidence during an incident | Log deny rules and sensitive allow rules |

---

## 10. Interview Questions on This Topic

Firewall questions show up in almost every Google Cloud interview, often as a "why can't X reach Y" puzzle.

| Question | What a strong answer includes |
|---|---|
| Are GCP firewall rules stateful? | Yes, return traffic is allowed automatically |
| What are the implied rules? | Allow all egress and deny all ingress at priority 65535 |
| Two rules match at the same priority, one allow, one deny? | Deny wins |
| Tags or service accounts for targets? | Service accounts for production, since tags are easy to change |
| Backends unhealthy behind a load balancer. First check? | Firewall rule allowing the Google health check ranges |

#### A weak answer and a strong one

> Firewall rules allow or block ports on VMs. You open the ports you need.

> VPC firewall rules are stateful, defined per network and enforced at each VM. The lowest priority number wins, deny wins ties, and implied rules deny ingress and allow egress at 65535. I target service accounts per tier, allow SSH only from the IAP range, and lock egress with a low priority deny. After a cryptominer incident I used firewall logs to find exactly which flows to allow.

The strong answer explains how evaluation works, shows a real design and ends with evidence from a real incident.

---

## 11. Try This Today

A 20 minute lab on the free trial credit. An `e2-micro` VM in an eligible US region also fits the free tier.

- **Create:** a custom mode VPC and subnet, and a VM with `--no-address`. Try `gcloud compute ssh lab-vm --tunnel-through-iap`. It fails, because implied deny ingress blocks IAP.
- **Fix:** add the `allow-iap-ssh` rule from this lesson and connect again.
- **Break it:** add a DENY rule for tcp:22 from `35.235.240.0/20` at priority 900 and watch SSH fail. Change it to priority 1100 and watch it work.
- **Clean up:** delete the VM, rules, subnet and VPC.

---

## 12. Key Takeaways

- VPC firewall rules are stateful, belong to the whole network and are enforced at every VM.
- The lowest priority number wins, deny wins ties, and implied rules deny ingress and allow egress.
- Never run production in the default network, and never leave allow all rules behind.
- Target service accounts per tier, use IAP for SSH, and allow the load balancer health check ranges.
- Turn on logging for deny and sensitive rules, and use Firewall Insights to clean up.
- Next up is **Hierarchical Firewall Policies**, which let security teams set rules for a whole organisation or folder that every project must follow.
