# VPC

*Google Cloud › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-vpc

Sia joined a direct to consumer fashion brand in Jaipur as its first platform engineer. The company sold kurtas and sarees online to about 80,000 customers a month, and everything ran on 14 VMs in Google Cloud. In the first week Sia opened the VPC page and found what many young companies have: every VM sat in the `default` network, every VM had a public IP, and a firewall rule named `allow-all-temp` opened every port to the whole internet. Someone had added it during a late night debugging session a year earlier and nobody had removed it.

Two weeks later the Redis VM that held shopping carts was wiped by an automated bot that scanned the internet for open port 6379. About 6,000 carts vanished on a Sunday, and support spent three days answering angry messages. The SSH logs told a worse story: over 2,000 password guesses an hour against port 22. The founders asked Sia for one thing: *a network where only what we choose can reach our servers*. That meant learning how a Google Cloud VPC really works and building one properly.

![Map of this topic. At the top is VPC. Below it are six parts: what a VPC is, one global network. Auto vs custom, pick custom for prod. Building one, with networks, subnets and NAT. Firewall rules, stateful and targeted. Sia's rebuild, with gcloud and Terraform. And interview questions, what they really ask.](../images/gcp-vpc/1796026736015-980549667.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a VPC Is in Google Cloud

> 💡 **In one line**
> 
> A Virtual Private Cloud (VPC) network is a private, software defined network inside Google's infrastructure that connects your VMs, GKE nodes and other resources, with your own IP ranges, routes and firewall rules.

The one fact that surprises people coming from AWS is scope. In Google Cloud a **VPC network is global**. A single VPC can have subnets in Mumbai, Delhi and Singapore, and VMs in all of them talk over private IPs on Google's backbone with no extra setup. **Subnets are regional**, and each VM lives in one zone inside its subnet's region.

- **Network:** the global container. It holds routes and firewall rules that apply across every region.
- **Subnet:** a regional IP range such as `10.10.0.0/24` in `asia-south1`. A subnet spans all zones of its region.
- **Routes:** tell packets where to go. Every subnet gets a route automatically, and there is a default route to the internet.
- **Firewall rules:** decide which traffic is allowed into and out of each VM.

A VPC belongs to one project, but larger companies often use **Shared VPC**, where one host project owns the network and several service projects place their VMs in it. That keeps network control with the platform team.

---

## 2. Auto Mode vs Custom Mode

When you create a VPC you choose how subnets are created. This choice matters more than it looks.

|  | Auto mode | Custom mode |
|---|---|---|
| Subnets | One per region, created for you | Only the ones you create |
| IP ranges | Fixed blocks from 10.128.0.0/9 | Any valid range you plan |
| New Google regions | Get a subnet automatically | Nothing changes until you add one |
| Peering and VPN | Every auto VPC uses the same ranges, so overlaps are common | You plan ranges that never overlap |
| Good for | Quick experiments | Production |
| Switching | Can be converted to custom, one way only | Cannot go back to auto |

The `default` network in every new project is an auto mode VPC. It also comes with four firewall rules: `default-allow-internal`, `default-allow-ssh`, `default-allow-rdp` and `default-allow-icmp`. The SSH and RDP rules accept traffic from `0.0.0.0/0`, which is exactly how Sia's servers ended up facing 2,000 guesses an hour.

> **Note**
> 
> Many organisations block default network creation with the organisation policy constraint compute.skipDefaultNetworkCreation, so new projects start with no network at all.

---

## 3. What Lives Inside a VPC

Here is the network Sia designed: one global VPC, a subnet in Mumbai for the live shop and a small subnet in Delhi for standby servers.

![Structure of Sia's VPC from top to bottom: routes and firewall rules, defined once and VPC wide, shown in grey, point to shop-vpc, a global custom mode network shown in black. Under shop-vpc are two subnets in yellow: app-mumbai in asia-south1 with 10.10.0.0/24, and app-delhi in asia-south2 with 10.20.0.0/24. Under app-mumbai are the web VMs across zones a, b and c. Under app-delhi are the standby VMs in zone a.](../images/gcp-vpc/1796026736789-154916209.png)

*One network spans regions. Subnets are regional, and rules apply to the whole VPC.*

Routes and firewall rules are attached to the network, not to a subnet. That is different from AWS, where security groups and route tables are tied to instances and subnets. In Google Cloud you decide which VMs a rule touches using **network tags** or **service accounts** as targets.

---

## 4. Building a Custom VPC with gcloud

Sia built the new network beside the old one, so the shop kept running while the move happened. The project is `jaipur-shop-prod`.

```bash
gcloud compute networks create shop-vpc \
  --subnet-mode=custom \
  --bgp-routing-mode=regional

gcloud compute networks subnets create app-mumbai \
  --network=shop-vpc \
  --region=asia-south1 \
  --range=10.10.0.0/24 \
  --enable-private-ip-google-access

gcloud compute networks subnets create app-delhi \
  --network=shop-vpc \
  --region=asia-south2 \
  --range=10.20.0.0/24 \
  --enable-private-ip-google-access
```

*A custom mode VPC with two regional subnets. Private Google Access lets VMs without public IPs reach Google APIs such as Cloud Storage.*

The first command prints something like this, followed by a reminder that instances will not be reachable until you create firewall rules:

```plaintext
Created [https://www.googleapis.com/compute/v1/projects/jaipur-shop-prod/global/networks/shop-vpc].
NAME      SUBNET_MODE  BGP_ROUTING_MODE  IPV4_RANGE  GATEWAY_IPV4
shop-vpc  CUSTOM       REGIONAL
```

Notice that the network itself has no IP range. In a custom VPC the ranges live only on subnets.

#### Outbound internet without public IPs

Sia removed public IPs from every VM. Servers still needed to download packages, so a Cloud Router and Cloud NAT gateway give them outbound access while blocking anything that tries to connect in.

```bash
gcloud compute routers create shop-router \
  --network=shop-vpc \
  --region=asia-south1

gcloud compute routers nats create shop-nat \
  --router=shop-router \
  --region=asia-south1 \
  --auto-allocate-nat-external-ips \
  --nat-all-subnet-ip-ranges
```

*Cloud NAT is regional, so the Delhi subnet would need its own router and NAT gateway.*

---

## 5. Firewall Rules That Actually Protect You

Every VPC starts with two hidden **implied rules** at the lowest priority, 65535: allow all egress, and deny all ingress. So a brand new custom VPC blocks every incoming connection until you allow it. That is the safe default Sia wanted.

```bash
gcloud compute firewall-rules create shop-allow-iap-ssh \
  --network=shop-vpc \
  --direction=INGRESS \
  --action=ALLOW \
  --rules=tcp:22 \
  --source-ranges=35.235.240.0/20 \
  --target-tags=ssh

gcloud compute firewall-rules create shop-allow-internal \
  --network=shop-vpc \
  --direction=INGRESS \
  --action=ALLOW \
  --rules=tcp,udp,icmp \
  --source-ranges=10.10.0.0/24,10.20.0.0/24

gcloud compute firewall-rules create shop-allow-lb-hc \
  --network=shop-vpc \
  --direction=INGRESS \
  --action=ALLOW \
  --rules=tcp:80 \
  --source-ranges=35.191.0.0/16,130.211.0.0/22 \
  --target-tags=web

gcloud compute firewall-rules list --filter="network:shop-vpc"
```

*SSH only from Identity Aware Proxy, internal traffic between the two subnets, and port 80 only from Google load balancer health checks.*

In the project the list looks like this:

```plaintext
NAME                 NETWORK   DIRECTION  PRIORITY  ALLOW         DENY  DISABLED
shop-allow-iap-ssh   shop-vpc  INGRESS    1000      tcp:22              False
shop-allow-internal  shop-vpc  INGRESS    1000      tcp,udp,icmp        False
shop-allow-lb-hc     shop-vpc  INGRESS    1000      tcp:80              False
```

- **Stateful:** if a connection is allowed in one direction, the reply is allowed back automatically. You never write rules for return traffic.
- **Priority:** 0 is highest and 65535 is lowest. The default for new rules is 1000. The highest priority matching rule wins.
- **Targets:** a rule with `--target-tags=web` touches only VMs carrying the `web` tag. Without a target it applies to every VM in the VPC.
- **35.235.240.0/20:** the range Identity Aware Proxy uses for TCP forwarding. Engineers connect with `gcloud compute ssh web-1 --tunnel-through-iap`, so port 22 never faces the internet.

---

## 6. How a Packet Travels Inside the VPC

When the web VM in Mumbai queries the database VM in Delhi, three checks happen in order.

![Path of one packet in two rows. Top row from left to right: the web VM sends from 10.10.0.5 to 10.20.0.7. Egress check, passed by the implied allow egress rule. Route lookup, highlighted in yellow, where the subnet route is found. This leads to the bottom row from left to right: ingress check, highlighted in yellow, passed by the allow internal rule. DB VM receives, shown as the final outcome, and the reply flows back.](../images/gcp-vpc/1796026737521-439244470.png)

*Egress rules, then routes, then ingress rules. Replies need no extra rule because firewalls are stateful.*

The traffic stays on Google's private backbone the whole way from Mumbai to Delhi. There is no VPN or gateway to set up between regions, because both subnets belong to one global network.

---

## 7. Sia's Rebuild, Step by Step

Sia moved the shop over two weekends with no customer visible downtime.

1. **Plan ranges:** pick `10.10.0.0/24` and `10.20.0.0/24`, which do not overlap the office VPN range.
2. **Create the VPC:** custom mode network, two subnets with Private Google Access, Cloud NAT in Mumbai.
3. **Add tight rules:** IAP SSH, internal traffic, health checks on port 80. Nothing else.
4. **Recreate VMs:** build new VMs from images in `shop-vpc` with no public IPs and the right tags.
5. **Switch traffic:** point the HTTPS load balancer backends at the new instance groups.
6. **Delete the old world:** remove the old VMs, `allow-all-temp` and finally the default network.

To make sure nobody could quietly add another `allow-all-temp`, Sia wrote the network in Terraform and reviewed every change through pull requests.

```hcl
resource "google_compute_network" "shop" {
  name                    = "shop-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

resource "google_compute_subnetwork" "app_mumbai" {
  name                     = "app-mumbai"
  network                  = google_compute_network.shop.id
  region                   = "asia-south1"
  ip_cidr_range            = "10.10.0.0/24"
  private_ip_google_access = true
}

resource "google_compute_firewall" "iap_ssh" {
  name          = "shop-allow-iap-ssh"
  network       = google_compute_network.shop.id
  direction     = "INGRESS"
  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["ssh"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}
```

*auto_create_subnetworks = false is what makes this a custom mode VPC.*

A month later the SSH logs showed zero guesses from the internet, Redis was reachable only from the web subnet, and the VPC page listed just three firewall rules that anyone could explain.

> 💡 **What changed**
> 
> Sia did not buy a security product. The protection came from three defaults used on purpose: a custom VPC that starts closed, no public IPs on servers, and firewall rules that name exactly who may connect to what.

---

## 8. Common Myths

**✅ Pros**

- Reality: one Google Cloud VPC can span every region, with regional subnets inside it.
- Reality: the default network is fine for a test, but its open SSH and RDP rules do not belong in production.
- Reality: VMs without public IPs can still reach the internet outbound through Cloud NAT.
- Reality: firewall rules are stateful, so replies to allowed traffic come back on their own.

**❌ Cons**

- Myth: you need one VPC per region, like in some other clouds.
- Myth: the default network is secure because Google created it.
- Myth: a VM must have a public IP to run apt update.
- Myth: you must write a second rule for return traffic.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running production in the default network | SSH and RDP open to the world, overlapping auto ranges | Create a custom mode VPC and delete the default one |
| A rule with no target | It applies to every VM in the VPC | Use target tags or service accounts |
| Public IPs on every VM | Each server is a direct target for scanners | Use Cloud NAT for outbound and IAP for SSH |
| Picking ranges at random | Peering or VPN later fails on overlaps | Plan ranges for every network you may ever connect |
| Forgetting health check ranges | Load balancer marks all backends unhealthy | Allow 35.191.0.0/16 and 130.211.0.0/22 to the serving port |

---

## 10. Interview Questions on This Topic

VPC questions come up in almost every Google Cloud interview, often to check whether you know how it differs from AWS.

| Question | What a strong answer includes |
|---|---|
| Is a GCP VPC regional or global? | Global network, regional subnets, zonal VMs |
| Auto mode vs custom mode? | Automatic subnets from 10.128.0.0/9 vs planned ranges; production uses custom |
| How do firewall rules work? | Stateful, priority 0 to 65535, implied deny ingress and allow egress, tags or service accounts as targets |
| How does a private VM reach the internet? | Cloud NAT on a Cloud Router for outbound only |
| How do you SSH without a public IP? | IAP TCP forwarding from 35.235.240.0/20 with --tunnel-through-iap |

#### A weak answer and a strong one

> A VPC is a private network in the cloud where we keep our VMs, and we open ports with firewall rules.

> In Google Cloud a VPC is a global network, and subnets are regional, so one VPC can connect Mumbai and Delhi privately. For production I use custom mode so I control ranges and avoid overlaps. The implied rules deny all ingress, so I add only what is needed: IAP SSH from 35.235.240.0/20, internal traffic and load balancer health checks, targeted by tags. VMs have no public IPs and use Cloud NAT for outbound. That setup stopped thousands of SSH guesses an hour at my last job.

The strong answer shows the global scope, the custom mode choice, how rules are targeted and a real result.

---

## 11. Try This Today

Build a small secure VPC in about 30 minutes inside the Google Cloud free tier.

- **Network:** create a custom mode VPC with one `/24` subnet in `asia-south1`.
- **Rules:** add only an IAP SSH rule with a `ssh` target tag.
- **VM:** create an e2-micro VM with `--no-address` and the `ssh` tag, then connect with `--tunnel-through-iap`.
- **Test:** run `curl -I https://example.com` on the VM. It fails. Add Cloud NAT and try again.
- **Clean up:** delete the VM, NAT, router, rules and network so nothing keeps billing.

---

## 12. Key Takeaways

- A Google Cloud VPC is global; subnets are regional and VMs are zonal.
- Use custom mode for anything real, and remove the default network with its open SSH and RDP rules.
- Every VPC denies all ingress and allows all egress by default through implied rules at priority 65535.
- Firewall rules are stateful and should target tags or service accounts, never every VM by accident.
- Keep servers private, use Cloud NAT for outbound and IAP for SSH.
- Next up is **CIDR**, which explains how ranges like 10.10.0.0/24 work and how to plan them so subnets never run out or overlap.
