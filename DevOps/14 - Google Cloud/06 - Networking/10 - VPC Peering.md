# VPC Peering

*Google Cloud › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-vpc-peering

Charvi was the platform engineer at an edtech company in Pune with about 2.4 lakh active students. The production apps lived in one Google Cloud project, `learnkart-prod`, and the data team had its own project, `learnkart-analytics`, with a separate VPC. Every night the data team copied around 180 GB from a PostgreSQL read replica in production into their batch VMs to build the next morning's progress dashboards.

Because the two VPCs could not talk privately, the replica had an external IP, and port 5432 was open to six public IPs belonging to the analytics VMs. Whenever the data team recreated a VM, its ephemeral IP changed and the nightly job failed. That happened three times in October, and each time teachers opened stale dashboards at 8 AM. Then a security review flagged the public database port as a high risk finding with a 30 day deadline. Charvi needed the two networks to talk over internal IPs, without moving either team into the other's project. VPC Network Peering was the fix.

![Map of this topic. At the top is VPC Peering. Below it are six parts: what peering is, internal IPs across VPCs. Rules that bite, not transitive and no overlap. How routes are shared, subnet and custom routes. Reaching on premises, export and import routes. Building it, with gcloud and Terraform. And interview questions, what they really ask.](../images/gcp-vpc-peering/1796034439076-148410215.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VPC Peering Actually Is

> 💡 **In one line**
> 
> VPC Network Peering joins two VPC networks, in the same project, different projects or even different organisations, so that resources in both can reach each other on internal IP addresses, with traffic staying on Google's network and never touching the public internet.

Google's product name is **VPC Network Peering**. Once two networks are peered, a VM in one can open a connection to the internal IP of a VM, an internal load balancer or a GKE pod in the other, as if the two networks were one. There is no gateway, no VPN tunnel and no extra hop in the path.

Each network stays separately owned. The production team keeps its own firewall rules, routes and IAM. The data team keeps theirs. Peering only shares routes, and only the ones each side agrees to share.

> Peering is a handshake between two networks. Both sides must reach out, and either side can let go at any time.

---

## 2. How Peering Works Under the Hood

A VPC on Google Cloud is a software defined network spread across all regions. When you peer two networks, Google's control plane copies routes from one network's routing table into the other's. The data path is the same Andromeda network that carries traffic inside one VPC, so latency and throughput between peered VMs match traffic inside a single network.

![Three VPC networks stacked top to bottom. At the top is prod-vpc, 10.10.0.0/16, with its own firewall. A two way arrow labelled peering: subnet routes joins it to analytics-vpc, 10.20.0.0/16, with its own firewall, highlighted in yellow. Another two way arrow labelled peering: subnet routes joins analytics-vpc to partner-vpc, 10.30.0.0/16, in grey. A dotted arrow from prod-vpc to partner-vpc is labelled no route, not transitive.](../images/gcp-vpc-peering/1796034439886-372253200.png)

*Each peering is a direct pair. prod-vpc cannot reach partner-vpc through analytics-vpc.*

- **Subnet routes:** every subnet range with a private IPv4 address is always exchanged. You cannot turn this off for private ranges.
- **Custom routes:** static routes and dynamic routes learned by Cloud Router from VPN or Interconnect. These are exchanged only when one side exports and the other side imports.
- **Default route:** the route to the internet, `0.0.0.0/0` through the default internet gateway, is never exchanged.
- **Firewall rules:** never exchanged. Each network checks its own ingress rules for traffic arriving from the peer.

---

## 3. The Rules That Bite

Most peering trouble comes from a handful of rules. Learn these before your first peering request, not after.

| Rule | What it means in practice |
|---|---|
| Not transitive | If A peers with B and B peers with C, A still cannot reach C. You need a direct A to C peering. |
| No overlapping subnets | Peering fails if any subnet range overlaps. Two auto mode VPCs can never peer, because both use 10.128.0.0/9. |
| Both sides must create it | The peering stays INACTIVE until the other network creates a matching peering back. |
| Firewalls stay separate | The receiving network needs an ingress rule that allows the peer's ranges. |
| No tags across the peer | Network tags and service accounts from the other network cannot be used in your firewall rules. Use source IP ranges. |
| Internal DNS is not shared | Compute Engine internal DNS names do not resolve across a peering. Use Cloud DNS private zones or DNS peering. |
| Limits apply | A network can have 25 peering connections by default, and peered networks share some limits as a peering group. |

> **Note**
> 
> Cloud SQL with a private IP uses a peering too. Private services access creates a peering called `servicenetworking-googleapis-com` between your VPC and a Google managed network. Because peering is not transitive, a third VPC peered with yours cannot reach that Cloud SQL instance.

---

## 4. Creating a Peering: gcloud and Terraform

Charvi's two networks were `prod-vpc` with `10.10.0.0/16` and `analytics-vpc` with `10.20.0.0/16`, both custom mode, so nothing overlapped. Each side needs the Compute Network Admin role (`roles/compute.networkAdmin`) on its own network only.

![Peering setup in two rows. First row, left to right: the prod side creates the peering called prod-to-analytics. The state is INACTIVE, waiting for the peer, in grey. The analytics side creates analytics-to-prod. Second row: the state becomes ACTIVE and subnet routes are exchanged, in yellow. The firewall allows 10.20.0.0/16 on port 5432, in yellow. Finally traffic flows on internal IPs, shown in black.](../images/gcp-vpc-peering/1796034440567-846480564.png)

*Peering becomes ACTIVE only after both sides create it, and traffic flows only after a firewall rule allows it.*

#### Side one, in the production project

```bash
gcloud compute networks peerings create prod-to-analytics \
  --project=learnkart-prod \
  --network=prod-vpc \
  --peer-project=learnkart-analytics \
  --peer-network=analytics-vpc
```

*`--network` is your own VPC. `--peer-project` and `--peer-network` name the other side.*

```bash
gcloud compute networks peerings list --project=learnkart-prod --network=prod-vpc
```

Run right after the first side, the list shows the peering waiting. The output below is trimmed to the useful columns; your timestamps will differ.

```plaintext
NAME               NETWORK   PEER_PROJECT         PEER_NETWORK   STATE     STATE_DETAILS
prod-to-analytics  prod-vpc  learnkart-analytics  analytics-vpc  INACTIVE  [2026-11-12T10:41:22.118-08:00]: Waiting for peer network to connect.
```

#### Side two, in the analytics project

```bash
gcloud compute networks peerings create analytics-to-prod \
  --project=learnkart-analytics \
  --network=analytics-vpc \
  --peer-project=learnkart-prod \
  --peer-network=prod-vpc
```

```plaintext
NAME               NETWORK   PEER_PROJECT         PEER_NETWORK   STATE   STATE_DETAILS
prod-to-analytics  prod-vpc  learnkart-analytics  analytics-vpc  ACTIVE  [2026-11-12T10:44:07.532-08:00]: Connected.
```

#### See which routes came across

```bash
gcloud compute networks peerings list-routes prod-to-analytics \
  --project=learnkart-prod \
  --network=prod-vpc \
  --region=asia-south1 \
  --direction=INCOMING
```

*`INCOMING` shows routes the peer sends you. `OUTGOING` shows what you send.*

```plaintext
DEST_RANGE      TYPE                  NEXT_HOP_REGION  PRIORITY  STATUS
10.20.0.0/20    SUBNET_PEERING_ROUTE  asia-south1      0         accepted
10.20.16.0/20   SUBNET_PEERING_ROUTE  asia-south2      0         accepted
```

#### The same peering in Terraform

In Terraform each side is its own `google_compute_network_peering` resource. The `depends_on` makes Terraform create them one after the other, which avoids a race when both are created in the same run.

```hcl
data "google_compute_network" "prod" {
  name    = "prod-vpc"
  project = "learnkart-prod"
}

data "google_compute_network" "analytics" {
  name    = "analytics-vpc"
  project = "learnkart-analytics"
}

resource "google_compute_network_peering" "prod_to_analytics" {
  name                 = "prod-to-analytics"
  network              = data.google_compute_network.prod.self_link
  peer_network         = data.google_compute_network.analytics.self_link
  export_custom_routes = true
  import_custom_routes = false
}

resource "google_compute_network_peering" "analytics_to_prod" {
  name                 = "analytics-to-prod"
  network              = data.google_compute_network.analytics.self_link
  peer_network         = data.google_compute_network.prod.self_link
  export_custom_routes = false
  import_custom_routes = true

  depends_on = [google_compute_network_peering.prod_to_analytics]
}
```

*Both peerings in one config. The custom route flags are explained in the next section.*

---

## 5. Custom Routes and Reaching On Premises

A month later the data team also needed sales data from an ERP server in the Pune office. That office already had an HA VPN tunnel into `prod-vpc`, with Cloud Router learning `192.168.0.0/16` over BGP. Those are dynamic routes, so peering does not share them by default.

```bash
gcloud compute networks peerings update prod-to-analytics \
  --project=learnkart-prod --network=prod-vpc --export-custom-routes

gcloud compute networks peerings update analytics-to-prod \
  --project=learnkart-analytics --network=analytics-vpc --import-custom-routes
```

*Production exports its custom routes, analytics imports them. Both flags are needed.*

That fixes the path from Google Cloud to the office. The office router also needs a route back to `10.20.0.0/16`. Cloud Router advertises only its own VPC's subnets by default, so Charvi added the peer range as a custom advertisement.

```bash
gcloud compute routers update prod-router \
  --project=learnkart-prod \
  --region=asia-south1 \
  --advertisement-mode=CUSTOM \
  --set-advertisement-groups=ALL_SUBNETS \
  --set-advertisement-ranges=10.20.0.0/16
```

*`ALL_SUBNETS` keeps advertising prod-vpc's own subnets. The extra range adds the analytics network.*

This is the one place peering looks transitive, but it is not. The analytics VMs use prod-vpc's VPN tunnel because routes were explicitly exported, imported and advertised. Nothing travels through a VM in prod-vpc.

---

## 6. Peering Compared With Other Ways to Connect

Peering is one of several ways to join networks on Google Cloud. Picking the right one saves a painful redesign later.

| Option | Best for | Watch out for |
|---|---|---|
| VPC Network Peering | Two VPCs owned by different teams or companies that need full internal reach | Not transitive, no overlapping ranges, separate firewalls |
| Shared VPC | Many projects in one organisation using one central network | Needs an organisation and a host project with central control |
| Private Service Connect | Exposing one service to consumers, even with overlapping IPs | Gives access to a service, not a whole network |
| Cloud VPN between VPCs | Transitive routing through a hub, or encrypted links | Bandwidth per tunnel and extra cost per tunnel hour |
| Network Connectivity Center | Hub and spoke designs joining many VPCs | More moving parts to learn and pay for |

> 💡 **Which one would you pick?**
> 
> Charvi's company had two projects, two teams and no overlapping ranges, and the data team needed reach to several production endpoints. That is the textbook case for peering. If ten more product teams later needed the same production network, Shared VPC would be the cleaner design.

---

## 7. Charvi's Migration, Done Properly

Here is the order Charvi followed, with the replica kept online the whole time. The whole change took one evening.

1. **Check ranges:** `gcloud compute networks subnets list --network=analytics-vpc` on both sides confirmed no overlap.
2. **Create both peerings:** prod side first, then analytics side, and confirm `ACTIVE` with `peerings list`.
3. **Open the firewall on the receiving side:** allow only the analytics range on port 5432 to the replica's tag.
4. **Test from an analytics VM:** connect to the replica's internal IP before touching the job.
5. **Switch the job:** change the connection string from the external IP to `10.10.2.15`.
6. **Close the old path:** delete the public 5432 rule and remove the replica's external IP.

```bash
gcloud compute firewall-rules create allow-analytics-to-pg \
  --project=learnkart-prod \
  --network=prod-vpc \
  --direction=INGRESS \
  --action=ALLOW \
  --rules=tcp:5432 \
  --source-ranges=10.20.0.0/16 \
  --target-tags=pg-replica
```

*The source is an IP range because tags from analytics-vpc mean nothing inside prod-vpc.*

```bash
nc -zv 10.10.2.15 5432
```

*Run from a batch VM in analytics-vpc.*

On a Debian 12 VM with the OpenBSD netcat package the output looks like this:

```plaintext
Connection to 10.10.2.15 5432 port [tcp/postgresql] succeeded!
```

The next night the export finished in 34 minutes instead of 52, and it ran clean every night for the rest of the quarter. The security finding was closed with a screenshot showing no external IP on the replica. Recreating analytics VMs no longer mattered, because the firewall trusted the whole analytics range rather than individual public IPs.

---

## 8. Common Myths

**✅ Pros**

- Reality: peered traffic stays on Google's network and has the same latency and throughput as traffic inside one VPC.
- Reality: each network keeps its own firewall, so you still decide exactly what the peer may reach.
- Reality: peering works across projects and across organisations, as long as both admins create their side.
- Reality: peering is not transitive. Two hops of peering never give you a path.

**❌ Cons**

- Myth: peering is a VPN, so it adds encryption overhead and a slower path.
- Myth: once peered, the other team can reach everything in your network.
- Myth: you can only peer networks inside the same project.
- Myth: if A peers with B and B with C, then A can reach C.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Creating only one side | The peering sits INACTIVE and nothing connects | Ask the other admin to create the matching peering and check for ACTIVE |
| Using auto mode VPCs | Both use 10.128.0.0/9, so peering is refused | Use custom mode VPCs with a planned IP range per team |
| Using source tags from the peer | The firewall rule never matches peer traffic | Use the peer's subnet ranges as source ranges |
| Expecting hub routing | A spoke cannot reach another spoke through a hub VPC | Peer directly, or use Network Connectivity Center or VPN |
| Exporting custom routes without import | On premises routes never appear in the peer | Export on one side and import on the other |
| Relying on VM DNS names | Names like app-1.c.project.internal do not resolve | Use Cloud DNS private zones visible to both networks |

---

## 10. Interview Questions on This Topic

Peering questions show up in most Google Cloud networking rounds, usually as a design problem.

| Question | What a strong answer includes |
|---|---|
| What is VPC Network Peering? | Internal IP reach between two VPCs, across projects or orgs, on Google's network |
| Is peering transitive? | No. A to B and B to C does not give A to C; name alternatives |
| Why did my peering stay INACTIVE? | The other side has not created its peering yet |
| Which routes are exchanged? | Private subnet routes always; custom routes only with export and import; never the default route |
| Peering or Shared VPC? | Peering for separate owners; Shared VPC for central control across many projects |

#### A weak answer and a strong one

> VPC peering connects two VPCs so they can talk to each other privately.

> VPC Network Peering joins two VPCs so they reach each other on internal IPs over Google's network. Both sides must create the peering, subnet ranges cannot overlap and each side keeps its own firewall. It is not transitive, and custom routes from VPN move across only with export and import. I used it to remove a public PostgreSQL port between our production and analytics projects.

The second answer names the rules that cause real outages and ends with a concrete project, which gives the interviewer an easy follow up.

---

## 11. Try This Today

This exercise fits in the free trial credit and costs almost nothing if you delete everything within an hour.

- **Create two networks:** `gcloud compute networks create net-a --subnet-mode=custom` and the same for `net-b`, with subnets `10.1.0.0/24` and `10.2.0.0/24` in `asia-south1`.
- **Add two small VMs:** one `e2-micro` in each subnet, with no external IP.
- **Peer them:** create the peering on net-a, list it and see INACTIVE, then create it on net-b and see ACTIVE.
- **Test and break it:** allow ICMP from the peer range, ping across, then delete the firewall rule and watch the ping fail while the peering stays ACTIVE.
- **Clean up:** delete the VMs, peerings, firewall rules, subnets and networks.

---

## 12. Key Takeaways

- VPC Network Peering gives two VPCs internal IP reach on Google's network, across projects and organisations.
- Both sides must create the peering; until then it stays INACTIVE.
- Private subnet routes are always shared, custom routes only with export and import, and the default route never.
- Peering is not transitive, subnets cannot overlap, and each network keeps its own firewall rules.
- Use source IP ranges, not tags, in firewall rules for peer traffic.
- Next up is **Shared VPC**, which lets many projects in one organisation use a single centrally managed network.
