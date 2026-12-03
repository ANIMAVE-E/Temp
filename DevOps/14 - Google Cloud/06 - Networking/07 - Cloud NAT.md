# Cloud NAT

*Google Cloud › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-nat

Anika was an SRE at a payments startup in Gurugram that pays out about ₹40 crore a day to small merchants. The payout service ran on a GKE cluster in `asia-south1`, and every payout was an API call to a partner bank. The bank accepted calls only from IP addresses on its allowlist. The quick fix two years earlier had been to give every node a public IP and send the whole list to the bank.

That worked until a Friday evening sale. The cluster autoscaler added 8 new nodes, each with a fresh public IP that the bank had never seen. For 50 minutes about 7% of payout calls failed with connection resets, and the support team took 1,900 angry merchant calls. The same week a security audit flagged the 40 public IPs on the nodes as an open attack surface. Anika needed nodes with no public IPs at all, and a short, fixed list of addresses the bank could trust. The answer was Cloud NAT.

![Map of this topic. At the top is Cloud NAT. Below it are six parts: what it is, outbound only access. How it works, no proxy VM in the path. Setting it up, router, NAT and static IPs. Ports and limits, 64,512 ports per IP. Logs and drops, spotting port exhaustion. And interview questions, what they really ask.](../images/gcp-cloud-nat/1796026779182-121750641.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud NAT Actually Is

> 💡 **In one line**
> 
> Cloud NAT is Google Cloud's managed network address translation service that lets VMs, GKE nodes and serverless workloads without external IP addresses open outbound connections to the internet, while nothing on the internet can start a connection to them.

NAT means rewriting the source address of a packet. A private node at `10.30.8.15` cannot talk to the internet directly, because private ranges are not routable there. Cloud NAT swaps the private source for one of its public NAT IPs and a port, and swaps it back when the reply arrives.

The important word is **outbound**. Replies to connections your VMs start are allowed back. Brand new connections from the internet are not. That is exactly what Anika wanted: nodes that can call the bank, but cannot be reached by a stranger.

| Option | Inbound from internet | Fixed source IPs | What you run |
|---|---|---|---|
| Public IP on every VM | Possible, firewall decides | Only if every VM gets a reserved IP | Nothing extra, but many exposed IPs |
| NAT instance on a VM | No | Yes | A VM to patch, scale and keep alive |
| Cloud NAT | No unsolicited connections | Yes, with manual NAT IPs | Nothing, Google manages it |

Cloud NAT comes in two kinds. **Public NAT**, the subject of this lesson, translates to public IPs for internet access. **Private NAT** translates between private networks, for example overlapping ranges joined through Network Connectivity Center.

---

## 2. How It Works Without a Proxy

Cloud NAT is not a box your traffic flows through. Google's software defined network applies the translation on the host where each VM runs. The Cloud Router you attach it to only holds the configuration; it needs no BGP session for NAT.

![Two rows. Top row: a private node at 10.30.8.15 with no public IP sends a packet, Cloud NAT applied inside the VPC, highlighted in yellow, rewrites it, and the new source is 34.100.152.18 port 40512. Bottom row: the bank API sees an allowlisted IP, the reply returns to the NAT IP and port, and it is translated back and delivered to the node, shown in black.](../images/gcp-cloud-nat/1796026780936-173631110.png)

*The bank only ever sees the NAT IP. The node never needs a public address.*

- **No bottleneck:** since there is no proxy VM, there is no single machine to size or lose. Bandwidth is the same as the VM would have with an external IP.
- **Regional:** a NAT gateway serves subnets in one region. Each region that needs internet access needs its own gateway.
- **Needs the default route:** the VPC must still have a `0.0.0.0/0` route to the default internet gateway. Cloud NAT translates traffic using that route.
- **Skips VMs with external IPs:** Public NAT does not apply to an interface that already has an external IP.
- **Firewall still applies:** egress firewall rules are checked as usual. NAT does not bypass them.

---

## 3. Setting It Up with gcloud

Anika first rebuilt the node pool as private nodes, then added NAT. A NAT gateway always lives on a Cloud Router, so that comes first.

```bash
gcloud compute routers create nat-router \
  --network=prod-vpc \
  --region=asia-south1

gcloud compute routers nats create nat-mumbai \
  --router=nat-router \
  --region=asia-south1 \
  --auto-allocate-nat-external-ips \
  --nat-all-subnet-ip-ranges \
  --enable-logging \
  --log-filter=ERRORS_ONLY
```

*A router with no BGP peers, then a NAT gateway that covers all subnet ranges, including GKE Pod ranges, with Google picking the IPs.*

To prove it works, Anika ran this from a private node. `ifconfig.me` simply echoes back the IP it sees.

```bash
curl -s https://ifconfig.me
```

```plaintext
34.100.152.18
```

That address is a NAT IP, not the node's own. Without NAT the same command would hang and time out, because the node has no path to the internet.

---

## 4. Static IPs for Partner Allowlists

With `--auto-allocate-nat-external-ips`, Google can add or change NAT IPs as needed. That is fine for downloading packages, but useless for a bank allowlist. Anika reserved two regional static addresses and switched the gateway to manual mode.

```bash
gcloud compute addresses create nat-ip-1 nat-ip-2 \
  --region=asia-south1

gcloud compute routers nats update nat-mumbai \
  --router=nat-router \
  --region=asia-south1 \
  --nat-external-ip-pool=nat-ip-1,nat-ip-2
```

*Reserved addresses survive restarts and autoscaling. Only these two ever appear to the bank.*

```bash
gcloud compute routers get-status nat-router \
  --region=asia-south1 \
  --format="yaml(result.natStatus)"
```

On a project like Anika's the output looks like this; your project name, addresses and counts will differ.

```plaintext
result:
  natStatus:
  - minExtraNatIpsNeeded: 0
    name: nat-mumbai
    numVmEndpointsWithNatMappings: 42
    userAllocatedNatIpResources:
    - https://www.googleapis.com/compute/v1/projects/payfast-prod/regions/asia-south1/addresses/nat-ip-1
    - https://www.googleapis.com/compute/v1/projects/payfast-prod/regions/asia-south1/addresses/nat-ip-2
    userAllocatedNatIps:
    - 34.100.152.18
    - 34.100.152.61
```

Watch `minExtraNatIpsNeeded`. If it is above zero, some VMs could not get their minimum ports and you need more NAT IPs. The team keeps the whole setup in Terraform.

```hcl
resource "google_compute_address" "nat" {
  count  = 2
  name   = "nat-ip-${count.index + 1}"
  region = "asia-south1"
}

resource "google_compute_router" "nat" {
  name    = "nat-router"
  region  = "asia-south1"
  network = google_compute_network.prod.id
}

resource "google_compute_router_nat" "mumbai" {
  name                                = "nat-mumbai"
  router                              = google_compute_router.nat.name
  region                              = "asia-south1"
  nat_ip_allocate_option              = "MANUAL_ONLY"
  nat_ips                             = google_compute_address.nat[*].self_link
  source_subnetwork_ip_ranges_to_nat  = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  enable_dynamic_port_allocation      = true
  enable_endpoint_independent_mapping = false
  min_ports_per_vm                    = 64
  max_ports_per_vm                    = 4096

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
```

*Two reserved IPs, all subnets, dynamic port allocation and error logging in one place.*

---

## 5. Ports: The Number That Breaks Things

Every NAT IP has 64,512 usable source ports (65,536 minus the first 1,024). Cloud NAT hands each VM a block of them. With **static port allocation**, the default minimum is 64 ports per VM. A VM needs one port for each open connection to the same destination IP and port.

| Min ports per VM | VMs one NAT IP can serve | Connections per VM to one destination IP and port |
|---|---|---|
| 64 (default) | 1,008 | 64 |
| 1,024 | 63 | 1,024 |
| 4,096 | 15 | 4,096 |

On GKE the node is the VM, so every Pod on a node shares that node's ports. During the next big sale this bit Anika's team. About 30 payout Pods on one node each opened 10 connections to the same bank endpoint, `443` on one IP. That is 300 connections against 64 ports.

![Port exhaustion and its fix in two rows. Top row: a sale traffic burst sends 300 calls to one API, the node's static 64 ports are all busy, highlighted in yellow, and packets are dropped with OUT_OF_RESOURCES, shown in grey. Bottom row: dynamic port allocation is turned on so ports can grow up to 4096, and calls succeed with logs showing OK again, shown in black.](../images/gcp-cloud-nat/1796026782184-931725128.png)

*Port exhaustion looks like random timeouts to the app. The NAT logs tell the real story.*

**Dynamic port allocation** fixes this. Each VM starts with the minimum and Cloud NAT doubles its allocation as usage grows, up to the maximum you set, then gives ports back when traffic falls.

```bash
gcloud compute routers nats update nat-mumbai \
  --router=nat-router \
  --region=asia-south1 \
  --enable-dynamic-port-allocation \
  --no-enable-endpoint-independent-mapping \
  --min-ports-per-vm=64 \
  --max-ports-per-vm=4096
```

*Start small, grow to 4,096 ports per VM when a node gets busy.*

> 💡 **Plan the IP count**
> 
> Size NAT IPs for the busiest moment, not the average. With a maximum of 4,096 ports per VM, one NAT IP covers 15 fully busy VMs. Anika's 42 nodes would need 3 IPs at full load, so the team reserved 4 and sent all 4 to the bank in advance. Adding an IP later means another allowlist request, which can take the bank a week.

Idle mappings are also released on timers. The defaults are 1,200 seconds for established TCP, 30 seconds for UDP and transitory TCP, and 120 seconds for TCP TIME_WAIT. All can be tuned on the gateway.

---

## 6. Logs and Monitoring

With logging on and the filter set to errors, every dropped connection becomes a log entry. This query shows recent drops.

```bash
gcloud logging read \
  'resource.type="nat_gateway" AND jsonPayload.allocation_status="DROPPED"' \
  --limit=5 \
  --freshness=1h
```

*Cloud NAT logs live under the nat_gateway resource type. allocation_status is OK or DROPPED.*

In Cloud Monitoring, the metric `router.googleapis.com/nat/dropped_sent_packets_count` with the reason `OUT_OF_RESOURCES` is the one to alert on. Anika's team pages on any value above zero for five minutes.

---

## 7. Anika's Setup, Fixed Properly

1. **Remove public IPs:** move the payout service to a private node pool, so nodes have only internal addresses.
2. **Add the gateway:** create `nat-router` and `nat-mumbai` covering all subnet ranges in `asia-south1`.
3. **Fix the source IPs:** reserve four static addresses, switch to manual allocation and send the list to the bank once.
4. **Prepare for bursts:** enable dynamic port allocation with 64 to 4,096 ports per VM.
5. **Watch it:** log errors only and alert on `OUT_OF_RESOURCES` drops.
6. **Test:** run `curl -s https://ifconfig.me` from a node and a load test of 500 parallel calls against the bank sandbox.

At the next sale the cluster grew from 40 to 61 nodes. The bank saw the same four addresses all evening, payouts succeeded at the normal rate, and the security audit closed with zero public node IPs.

---

## 8. Common Myths

**✅ Pros**

- Reality: Cloud NAT is software in Google's network, with no proxy VM to size.
- Reality: it allows replies only; the internet cannot open connections to your VMs.
- Reality: manual NAT IPs give partners a fixed, short allowlist.
- Reality: egress firewall rules still apply to NAT traffic.

**❌ Cons**

- Myth: Cloud NAT is a VM that becomes a bottleneck under load.
- Myth: NAT makes private VMs reachable from the internet.
- Myth: NAT source IPs change randomly, so allowlists cannot work.
- Myth: traffic through NAT skips the VPC firewall.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Auto allocated IPs for a partner allowlist | IPs can change and calls get blocked | Reserve static IPs and use manual allocation |
| Keeping the default 64 ports for busy nodes | Random timeouts under load | Enable dynamic port allocation and watch drops |
| Deleting the default internet route | NAT has no path and traffic fails | Keep 0.0.0.0/0 to the default internet gateway |
| Expecting NAT on a VM with an external IP | That VM keeps using its own IP | Remove external IPs from VMs meant to use NAT |
| NAT in one region only | VMs in another region have no internet | Create a gateway in every region that needs it |

---

## 10. Interview Questions on This Topic

Cloud NAT questions are common in GCP and GKE interviews, often as a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| Why use Cloud NAT? | Outbound internet for private VMs, no inbound exposure, managed and no proxy |
| How do you give a partner fixed IPs? | Reserve static addresses, manual allocation, size for peak ports |
| Pods time out calling one API under load. Why? | NAT port exhaustion, OUT_OF_RESOURCES logs, dynamic allocation or more IPs |
| Why is Cloud NAT tied to Cloud Router? | The router holds the NAT configuration; no BGP is needed |
| Does NAT help private VMs reach Google APIs? | It can, but Private Google Access is the better path for Google APIs |

#### A weak answer and a strong one

> Cloud NAT lets private VMs access the internet.

> Cloud NAT gives VMs and GKE nodes without external IPs outbound internet access, with no inbound exposure and no proxy VM, since the translation happens in Google's network. For a bank allowlist I reserved static IPs and used manual allocation. When payouts timed out during a sale, the NAT logs showed OUT_OF_RESOURCES, so we enabled dynamic port allocation up to 4,096 ports per VM and added IPs.

The strong answer covers the security reason, the allowlist design and a real failure mode with its fix.

---

## 11. Try This Today

This lab takes about 20 minutes on the free trial credit and costs very little if you delete it within the hour.

- **Create:** a custom mode VPC with one subnet in `asia-south1` and an `e2-micro` VM with `--no-address`, plus a firewall rule that allows SSH through IAP from `35.235.240.0/20`.
- **Connect:** with `gcloud compute ssh lab-vm --tunnel-through-iap` and run `curl -s --max-time 5 https://ifconfig.me`. It should time out.
- **Add NAT:** create a Cloud Router and a NAT gateway with auto allocated IPs, then run the same curl again and note the IP.
- **Clean up:** delete the NAT gateway, router, VM, firewall rule and VPC.

---

## 12. Key Takeaways

- Cloud NAT gives private VMs, GKE nodes and serverless workloads outbound internet access with no inbound exposure.
- It runs inside Google's network with no proxy VM, and its configuration lives on a Cloud Router.
- Use reserved static IPs with manual allocation whenever a partner allowlists your traffic.
- Each NAT IP has 64,512 ports; plan for peak load and use dynamic port allocation.
- OUT_OF_RESOURCES in NAT logs means port exhaustion, not a broken API.
- Next up is **Firewall Rules**, which control exactly which traffic can enter and leave your VMs, NAT or no NAT.
