# Cloud Router

*Google Cloud › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-router

Vihaan ran the platform team at a logistics company in Pune that moves parcels for about 60 online sellers. The warehouse database still lived in the company's own data centre in Hinjewadi, while the new order and tracking services ran on Google Cloud in `asia-south1`, Mumbai. A VPN joined the two, and every route across it was typed by hand: static routes in Google Cloud pointing at the data centre, and static routes on the data centre router pointing back.

One Monday a developer added a new subnet, `10.30.8.0/22`, for a rewritten order service. Nobody told the network team, so the data centre router had no route back to it. Requests from the new service reached the database, but every reply went to the default gateway and died. For three hours about 2,300 shipments sat unconfirmed, and late delivery penalties crossed ₹5 lakh. Two weeks later a VPN tunnel dropped at night and someone had to edit routes by hand for 25 minutes. Vihaan decided the network should learn routes by itself. In Google Cloud, that job belongs to Cloud Router.

![Map of this topic. At the top is Cloud Router. Below it are six parts: what it is, the BGP brain of a VPC. BGP basics, ASN, peers and learned routes. Setting it up with gcloud, Terraform and status checks. Advertising routes, default or custom. Priority and failover, MED with active and standby. And interview questions, what they really ask.](../images/gcp-cloud-router/1796026614226-743047961.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Router Actually Is

> 💡 **In one line**
> 
> Cloud Router is a fully managed, regional Google Cloud service that speaks BGP with your other networks, learns their routes and adds them to your VPC as dynamic routes, and tells them about your VPC subnets in return.

Without Cloud Router, connecting a VPC to another network means static routes. Every new subnet on either side needs a manual change on the other side. With Cloud Router, both sides run **BGP** (Border Gateway Protocol), the same routing protocol that holds the internet together, and routes are exchanged automatically.

Cloud Router is used with **HA VPN**, **Cloud Interconnect** VLAN attachments (Dedicated and Partner) and router appliances in **Network Connectivity Center**. It is also the control plane for **Cloud NAT**, even though NAT does not use BGP at all.

> **Note**
> 
> Cloud Router is a control plane only. It decides which routes exist. Your packets never pass through it. They travel through the VPN tunnel or Interconnect attachment directly.

---

## 2. BGP in Five Minutes

You need only a few BGP words to run Cloud Router.

| Term | Meaning | Example in Vihaan's setup |
|---|---|---|
| ASN | Autonomous System Number, the ID of a routing domain | Cloud Router 65010, Pune router 65020 |
| BGP peer | The router on the other side of a session | The Hinjewadi edge router |
| BGP session | A TCP connection on port 179 where two peers swap routes | One session inside each HA VPN tunnel |
| Advertised routes | Prefixes you tell the peer about | 10.30.0.0/20 and 10.30.8.0/22 |
| Learned routes | Prefixes the peer tells you about | 172.16.0.0/16, the data centre |
| MED | Multi Exit Discriminator, a hint about which path to prefer | 100 on tunnel 0, 200 on tunnel 1 |

Use a private ASN for Cloud Router, from 64512 to 65534 or from 4200000000 to 4294967294, and make sure it differs from your on premises ASN. Partner Interconnect is the exception: there the Cloud Router uses Google's ASN 16550.

For HA VPN, the BGP addresses on each side are link local addresses from `169.254.0.0/16`, usually a `/30` per tunnel. They exist only inside the tunnel and never clash with your real subnets.

---

## 3. Where Cloud Router Sits

This is the picture that clears up most confusion. The top row is the control plane, where routes are agreed. The bottom row is the data plane, where packets actually flow.

![Two rows. Top row, the control plane: the Pune DC router sends BGP routes to Cloud Router cr-mumbai with ASN 65010, highlighted in yellow, and the VPC route table gets dynamic routes. Bottom row, the data plane: the VM 10.30.8.15 running the order service sends packets through the HA VPN tunnel to the Pune database at 172.16.4.20, shown in black. An arrow from the VPC route table to the VM shows the VM using those routes.](../images/gcp-cloud-router/1796026620556-388046585.png)

*Cloud Router agrees on routes. The tunnel carries the packets.*

- **Regional:** a Cloud Router lives in one region and one VPC network. Its BGP sessions use tunnels or attachments in that same region.
- **Managed and redundant:** Google runs the BGP software for you across its own infrastructure.
- **Billing:** Cloud Router is not billed on its own. You pay for the VPN tunnels or Interconnect attachments it works with.

---

## 4. Creating a Cloud Router and a BGP Session

Vihaan's HA VPN gateway and its two tunnels already exist (the Cloud VPN topic covers them). The tunnels were created with `--router=cr-mumbai`. Here is the routing part, one tunnel shown; tunnel 1 repeats it with `169.254.11.0/30`.

```bash
gcloud compute routers create cr-mumbai \
  --network=prod-vpc \
  --region=asia-south1 \
  --asn=65010

gcloud compute routers add-interface cr-mumbai \
  --interface-name=if-tunnel-0 \
  --vpn-tunnel=tunnel-0 \
  --ip-address=169.254.10.1 \
  --mask-length=30 \
  --region=asia-south1

gcloud compute routers add-bgp-peer cr-mumbai \
  --peer-name=pune-peer-0 \
  --interface=if-tunnel-0 \
  --peer-ip-address=169.254.10.2 \
  --peer-asn=65020 \
  --region=asia-south1
```

*Create the router, give it an interface on the tunnel with a link local address, then define the peer on the other end.*

The data centre team configures the mirror image on their router: local address `169.254.10.2`, neighbour `169.254.10.1`, remote ASN 65010. Then check the session.

```bash
gcloud compute routers get-status cr-mumbai \
  --region=asia-south1 \
  --flatten="result.bgpPeerStatus[]" \
  --format="table(result.bgpPeerStatus.name,result.bgpPeerStatus.state,result.bgpPeerStatus.status,result.bgpPeerStatus.numLearnedRoutes)"
```

On a working project with both tunnels configured, the output looks like this; your names and counts will differ.

```plaintext
NAME         STATE        STATUS  NUM_LEARNED_ROUTES
pune-peer-0  Established  UP      2
pune-peer-1  Established  UP      2
```

**Established** means the BGP session is up and routes are flowing. If you see *Idle* or *Active* instead, the session is not up: check the tunnel status, the link local addresses and the ASNs on both sides. To see which learned routes won and went into the VPC, flatten `bestRoutes` instead.

```bash
gcloud compute routers get-status cr-mumbai \
  --region=asia-south1 \
  --flatten="result.bestRoutes[]" \
  --format="table(result.bestRoutes.destRange,result.bestRoutes.nextHopIp,result.bestRoutes.priority)"
```

```plaintext
DEST_RANGE      NEXT_HOP_IP   PRIORITY
172.16.0.0/16   169.254.10.2  100
172.20.0.0/24   169.254.10.2  100
```

The same setup in Terraform, which is how Vihaan's team keeps it in Git. It assumes the network and tunnel resources are in the same configuration.

```hcl
resource "google_compute_router" "mumbai" {
  name    = "cr-mumbai"
  region  = "asia-south1"
  network = google_compute_network.prod.id

  bgp {
    asn = 65010
  }
}

resource "google_compute_router_interface" "tunnel0" {
  name       = "if-tunnel-0"
  router     = google_compute_router.mumbai.name
  region     = "asia-south1"
  ip_range   = "169.254.10.1/30"
  vpn_tunnel = google_compute_vpn_tunnel.tunnel0.name
}

resource "google_compute_router_peer" "pune0" {
  name                      = "pune-peer-0"
  router                    = google_compute_router.mumbai.name
  region                    = "asia-south1"
  interface                 = google_compute_router_interface.tunnel0.name
  peer_ip_address           = "169.254.10.2"
  peer_asn                  = 65020
  advertised_route_priority = 100
}
```

*Router, interface and peer are three separate resources, just like the three gcloud commands.*

---

## 5. Controlling What You Advertise

By default a Cloud Router uses **default advertisement mode**: it advertises the subnet ranges of its VPC. Which subnets depends on the VPC's **dynamic routing mode**.

| Setting | Option | What happens |
|---|---|---|
| Dynamic routing mode | Regional (default) | The router advertises subnets in its own region, and learned routes reach VMs in that region only |
| Dynamic routing mode | Global | The router advertises subnets in all regions, and learned routes reach VMs in every region |
| Advertisement mode | Default | Only VPC subnet ranges are advertised, and new subnets are picked up automatically |
| Advertisement mode | Custom | You choose groups such as all_subnets and add extra IP ranges |

Vihaan's team later added a GKE cluster in `asia-south2`, Delhi, which also needed the data centre. The fix was a single change on the VPC, not a new VPN.

```bash
gcloud compute networks update prod-vpc \
  --bgp-routing-mode=global
```

*Global mode lets one Cloud Router in Mumbai serve subnets in every region of the VPC.*

Custom mode is for cases like advertising a range that is not a subnet, such as a peered VPC's range or a summary route. Here the team keeps all subnets and adds one extra range.

```bash
gcloud compute routers update cr-mumbai \
  --region=asia-south1 \
  --advertisement-mode=custom \
  --set-advertisement-groups=all_subnets \
  --set-advertisement-ranges=10.40.0.0/16
```

*Custom mode with the all_subnets group keeps automatic subnet advertising and adds 10.40.0.0/16 on top.*

> **Note**
> 
> Switching to custom mode and forgetting `--set-advertisement-groups=all_subnets` stops advertising your subnets. The on premises side loses its routes back to Google Cloud the moment you press enter.

---

## 6. Route Priority and Failover

HA VPN gives two tunnels, and the 99.99% availability SLA needs both configured with BGP. The question is whether traffic uses both at once (active active) or one with the other on standby (active passive).

- **Advertised route priority:** the MED that Cloud Router sends to the peer. Lower is preferred. Set it per peer with `--advertised-route-priority`; the default base priority is 100.
- **Learned route priority:** the MED your peer sends becomes the route priority inside the VPC. In global mode, Google adds a region to region cost for routes used from other regions.
- **Failure detection:** BGP keepalives come every 20 seconds and the session drops after a 60 second hold time by default. BFD, if both sides enable it, notices a dead path in seconds.

```bash
gcloud compute routers update-bgp-peer cr-mumbai \
  --peer-name=pune-peer-1 \
  --advertised-route-priority=200 \
  --region=asia-south1
```

*Tunnel 1 now advertises at 200, so the data centre prefers tunnel 0 for traffic into Google Cloud.*

![Failover in two rows. Top row: both sessions are up on tunnel 0 and tunnel 1. The lowest priority wins, so tunnel 0 at 100 carries traffic, highlighted in yellow. Then tunnel 0 fails, detected by BFD or the hold timer. Bottom row: routes from the tunnel 0 peer are withdrawn, and tunnel 1 takes over because its route at 200 is now the best, shown in black.](../images/gcp-cloud-router/1796026621502-452697239.png)

*Active passive failover with no human involved. Priority picks the path, BGP removes dead routes.*

> 💡 **Both directions matter**
> 
> Advertised priority steers traffic coming into Google Cloud. Learned priority steers traffic going out to your data centre. For a clean active passive design, Vihaan's team set 200 on the standby peer in Cloud Router and asked the data centre router to send a higher MED on the standby tunnel too.

---

## 7. Vihaan's Network, Fixed Properly

Here is how the team moved from hand typed routes to dynamic routing in one maintenance window of 40 minutes.

1. **Build the new path beside the old one:** create an HA VPN gateway, two tunnels and `cr-mumbai` with ASN 65010.
2. **Bring up BGP:** add interfaces and peers in Google Cloud, configure the mirror sessions on the Hinjewadi router, and wait for *Established* on both.
3. **Compare routes:** confirm in `get-status` that 172.16.0.0/16 is learned and that both 10.30 subnets are advertised.
4. **Set priorities:** 100 on tunnel 0 and 200 on tunnel 1, on both sides.
5. **Delete the static routes:** the dynamic routes take over, and a quick ping from the order service VM to 172.16.4.20 proves it.
6. **Test failover:** shut tunnel 0 from the data centre side and watch traffic move to tunnel 1 within seconds with BFD enabled.

A month later a developer added another subnet for a returns service. The data centre router learned it on its own within a minute. Nobody opened a ticket, which was exactly the point.

---

## 8. Common Myths

**✅ Pros**

- Reality: Cloud Router only exchanges routes. Packets go through the tunnel or attachment.
- Reality: you need basic BGP terms, ASN, peer and MED, not a networking certification.
- Reality: one router can serve every region once the VPC uses global dynamic routing mode.
- Reality: Cloud NAT also needs a Cloud Router, even with no BGP sessions at all.

**❌ Cons**

- Myth: Cloud Router is a virtual machine that forwards your traffic.
- Myth: you must be a network engineer to configure BGP.
- Myth: every region needs its own VPN and its own Cloud Router.
- Myth: Cloud Router is only for VPN and Interconnect.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Same ASN on both sides | The BGP session never comes up | Pick a different private ASN for each side |
| Custom mode without all_subnets | Subnet routes vanish from the peer | Always add the all_subnets group unless you mean it |
| Looking for learned routes in gcloud compute routes list | Dynamic routes are not listed there, so they seem missing | Use routers get-status and its bestRoutes |
| Leaving the VPC in regional mode | VMs in other regions cannot reach on premises | Switch to global dynamic routing mode |
| Same priority on both tunnels by accident | Traffic splits when you wanted a standby | Set 100 and 200 on both sides of the design |

---

## 10. Interview Questions on This Topic

Cloud Router appears in Google Cloud network engineer interviews and in hybrid cloud rounds for DevOps roles.

| Question | What a strong answer includes |
|---|---|
| What does Cloud Router do? | Managed BGP for a VPC, learns and advertises routes, control plane only |
| Does traffic go through Cloud Router? | No, packets use the VPN tunnel or Interconnect attachment |
| Regional vs global dynamic routing? | Which regions' subnets are advertised and which VMs use learned routes |
| How do you build active passive HA VPN? | Different MED per peer, matching settings on premises, BFD for fast failover |
| Why might a BGP session be down? | Tunnel down, wrong link local IPs, ASN mismatch, firewall on the peer |

#### A weak answer and a strong one

> Cloud Router is a router in Google Cloud that routes traffic between networks.

> Cloud Router is a regional, managed BGP speaker. It learns on premises prefixes over HA VPN or Interconnect and installs them as dynamic routes, and it advertises our subnets back. It never forwards packets. At my last job we replaced static routes with it, set priorities 100 and 200 for active passive tunnels, and switched the VPC to global routing so a Delhi cluster could reach the data centre.

The weak answer gets the most important fact wrong. The strong one separates control plane from data plane and backs it up with a real design decision.

---

## 11. Try This Today

Practise in about 30 minutes on the Google Cloud free trial credit, then delete everything.

- **Free part:** create a custom mode VPC and run `gcloud compute routers create lab-cr --network=lab-vpc --region=asia-south1 --asn=65010`. Cloud Router on its own adds no charge.
- **Explore:** run `gcloud compute routers describe lab-cr --region=asia-south1`, switch it to custom mode with an extra range, and describe it again to see the change.
- **Full BGP lab:** build two VPCs in one project, an HA VPN gateway and a Cloud Router in each, with ASNs 65010 and 65020, and connect them. Tunnels are billed per hour, so finish within the hour on trial credit.
- **Then check:** run `get-status` on both routers and note the learned routes. Delete the tunnels, gateways, routers and VPCs when done.

---

## 12. Key Takeaways

- Cloud Router is a managed, regional BGP service that learns and advertises routes for a VPC.
- It is control plane only; packets flow through HA VPN tunnels or Interconnect attachments.
- Global dynamic routing mode lets one router serve every region in the VPC.
- Custom advertisement needs the all_subnets group unless you really want to hide subnets.
- Route priority, MED, decides active active or active passive, and both sides must agree.
- Next up is **Cloud NAT**, which uses a Cloud Router to give private VMs outbound internet access without public IP addresses.
