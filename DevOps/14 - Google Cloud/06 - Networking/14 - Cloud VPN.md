# Cloud VPN

*Google Cloud › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-vpn

Krishna was the network engineer at a pharmacy chain in Hyderabad with 620 stores. The stock database still ran in the company's own data centre, but the new order APIs ran on GKE in Google Cloud's Mumbai region. A single Classic VPN tunnel joined the two, with static routes typed by hand on both ends.

One Saturday morning the data centre's only internet provider did planned maintenance that nobody had told the IT team about. The tunnel dropped for 47 minutes. Stores could not check stock, about 9,000 orders queued up and the regional managers' WhatsApp group exploded. Two weeks earlier there had been a smaller outage of a different kind: a developer added a new GKE subnet, nobody added a static route for it on the data centre router, and the new service could not reach the database for two hours. Krishna needed a link that survived an ISP failure and learned routes on its own. That is what HA VPN with BGP gives you.

![Map of this topic. At the top is Cloud VPN. Below it are six parts: what Cloud VPN is, IPsec over the internet. HA VPN versus Classic, 99.99% versus 99.9%. Building HA VPN, with gcloud and Terraform. BGP with Cloud Router, routes learned, not typed. Peer side checks, ports, MTU and IKEv2. And interview questions, what they really ask.](../images/gcp-cloud-vpn/1796027064878-312768975.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud VPN Actually Is

> 💡 **In one line**
> 
> Cloud VPN is Google Cloud's managed IPsec VPN service that securely connects your on premises network, another cloud or another VPC to a Google Cloud VPC through encrypted tunnels that run over the public internet.

Your data travels over normal internet links, but inside IPsec tunnels, so it is encrypted and authenticated. On the Google side you never manage a VPN server. You create a gateway, tunnels and a Cloud Router, and Google runs the rest.

Cloud VPN is the quickest and cheapest way to join a data centre to a VPC. You need only a VPN capable router or firewall with a public IP. The trade off is that the internet path decides your latency and throughput. Each tunnel carries up to about 3 Gbps depending on packet size, and you add tunnels for more. When you need guaranteed bandwidth, the next topic, Cloud Interconnect, is the answer.

---

## 2. HA VPN vs Classic VPN

Google Cloud has two kinds of VPN gateway. For new work, the choice is almost always HA VPN.

|  | HA VPN | Classic VPN |
|---|---|---|
| Gateway interfaces | Two, each with its own external IP | One external IP |
| Availability SLA | 99.99% with the right tunnel setup | 99.9% |
| Routing | Dynamic only, BGP through Cloud Router | Static routes, route based or policy based |
| Failover | Automatic, BGP moves traffic to the other tunnel | Manual or limited |
| Google's recommendation | Use for all new connections | Legacy, keep only where needed |
| Typical peer | Router or firewall with one or two public IPs | Older devices that cannot run BGP |

The 99.99% SLA needs tunnels from **both** HA VPN interfaces. A gateway with only one tunnel is still HA VPN on paper, but it has no second path when that tunnel fails.

---

## 3. The Building Blocks

- **HA VPN gateway:** a regional resource in your VPC with two interfaces, 0 and 1, each with its own Google owned external IP.
- **External VPN gateway:** a resource that describes the peer side: its public IPs and redundancy type, such as `TWO_IPS_REDUNDANCY`.
- **VPN tunnel:** one IPsec tunnel between one HA VPN interface and one peer interface, with IKEv2 and a shared secret.
- **Cloud Router:** Google's managed BGP speaker. It does not carry traffic. It exchanges routes with the peer over each tunnel.
- **BGP session:** runs on link local addresses from 169.254.0.0/16, one /30 per tunnel, between Cloud Router and the peer router.

![Architecture of Krishna's HA VPN. At the top, the Hyderabad data centre router with ASN 65020 connects to ISP link 1 at 203.0.113.10 and ISP link 2 at 198.51.100.20. Each link carries one tunnel, tunnel-0 and tunnel-1, to the HA VPN gateway with interfaces 0 and 1, highlighted in yellow. Below it the gateway feeds the Cloud Router with ASN 65010 running BGP, also yellow, which serves prod-vpc with GKE and VMs, shown in black.](../images/gcp-cloud-vpn/1796027066480-499619378.png)

*Two ISP links, two tunnels, one gateway with two interfaces and BGP on both. Either link can fail without an outage.*

---

## 4. Building HA VPN Step by Step

These are the commands Krishna ran in the `asia-south1` region. The peer IPs come from the data centre's two ISP links.

```bash
gcloud compute vpn-gateways create ha-vpn-gw \
  --network=prod-vpc \
  --region=asia-south1 \
  --stack-type=IPV4_ONLY

gcloud compute external-vpn-gateways create onprem-gw \
  --interfaces=0=203.0.113.10,1=198.51.100.20

gcloud compute routers create vpn-router \
  --region=asia-south1 \
  --network=prod-vpc \
  --asn=65010
```

*Create the HA VPN gateway, describe the peer with its two public IPs, and create a Cloud Router with a private ASN.*

Next come the two tunnels. Never type the shared secret on the command line where it lands in shell history. Krishna kept both secrets in Secret Manager.

```bash
for i in 0 1; do
  gcloud compute vpn-tunnels create "tunnel-${i}" \
    --region=asia-south1 \
    --vpn-gateway=ha-vpn-gw \
    --interface="${i}" \
    --peer-external-gateway=onprem-gw \
    --peer-external-gateway-interface="${i}" \
    --ike-version=2 \
    --shared-secret="$(gcloud secrets versions access latest --secret="vpn-psk-${i}")" \
    --router=vpn-router
done
```

*One tunnel from each HA VPN interface to the matching peer interface.*

The same setup in Terraform keeps it reviewable. Tunnel 1 mirrors tunnel 0 with interface 1, and the router interfaces and BGP peers use `google_compute_router_interface` and `google_compute_router_peer`.

```hcl
variable "psk_tunnel0" {
  type      = string
  sensitive = true
}

resource "google_compute_ha_vpn_gateway" "gw" {
  name    = "ha-vpn-gw"
  region  = "asia-south1"
  network = "prod-vpc"
}

resource "google_compute_external_vpn_gateway" "onprem" {
  name            = "onprem-gw"
  redundancy_type = "TWO_IPS_REDUNDANCY"
  interface {
    id         = 0
    ip_address = "203.0.113.10"
  }
  interface {
    id         = 1
    ip_address = "198.51.100.20"
  }
}

resource "google_compute_router" "vpn" {
  name    = "vpn-router"
  region  = "asia-south1"
  network = "prod-vpc"
  bgp {
    asn = 65010
  }
}

resource "google_compute_vpn_tunnel" "t0" {
  name                            = "tunnel-0"
  region                          = "asia-south1"
  vpn_gateway                     = google_compute_ha_vpn_gateway.gw.id
  vpn_gateway_interface           = 0
  peer_external_gateway           = google_compute_external_vpn_gateway.onprem.id
  peer_external_gateway_interface = 0
  ike_version                     = 2
  shared_secret                   = var.psk_tunnel0
  router                          = google_compute_router.vpn.id
}
```

---

## 5. BGP with Cloud Router

Tunnels alone carry nothing useful until routes exist. Each tunnel gets a router interface with a link local address and a BGP peer that points at the data centre router.

```bash
gcloud compute routers add-interface vpn-router \
  --region=asia-south1 \
  --interface-name=if-tunnel-0 \
  --vpn-tunnel=tunnel-0 \
  --ip-address=169.254.10.1 \
  --mask-length=30

gcloud compute routers add-bgp-peer vpn-router \
  --region=asia-south1 \
  --peer-name=onprem-peer-0 \
  --interface=if-tunnel-0 \
  --peer-ip-address=169.254.10.2 \
  --peer-asn=65020
```

*Repeat for tunnel-1 with 169.254.20.1 and 169.254.20.2. The data centre router uses the .2 address on each /30.*

Once the data centre side is configured, check both layers. The outputs below are from Krishna's project; your names and counts will differ.

```bash
gcloud compute vpn-tunnels list \
  --filter="region:asia-south1" \
  --format="table(name,status,peerIp)"

gcloud compute routers get-status vpn-router \
  --region=asia-south1 \
  --flatten="result.bgpPeerStatus[]" \
  --format="table(result.bgpPeerStatus.name,result.bgpPeerStatus.status,result.bgpPeerStatus.numLearnedRoutes)"
```

```plaintext
NAME      STATUS       PEER_IP
tunnel-0  ESTABLISHED  203.0.113.10
tunnel-1  ESTABLISHED  198.51.100.20

NAME           STATUS  NUM_LEARNED_ROUTES
onprem-peer-0  UP      3
onprem-peer-1  UP      3
```

`ESTABLISHED` means IPsec is up. `UP` means BGP is talking. Both peers learned the same three data centre prefixes, so either tunnel can carry the traffic. By default Cloud Router also advertises every subnet in the VPC, so a new GKE subnet reaches the data centre with no manual route at all.

![Failover sequence. Top row: both tunnels are UP and traffic uses both. ISP link 1 fails, shown in grey, and tunnel-0 goes down. The BGP hold timer ends, highlighted in yellow, and peer 0 is marked down. Second row: the routes learned through tunnel-0 are withdrawn so only tunnel-1 routes are left, and traffic moves to tunnel-1, shown in black, so stores keep syncing.](../images/gcp-cloud-vpn/1796027067399-491041817.png)

*No human is involved. BGP notices the dead path and traffic shifts within about a minute.*

---

## 6. The Peer Side and Common Checks

Most VPN problems live on the on premises device, not in Google Cloud. Before a cutover, Krishna walked the data centre team through this list.

- **Firewall:** allow UDP 500 and UDP 4500 plus ESP (IP protocol 50) between the peer public IPs and the HA VPN interface IPs.
- **IKE:** use IKEv2 with ciphers from Google's supported list, and the exact shared secret for each tunnel.
- **BGP:** peer ASN 65010, link local addresses matching the Cloud Router interfaces, and advertise only the prefixes Google Cloud should reach.
- **MTU:** Cloud VPN uses an MTU of 1460 bytes, so set the peer tunnel MTU to match or clamp TCP MSS, or large packets fragment and some apps hang.
- **Overlap:** on premises ranges must not overlap with VPC subnet ranges, or routes conflict.

> **Note**
> 
> If a tunnel shows ESTABLISHED but BGP stays DOWN, the problem is almost always a mismatched link local address or ASN, or a firewall on the peer blocking BGP on TCP 179 inside the tunnel.

---

## 7. Krishna's Network, Done Properly

1. **Second ISP:** the data centre added a second internet link from a different provider.
2. **Build HA VPN:** gateway, external gateway with `TWO_IPS_REDUNDANCY`, Cloud Router and two IKEv2 tunnels.
3. **Turn on BGP:** one session per tunnel; both showed `UP` with three learned routes.
4. **Run in parallel:** the Classic VPN stayed up for a week while its static routes were given a lower priority than the new BGP routes.
5. **Test failure on purpose:** during a Sunday window the team unplugged ISP link 1. Stock sync paused for about 40 seconds and resumed on tunnel-1.
6. **Retire the old tunnel:** the Classic VPN and every static route were deleted.

> 💡 **What changed**
> 
> The connection stopped depending on a single ISP and on people remembering to type routes. BGP now learns new subnets on both sides and moves traffic when a path dies, which removed both kinds of outage Krishna had seen.

Three months later the first ISP had an unplanned fibre cut near Gachibowli. Nobody in the stores noticed.

---

## 8. Common Myths

**✅ Pros**

- Reality: traffic is encrypted with IPsec, so using the public internet is safe for most workloads.
- Reality: HA VPN with tunnels on both interfaces gives a 99.99% SLA.
- Reality: Cloud VPN also connects two VPCs or another cloud, not only a data centre.
- Reality: Cloud Router only exchanges routes; packets never pass through it.

**❌ Cons**

- Myth: anything over the internet is unsafe for production data.
- Myth: VPN is always a single point of failure.
- Myth: Cloud VPN is only for connecting an office.
- Myth: all VPN traffic flows through the Cloud Router.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Only one tunnel on an HA VPN gateway | No SLA and no failover | Create tunnels from both interfaces 0 and 1 |
| Shared secret typed in the shell | Secret ends up in shell history and logs | Read it from Secret Manager or a sensitive variable |
| Ignoring MTU | Small requests work, big ones hang | Match 1460 MTU or clamp TCP MSS |
| Overlapping on premises and VPC ranges | Routes conflict and traffic goes the wrong way | Plan non overlapping ranges before connecting |
| Never testing failover | The second tunnel is broken when it is needed | Disable one path in a planned window and watch BGP |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| HA VPN vs Classic VPN? | Two interfaces vs one, 99.99% vs 99.9%, BGP vs static routes |
| What does Cloud Router do? | Runs BGP, learns and advertises routes, never carries data traffic |
| How does failover work? | BGP hold timer expires, routes withdrawn, traffic moves to the other tunnel |
| Tunnel ESTABLISHED, BGP DOWN. Why? | Wrong link local IP or ASN, TCP 179 blocked, peer not configured |
| When is VPN not enough? | Need for steady high bandwidth or lower latency points to Cloud Interconnect |

#### A weak answer and a strong one

> Cloud VPN connects on premises to GCP securely using a VPN.

> Cloud VPN builds IPsec tunnels over the internet. I use HA VPN, which has two interfaces, and I create a tunnel from each to the peer so we get the 99.99% SLA. Cloud Router runs BGP on each tunnel, so new subnets are learned automatically and traffic fails over when a path dies. I keep shared secrets in Secret Manager and set MTU to 1460. We moved a pharmacy chain off a single Classic VPN tunnel this way and tested failover by unplugging one ISP.

---

## 11. Try This Today

You can practise HA VPN without any on premises hardware by connecting two VPCs in the same project. Use the free trial credit and delete everything within an hour, because tunnels are billed per hour.

- **Create two VPCs:** `vpc-a` with 10.1.0.0/24 and `vpc-b` with 10.2.0.0/24, in one region.
- **Create two HA VPN gateways:** one in each VPC, plus a Cloud Router in each with ASNs 65001 and 65002.
- **Create four tunnels:** two from each gateway, using `--peer-gcp-gateway` instead of an external gateway.
- **Add BGP:** router interfaces and peers on 169.254.x.x /30 ranges, then check `get-status` for UP.
- **Test:** ping a VM in vpc-b from vpc-a, delete one tunnel and confirm ping still works.

---

## 12. Key Takeaways

- Cloud VPN connects networks to a VPC through IPsec tunnels over the internet.
- HA VPN has two interfaces and gives 99.99% when both have tunnels; Classic VPN is legacy.
- Cloud Router runs BGP so routes are learned automatically and failover needs no human.
- Check UDP 500, UDP 4500, ESP, IKEv2, ASNs, link local addresses and a 1460 MTU on the peer.
- Keep shared secrets out of shell history and test failover before you need it.
- Next up is **Cloud Interconnect**, which gives you a private, high bandwidth physical connection to Google when an internet based VPN is no longer enough.
