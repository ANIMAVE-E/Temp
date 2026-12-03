# Cloud IDS

*Google Cloud › Security Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-ids

Agastya was the DevOps lead at a healthtech startup in Hyderabad that ran teleconsultations for about 40 partner clinics. Everything lived on Google Cloud: 26 Compute Engine VMs in `asia-south1`, a Cloud SQL database with 3.1 lakh patient records, and a handful of old Java services nobody had touched in two years. In March the monthly bill jumped by ₹1.8 lakh. The extra cost was network egress from one forgotten reporting VM.

When Agastya finally logged in to that VM, the story was ugly. An old library on it had a known remote code execution bug. Someone had exploited it nine days earlier, installed a crypto miner, and the VM had been calling a command and control server every 30 seconds ever since. The firewall rules were fine. Nothing had blocked the attack because nothing was even looking at what travelled inside the allowed traffic. Two weeks later, the biggest partner hospital sent a security questionnaire with a direct question: *do you run network intrusion detection in your production VPC?* The honest answer was no. This lesson follows Agastya as that answer becomes yes.

![Map of this topic. A black header node, Cloud IDS, points to six parts. What it is, managed threat detection. Packet Mirroring, which copies traffic to IDS. Endpoints and setup, with gcloud and Terraform. Threat logs, logging and alerts. IDS versus neighbours, NGFW, Armor and flow logs. And interview questions, what they really ask.](../images/gcp-cloud-ids/1796039753567-194811400.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud IDS Actually Is

> 💡 **In one line**
> 
> Cloud IDS is Google Cloud's managed network intrusion detection service: it receives a mirrored copy of your VPC traffic, inspects it with Palo Alto Networks threat signatures, and writes a threat log whenever it spots exploits, malware, spyware or command and control traffic.

Two words in that definition matter most. **Detection** means Cloud IDS only watches and reports. It never drops a packet, so it cannot break your application, but it also cannot stop an attack by itself. **Mirrored** means it works on a copy. Your real traffic goes to its destination as usual, and a duplicate goes to the IDS endpoint for inspection.

Firewall rules answer the question *is this port and IP allowed?* Cloud IDS answers a different question: *is something bad happening inside traffic we already allow?* Agastya's attack came in on port 8080, which was correctly open to the load balancer. Only payload inspection could have seen the exploit string inside the request.

---

## 2. How It Works Under the Hood

Cloud IDS is built from three pieces you configure, plus one Google runs for you.

![Cloud IDS data path from top to bottom. App VMs in app-subnet keep serving real traffic. A Packet Mirroring policy, in yellow, copies their packets in both directions. The copies go to the IDS endpoint forwarding rule, reached through private services access. The Palo Alto threat engine, in yellow, matches signatures on the copy. Results go to Cloud Logging as threat logs with a severity. Finally a black alerting policy node pages the on call engineer.](../images/gcp-cloud-ids/1796039754320-265621685.png)

*Your VMs never send traffic through the IDS. They only send a copy to it.*

- **IDS endpoint:** a zonal resource you create in one zone of a region, attached to one VPC network. Behind it, Google runs the inspection engines in a Google managed project. One endpoint can inspect traffic from VMs in any zone of that region.
- **Private services access:** a VPC peering between your network and Google's service producer network, using an internal range you reserve. The endpoint gets an internal IP from that range.
- **Packet Mirroring policy:** a regional Compute Engine feature that copies packets from chosen subnets, network tags or individual VMs and sends them to a collector. For Cloud IDS, the collector is the endpoint's forwarding rule.
- **Threat engine:** Palo Alto Networks threat detection technology that Google operates and keeps updated. You do not manage signatures yourself.

Every endpoint has a **minimum alert severity**: `INFORMATIONAL`, `LOW`, `MEDIUM`, `HIGH` or `CRITICAL`. Threats below that level are not logged. Starting at `INFORMATIONAL` shows you everything, which is useful for the first weeks while you learn what normal looks like.

---

## 3. Setting It Up Step by Step

![Cloud IDS setup in two rows. First row: enable APIs, the two services ids and servicenetworking, then private access, reserving a /24 range and peering, then create endpoint, in yellow, zonal and about 15 minutes. Second row: mirror policy, in yellow, choosing subnets, tags or VMs, then a test probe with a safe attack string, and finally a black threat log node where the alert fires.](../images/gcp-cloud-ids/1796039759970-587641703.png)

*Six steps, and the slowest one is waiting for the endpoint to become READY.*

#### Step 1: APIs and private services access

```bash
gcloud services enable ids.googleapis.com servicenetworking.googleapis.com

gcloud compute addresses create ids-range \
  --global \
  --purpose=VPC_PEERING \
  --prefix-length=24 \
  --network=prod-vpc

gcloud services vpc-peerings connect \
  --service=servicenetworking.googleapis.com \
  --ranges=ids-range \
  --network=prod-vpc
```

*Reserve an internal /24 for Google managed services and peer it with your VPC. If Cloud SQL private IP already uses private services access on this VPC, you can reuse that connection.*

#### Step 2: Create the endpoint

```bash
gcloud ids endpoints create ids-mumbai \
  --network=prod-vpc \
  --zone=asia-south1-a \
  --severity=INFORMATIONAL \
  --async

gcloud ids endpoints describe ids-mumbai --zone=asia-south1-a
```

*`--async` returns at once, because creation usually takes 10 to 20 minutes. Run describe until the state is READY.*

Once it is ready, the describe output looks similar to this. The project names and IDs are from Agastya's setup; yours will differ.

```plaintext
createTime: '2026-11-18T05:42:11.512371325Z'
endpointForwardingRule: https://www.googleapis.com/compute/v1/projects/s1a2b3c4d5e6f7-tp/regions/asia-south1/forwardingRules/ids-fr-ids-mumbai-8f3c1a2b
endpointIp: 10.90.0.2
name: projects/medilink-prod/locations/asia-south1-a/endpoints/ids-mumbai
network: projects/medilink-prod/global/networks/prod-vpc
severity: INFORMATIONAL
state: READY
updateTime: '2026-11-18T05:58:40.104227918Z'
```

Notice that the forwarding rule lives in a different project. That is the Google managed side, and it is why private services access was needed.

#### Step 3: Mirror traffic to it

```bash
FR=$(gcloud ids endpoints describe ids-mumbai \
  --zone=asia-south1-a \
  --format="value(endpointForwardingRule)")

gcloud compute packet-mirrorings create ids-mirror-app \
  --region=asia-south1 \
  --network=prod-vpc \
  --collector-ilb="$FR" \
  --mirrored-subnets=app-subnet,db-subnet
```

*The policy must be in the same region as the endpoint. You can mirror by `--mirrored-subnets`, `--mirrored-tags` or `--mirrored-instances`, and narrow it with `--filter-cidr-ranges` and `--filter-protocols`.*

> **Note**
> 
> Mirroring everything sounds safest, but you pay per GB inspected. Agastya mirrored the internet facing app subnet and the database subnet first, and left the batch subnet that copies 2 TB of backups every night out of scope.

---

## 4. The Same Setup in Terraform

Clicking through the console works once. For a production VPC you want it in code, reviewed in a pull request, and repeatable in staging. The Google provider has resources for each piece.

```hcl
resource "google_compute_global_address" "ids_range" {
  name          = "ids-range"
  project       = var.project_id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 24
  network       = data.google_compute_network.prod.id
}

resource "google_service_networking_connection" "psa" {
  network                 = data.google_compute_network.prod.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.ids_range.name]
}

resource "google_cloud_ids_endpoint" "mumbai" {
  name     = "ids-mumbai"
  project  = var.project_id
  location = "asia-south1-a"
  network  = data.google_compute_network.prod.id
  severity = "INFORMATIONAL"

  depends_on = [google_service_networking_connection.psa]
}

resource "google_compute_packet_mirroring" "app" {
  name    = "ids-mirror-app"
  project = var.project_id
  region  = "asia-south1"

  network {
    url = data.google_compute_network.prod.id
  }

  collector_ilb {
    url = google_cloud_ids_endpoint.mumbai.endpoint_forwarding_rule
  }

  mirrored_resources {
    subnetworks {
      url = "projects/${var.project_id}/regions/asia-south1/subnetworks/app-subnet"
    }
  }

  filter {
    direction = "BOTH"
  }
}
```

*The `location` of the endpoint is a zone. `endpoint_forwarding_rule` is an output of the endpoint, so Terraform wires the collector automatically.*

The `depends_on` line matters. Without it Terraform may try to create the endpoint before the peering exists, and the create call fails.

---

## 5. Reading Threat Logs and Raising Alerts

Cloud IDS writes one log entry per detected threat to Cloud Logging, under the resource type `ids.googleapis.com/Endpoint`. This query pulls the serious ones from the last day.

```bash
gcloud logging read \
  'resource.type="ids.googleapis.com/Endpoint" AND jsonPayload.alert_severity=("HIGH" OR "CRITICAL")' \
  --freshness=1d \
  --limit=1 \
  --format=json
```

A shortened entry from Agastya's project looks like this. Real entries carry more fields, and your IPs and IDs will differ.

```plaintext
[
  {
    "jsonPayload": {
      "alert_severity": "CRITICAL",
      "alert_time": "2026-11-19T09:14:27Z",
      "name": "Apache Log4j Remote Code Execution Vulnerability",
      "threat_id": "91991",
      "type": "vulnerability",
      "category": "code-execution",
      "cves": ["CVE-2021-44228"],
      "direction": "client-to-server",
      "source_ip_address": "203.0.113.47",
      "destination_ip_address": "10.10.1.5",
      "destination_port": "8080",
      "ip_protocol": "tcp",
      "repeat_count": "3"
    },
    "logName": "projects/medilink-prod/logs/ids.googleapis.com%2Fthreat",
    "resource": {
      "type": "ids.googleapis.com/Endpoint"
    }
  }
]
```

Read it like a story: someone at `203.0.113.47` sent a Log4Shell exploit string to port 8080 on `10.10.1.5`, three times. The `type` tells you the family (vulnerability, spyware, virus, wildfire-virus, and so on) and `cves` links to the public bug.

Logs nobody reads do not help. Turn the critical ones into a log based metric, then attach a Cloud Monitoring alerting policy that pings your on call channel whenever the metric is above zero.

```bash
gcloud logging metrics create ids-critical-threats \
  --description="Cloud IDS alerts with CRITICAL severity" \
  --log-filter='resource.type="ids.googleapis.com/Endpoint" AND jsonPayload.alert_severity="CRITICAL"'
```

Teams that run Security Command Center will also see Cloud IDS findings there, next to everything else, which is handy for one security inbox.

---

## 6. Cloud IDS Compared With Its Neighbours

Interviewers love asking where Cloud IDS fits, because Google Cloud has several network security tools with overlapping names.

| Tool | What it looks at | Can it block? | Use it for |
|---|---|---|---|
| VPC firewall rules | IPs, ports, protocols, tags | Yes, allow or deny | Basic who can talk to whom |
| VPC Flow Logs | Connection metadata, not payload | No | Traffic analysis and forensics |
| Cloud IDS | Mirrored packets, full payload signatures | No, detection only | Spotting exploits and malware inside allowed traffic |
| Cloud NGFW Enterprise | Inline traffic through firewall endpoints | Yes, intrusion prevention | Detect and block threats in line |
| Cloud Armor | HTTP(S) requests at external load balancers | Yes, WAF rules and rate limits | Protecting public web apps and APIs |

A simple way to remember it: firewall rules decide *if* traffic flows, Cloud Armor guards the public front door, Cloud IDS watches a copy and tells you, and Cloud NGFW Enterprise inspects in line and can stop the threat. Many teams start with Cloud IDS because detection carries zero risk of dropping real traffic, then move high value paths to prevention once they trust the signatures.

---

## 7. Agastya's Incident, Replayed Properly

Three weeks after the hospital questionnaire, the setup was live. Here is how the same attack plays out now.

1. **The probe arrives:** a scanner sends a Log4Shell string to the old reporting VM on port 8080. The firewall allows it, as before.
2. **The copy is inspected:** Packet Mirroring sends a duplicate to `ids-mumbai`, and the engine matches threat ID 91991 within seconds.
3. **The alert fires:** the log based metric goes above zero and the alerting policy posts to the on call Slack channel with the source and destination IPs.
4. **Contain:** Agastya adds a deny rule for the source range and tags the VM so a quarantine firewall rule cuts its egress to the internet.
5. **Fix the root cause:** the library is upgraded through the normal pipeline, and the VM image is rebuilt instead of patched by hand.
6. **Answer the auditor:** the threat log entries, with timestamps, go into the hospital's questionnaire as evidence.

> 💡 **What changed**
> 
> The firewall rules were the same and the bug was the same. What changed was visibility. The first attack ran unnoticed for nine days and cost ₹1.8 lakh in egress. The second was seen in under a minute and contained in under twenty, before any miner was installed.

The endpoint is not free. It bills for every hour it exists and every GB it inspects, even on a quiet day. For a company holding lakhs of patient records, Agastya's CTO decided that was an easy trade.

---

## 8. Common Myths

**✅ Pros**

- Reality: Cloud IDS only detects; blocking needs firewall rules, Cloud Armor or Cloud NGFW Enterprise.
- Reality: it inspects a mirrored copy, so it adds no latency to real traffic.
- Reality: Google and Palo Alto keep the signatures updated; you only tune severity and exceptions.
- Reality: it cannot read encrypted payloads, so it complements TLS and patching rather than replacing them.

**❌ Cons**

- Myth: once Cloud IDS is on, attacks are blocked automatically.
- Myth: an IDS slows every request because traffic passes through it.
- Myth: you must write and maintain your own detection rules.
- Myth: Cloud IDS sees everything, including traffic inside HTTPS sessions.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating the endpoint before private services access | Create fails or hangs on the peering | Reserve the range and connect the peering first |
| Endpoint and mirroring policy in different regions | The policy cannot use the collector | Create one endpoint per region you protect |
| Mirroring every subnet on day one | Inspection cost grows with backup and batch traffic | Start with internet facing and data subnets |
| Logging threats but never alerting | Critical alerts sit unread for days | Add a log based metric and an alerting policy |
| Deleting a noisy alert by raising severity to HIGH | Real medium threats vanish too | Add a threat exception for that one confirmed ID |
| Forgetting a lab endpoint | It bills every hour while idle | Delete test endpoints the same day |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Cloud IDS? | Managed network IDS, Palo Alto signatures, detection only, threat logs in Cloud Logging |
| How does traffic reach it? | Packet Mirroring to the endpoint forwarding rule over private services access |
| IDS vs IPS on Google Cloud? | Cloud IDS detects on a copy; Cloud NGFW Enterprise inspects in line and can block |
| Does it add latency? | No, it works on mirrored packets, not the real path |
| How do you keep costs sane? | Mirror only the subnets that matter, filter by CIDR or protocol, delete idle endpoints |
| How would you respond to a CRITICAL alert? | Confirm, contain with firewall or quarantine tag, patch, keep logs as evidence |

#### A weak answer and a strong one

> Cloud IDS is a firewall from Google that blocks hackers from getting into your VPC.

> Cloud IDS is a managed intrusion detection service. Packet Mirroring sends a copy of VPC traffic to a zonal IDS endpoint over private services access, Palo Alto signatures inspect it, and threats land in Cloud Logging with a severity. It never blocks, so it adds no risk to production. In my last project we mirrored the app and database subnets, alerted on CRITICAL through a log based metric, and used firewall rules to contain what it found.

The first answer gets the core fact wrong. The second explains the data path, the detection only nature and a real operating routine.

---

## 11. Try This Today

This lab needs a Google Cloud project with the free trial credit. An endpoint bills by the hour, so plan to finish and clean up within about an hour.

- **Network:** create a custom VPC with one subnet in `asia-south1` and two small e2-micro VMs: a web server running nginx and a client.
- **Endpoint:** set up private services access and create an IDS endpoint with severity `INFORMATIONAL`, then wait for READY.
- **Mirror:** create a Packet Mirroring policy for the subnet using the endpoint forwarding rule.
- **Probe:** from the client, against your own web server only, run `curl "http://10.10.1.5/cgi-bin/../../../..//bin/cat%20/etc/passwd"` with your server's internal IP.
- **Observe:** open Logs Explorer with `resource.type="ids.googleapis.com/Endpoint"` and read the threat entry.
- **Clean up:** delete the mirroring policy and the endpoint with `gcloud ids endpoints delete ids-lab --zone=asia-south1-a`, then the VMs.

---

## 12. Key Takeaways

- Cloud IDS is managed network intrusion detection built on Palo Alto Networks threat signatures.
- It inspects a mirrored copy of traffic, so it never blocks and never adds latency.
- You need private services access, a zonal endpoint and a regional Packet Mirroring policy in the same region.
- Threats land in Cloud Logging; a log based metric plus an alerting policy makes them actionable.
- Choose what to mirror carefully, because cost grows with endpoint hours and inspected GB.
- Next up is **Security Command Center**, which brings Cloud IDS findings, misconfigurations and threats from your whole organization into one place.
