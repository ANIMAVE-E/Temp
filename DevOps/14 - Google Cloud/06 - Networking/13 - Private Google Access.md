# Private Google Access

*Google Cloud › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-private-google-access

Kiara ran infrastructure for a logistics company in Chennai that moved about 2 lakh parcels a day. Every night at 1 AM, 40 batch VMs on Compute Engine processed the day's delivery scans and uploaded around 300 GB of results to Cloud Storage. By 6 AM, a BigQuery report told 1,200 delivery partners which routes to run. It had worked quietly for a year.

Then the security team switched on the organisation policy `constraints/compute.vmExternalIpAccess` and removed external IPs from every batch VM. A good move for security. The next night, every upload hung and then timed out. At 6 AM the report was empty, and dispatchers spent two hours planning routes from spreadsheets. Kiara's first instinct was to add a Cloud NAT gateway and open the whole internet to the VMs. A senior colleague stopped that idea with one question: "The VMs only talk to Google APIs. Why give them the internet?" The answer was a single subnet flag called Private Google Access.

![Map of this topic. At the top is Private Google Access. Below it are six parts: what PGA is, reaching Google APIs with no public IP. How packets flow, a subnet flag plus a route. Turning it on, with gcloud and Terraform. Domain choices, default, private and restricted. What it does not do, no PyPI and no Docker Hub. And interview questions, what they really ask.](../images/gcp-private-google-access/1796026899094-609960554.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Private Google Access Actually Is

> 💡 **In one line**
> 
> Private Google Access is a per subnet setting that lets VM instances with only internal IP addresses reach Google APIs and services, such as Cloud Storage, BigQuery and Artifact Registry, without an external IP and without Cloud NAT.

Normally a VM needs an external IP address or a NAT gateway to reach anything outside its VPC, and Google APIs like `storage.googleapis.com` are outside it. With Private Google Access turned on, Google lets internal only VMs in that subnet reach those APIs. The traffic never touches the public internet. It stays on Google's network the whole way.

Three details matter from the start. It is enabled **per subnet**, not per VPC. It only helps VMs **without** an external IP, because a VM with an external IP already reaches Google APIs. And it only opens the door to **Google** APIs and services, nothing else on the internet.

---

## 2. How a Packet Finds Google Without a Public IP

Private Google Access is not one switch. It works only when three things line up.

![Path of a request from top to bottom. The batch VM at 10.30.0.7 with no external IP sends traffic from batch-subnet, which has Private Google Access turned on, highlighted in yellow. A route sends it to the next hop default internet gateway. The egress firewall allows port 443 out. The traffic reaches Google APIs such as Cloud Storage and BigQuery, shown in black.](../images/gcp-private-google-access/1796026899825-220884168.png)

*The subnet flag, a route and the firewall all have to agree, or the request quietly times out.*

- **The subnet flag:** `privateIpGoogleAccess` must be true on the subnet where the VM's network interface lives.
- **A route:** the VPC needs a route to Google's API addresses with next hop `default-internet-gateway`. The default `0.0.0.0/0` route covers this. If your team deleted it, you need a narrower custom route.
- **Egress firewall:** VPC firewall rules must allow outbound TCP 443 to those addresses. The implied egress rule allows everything, but many hardened VPCs add a deny all egress rule.

> **Note**
> 
> The name default-internet-gateway confuses people. With Private Google Access the traffic to Google APIs uses this next hop, yet it stays on Google's network and never reaches the public internet.

---

## 3. Turning It On

One command enables it on an existing subnet. No VM restart is needed.

```bash
gcloud compute networks subnets update batch-subnet \
  --region=asia-south1 \
  --enable-private-ip-google-access

gcloud compute networks subnets describe batch-subnet \
  --region=asia-south1 \
  --format="get(privateIpGoogleAccess)"
```

*Turn the flag on, then read it back.*

```plaintext
True
```

Next, confirm a route to the default internet gateway exists. The output below is from Kiara's project; your route name will differ.

```bash
gcloud compute routes list \
  --filter="network~logistics-vpc AND destRange=0.0.0.0/0" \
  --format="table(name,destRange,nextHopGateway.basename(),priority)"
```

```plaintext
NAME                    DEST_RANGE  NEXT_HOP_GATEWAY          PRIORITY
default-route-6f1c2a9e  0.0.0.0/0   default-internet-gateway  1000
```

In Terraform, the same setting is one argument on the subnet.

```hcl
resource "google_compute_network" "logistics" {
  name                    = "logistics-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "batch" {
  name                     = "batch-subnet"
  ip_cidr_range            = "10.30.0.0/20"
  region                   = "asia-south1"
  network                  = google_compute_network.logistics.id
  private_ip_google_access = true
}
```

*Set `private_ip_google_access` in code so nobody turns it off by accident in the console.*

---

## 4. The Three Domain Choices

With the flag on, VMs can use the normal API names right away. Larger teams usually go one step further and pick which set of Google addresses their traffic uses.

| Option | Addresses | What it reaches | When to use |
|---|---|---|---|
| Default domains | Normal public IPs of `*.googleapis.com` | Most Google APIs | Quick start, no DNS work |
| `private.googleapis.com` | 199.36.153.8/30 | Most Google APIs, including ones VPC Service Controls does not support | A small, known range for routes and firewall rules |
| `restricted.googleapis.com` | 199.36.153.4/30 | Only APIs supported by VPC Service Controls | Projects inside a VPC Service Controls perimeter |

Kiara chose `private.googleapis.com` because it gives a fixed /30 that is easy to put in routes and firewall rules. Pointing API names at it needs a Cloud DNS private zone.

```bash
gcloud dns managed-zones create googleapis-private \
  --dns-name=googleapis.com. \
  --visibility=private \
  --networks=logistics-vpc \
  --description="Send Google APIs to private.googleapis.com"

gcloud dns record-sets create private.googleapis.com. \
  --zone=googleapis-private \
  --type=A \
  --ttl=300 \
  --rrdatas=199.36.153.8,199.36.153.9,199.36.153.10,199.36.153.11

gcloud dns record-sets create "*.googleapis.com." \
  --zone=googleapis-private \
  --type=CNAME \
  --ttl=300 \
  --rrdatas=private.googleapis.com.
```

*A private zone for googleapis.com, an A record with the four private addresses, and a wildcard CNAME so every API name follows.*

If the VPC has no default route, add one only for this range.

```bash
gcloud compute routes create google-apis-private \
  --network=logistics-vpc \
  --destination-range=199.36.153.8/30 \
  --next-hop-gateway=default-internet-gateway
```

![Name resolution and routing flow. Top row: the app asks for storage.googleapis.com. The private DNS zone, highlighted in yellow, answers with a CNAME to private.googleapis.com, which resolves to 199.36.153.8/30. Second row: a custom route for 199.36.153.8/30 to the default internet gateway, highlighted in yellow, delivers the request to Cloud Storage, shown in black, and the upload succeeds.](../images/gcp-private-google-access/1796026900490-357554077.png)

*DNS picks the address range, and the route makes that range reachable.*

From a batch VM, check that DNS now answers with the private range. On an Ubuntu 24.04 VM the output looks like this; the order of addresses can change.

```bash
dig +short storage.googleapis.com
gcloud storage ls gs://shipment-scans-prod/2026/11/29/ | head -3
```

```plaintext
private.googleapis.com.
199.36.153.10
199.36.153.8
199.36.153.11
199.36.153.9
gs://shipment-scans-prod/2026/11/29/chennai-north.parquet
gs://shipment-scans-prod/2026/11/29/chennai-south.parquet
gs://shipment-scans-prod/2026/11/29/coimbatore.parquet
```

---

## 5. What Private Google Access Does Not Do

This is where most confusion comes from. Private Google Access reaches Google APIs and services only. On the same VM, a request to PyPI fails.

```bash
curl -s -m 5 -o /dev/null -w "%{http_code}\n" https://pypi.org/simple/
```

```plaintext
000
```

The code `000` means curl got no HTTP response before the 5 second timeout. That is expected. For PyPI, Docker Hub, GitHub or a payment gateway, the VM needs Cloud NAT or a proxy. A common clean pattern is to mirror packages and images into Artifact Registry, which is a Google service, so internal only VMs never need the wider internet.

| Need | Private Google Access | Cloud NAT | PSC endpoint for Google APIs |
|---|---|---|---|
| Reach Google APIs from internal only VMs | Yes | Yes | Yes |
| Reach the rest of the internet | No | Yes | No |
| Your own chosen internal IP for APIs | No | No | Yes |
| Extra resource to create | None, a subnet flag | Cloud Router and NAT gateway | Global address and forwarding rule |
| Extra cost | None for the feature | Per gateway hour and per GB | Per endpoint hour and per GB |

---

## 6. Private Google Access for On Premises Hosts

Servers in your own data centre can use the same idea over Cloud VPN or Cloud Interconnect. Your Cloud Router advertises the private range to the on premises router, and on premises DNS sends `*.googleapis.com` to `private.googleapis.com` or `restricted.googleapis.com`.

```bash
gcloud compute routers update onprem-router \
  --region=asia-south1 \
  --advertisement-mode=custom \
  --set-advertisement-groups=all_subnets \
  --set-advertisement-ranges=199.36.153.8/30
```

*Advertise all VPC subnets plus the private.googleapis.com range over BGP.*

Now a backup server in the Chennai office can upload to Cloud Storage over the VPN tunnel instead of the office internet line.

---

## 7. Kiara's Fix, Done Properly

Instead of opening the internet with Cloud NAT, Kiara fixed the uploads in about 30 minutes.

1. **Confirm the cause:** `gcloud compute networks subnets describe` showed `privateIpGoogleAccess` as False on `batch-subnet`.
2. **Enable the flag:** one `subnets update` command, no VM restarts.
3. **Check the path:** the default route existed, and the egress firewall allowed TCP 443.
4. **Pin the range:** a private zone sent `*.googleapis.com` to `private.googleapis.com`, and egress was narrowed to 199.36.153.8/30.
5. **Test before 1 AM:** `gcloud storage cp` of a 2 GB test file from one VM finished in 9 seconds.
6. **Lock it in code:** `private_ip_google_access = true` went into the Terraform module for every new subnet.

> 💡 **What changed**
> 
> The VMs still have no external IPs, and they still cannot reach the wider internet. They can reach exactly the Google services the batch job needs, over Google's own network. Security got what it wanted and the 6 AM report came back.

That night the 300 GB upload finished in 38 minutes, and the report was ready by 5:10 AM.

---

## 8. Common Myths

**✅ Pros**

- Reality: Private Google Access gives internal only VMs Google APIs without opening the rest of the internet.
- Reality: it is a per subnet flag, so each subnet must be checked on its own.
- Reality: traffic uses the default internet gateway next hop but stays on Google's network.
- Reality: on premises hosts can use it too, over Cloud VPN or Cloud Interconnect.

**❌ Cons**

- Myth: you always need Cloud NAT before private VMs can use Cloud Storage.
- Myth: turning it on once covers the whole VPC.
- Myth: Private Google Access traffic travels over the public internet.
- Myth: it only works for Compute Engine VMs inside Google Cloud.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Enabling it on the wrong subnet | VMs in the real subnet still time out | Check the subnet of the VM's network interface |
| Deleting the default route with no replacement | Google API calls time out even with the flag on | Add a route for 199.36.153.8/30 to the default internet gateway |
| Expecting it to reach Docker Hub or PyPI | Image pulls and pip installs fail | Use Artifact Registry remote repositories or Cloud NAT |
| Using restricted.googleapis.com outside a perimeter | Some APIs stop working | Use private.googleapis.com unless you run VPC Service Controls |
| A deny all egress rule without an allow | Packets are dropped before leaving the VM | Allow TCP 443 to the Google API range |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Private Google Access? | Per subnet flag, internal only VMs reach Google APIs, no external IP or NAT |
| What else must be in place? | Route to the default internet gateway and an egress firewall allow |
| private vs restricted googleapis.com? | 199.36.153.8/30 for most APIs vs 199.36.153.4/30 for VPC Service Controls APIs |
| Can it reach Docker Hub? | No, only Google APIs and services; use Cloud NAT or Artifact Registry |
| PGA vs a PSC endpoint for Google APIs? | PGA is a flag using Google's addresses; PSC gives your own internal IP for APIs |

#### A weak answer and a strong one

> Private Google Access lets private VMs access Google services privately.

> It is a per subnet setting that lets VMs with only internal IPs reach Google APIs such as Cloud Storage without an external IP or Cloud NAT. It needs a route to the default internet gateway and an egress firewall allow. For a fixed range I point googleapis.com at private.googleapis.com, or restricted.googleapis.com inside a VPC Service Controls perimeter. It does not reach PyPI or Docker Hub. I used it when security removed external IPs from 40 batch VMs.

The strong answer lists the requirements, knows the two special domains and is honest about the limits.

---

## 11. Try This Today

This works inside the free tier if you use one e2-micro VM in an eligible US region and delete it afterwards.

- **Create a subnet:** a custom mode VPC with one subnet, Private Google Access off.
- **Create a VM with no external IP:** use `--no-address`, and connect with IAP TCP forwarding through `gcloud compute ssh --tunnel-through-iap`.
- **See it fail:** run `gcloud storage ls` on a bucket in your project and watch it hang.
- **Turn it on:** run `subnets update --enable-private-ip-google-access` and try again. It now works.
- **Test the limit:** run the PyPI curl from this lesson and confirm it still returns 000.

---

## 12. Key Takeaways

- Private Google Access lets internal only VMs reach Google APIs and services without external IPs or Cloud NAT.
- It is enabled per subnet and needs a route to the default internet gateway plus an egress firewall allow.
- private.googleapis.com (199.36.153.8/30) and restricted.googleapis.com (199.36.153.4/30) give fixed ranges through a private DNS zone.
- It does not reach the wider internet, so PyPI and Docker Hub still need Cloud NAT or Artifact Registry.
- On premises hosts can use it over Cloud VPN or Cloud Interconnect with a custom route advertisement.
- Next up is **Cloud VPN**, which connects your office or data centre network to a VPC over encrypted IPsec tunnels.
