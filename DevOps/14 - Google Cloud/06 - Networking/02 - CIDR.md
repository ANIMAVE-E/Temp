# CIDR

*Google Cloud › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cidr

Tejas worked on the platform team of a logistics company in Chennai that tracked about 40,000 parcels a day across Tamil Nadu and Karnataka. Every scan at a warehouse or a delivery van sent an event to a GKE cluster in Google Cloud's Mumbai region. The cluster had been set up two years earlier by an engineer who had since left. It ran fine on 9 nodes, and nobody looked at its network settings.

Then the Diwali rush arrived. Events jumped from 300 a second to over 900, and the cluster autoscaler tried to add nodes. It stopped at 16 nodes and refused to go further. The events backed up, and tracking pages showed parcels as "in transit" for over two hours after they had been delivered. Customer care got about 3,000 calls that week. The error in the logs mentioned IP space exhausted. The pod range was `10.31.0.0/20`, and Tejas had to learn, quickly, what that `/20` really meant.

![Map of this topic. At the top is CIDR. Below it are six parts: what CIDR means, an address plus a prefix. Counting addresses, from prefix to size. Overlaps, which break peering and VPN. Ranges in a VPC, primary and secondary. Planning for GKE, Tejas's pod range fix. And interview questions, what they really ask.](../images/gcp-cidr/1796026857547-645641444.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CIDR Means

> 💡 **In one line**
> 
> CIDR (Classless Inter Domain Routing) notation writes an IP range as a starting address plus a prefix length, like 10.40.0.0/20, where the prefix says how many leading bits are fixed for the network and the remaining bits number the hosts.

An IPv4 address is 32 bits, usually written as four numbers from 0 to 255. In `10.40.0.0/20`, the `/20` means the first 20 bits are the network part and never change inside this range. The last 12 bits are free, so every combination of them is an address in the range.

Before CIDR, networks came in fixed classes: class A was effectively a `/8`, class B a `/16` and class C a `/24`. CIDR replaced that in the 1990s so ranges could be any size. Every cloud uses CIDR today: VPC subnets, firewall rule sources, route destinations and Kubernetes pod ranges are all written this way.

---

## 2. Counting Addresses From the Prefix

The rule is simple: a range with prefix `/n` holds 2 to the power of (32 minus n) addresses. Each step down in the prefix doubles the size.

![How to read 10.40.0.0/20 in two rows. Top row from left to right: 10.40.0.0/20, the CIDR block, shown in black. 20 network bits, fixed as 10.40.0. 12 host bits, free to vary, highlighted in yellow. This leads to the bottom row from left to right: 2 to the 12, which is 4,096 addresses. Minus 4 reserved, which gives 4,092 usable addresses in Google Cloud, shown as the final outcome.](../images/gcp-cidr/1796026858340-353067779.png)

*The prefix tells you the size. Google Cloud then keeps four addresses of every primary subnet range.*

| Prefix | Subnet mask | Total addresses | Usable in a GCP subnet | Typical use |
|---|---|---|---|---|
| /29 | 255.255.255.248 | 8 | 4 | Smallest subnet GCP allows |
| /28 | 255.255.255.240 | 16 | 12 | Tiny tools subnet |
| /24 | 255.255.255.0 | 256 | 252 | Small app subnet, one GKE node's pods |
| /22 | 255.255.252.0 | 1,024 | 1,020 | Medium VM subnet |
| /20 | 255.255.240.0 | 4,096 | 4,092 | GKE node subnet, auto mode subnets |
| /16 | 255.255.0.0 | 65,536 | 65,532 | A whole environment's block |
| /14 | 255.252.0.0 | 262,144 | Used as a secondary range | GKE pod range for up to 1,024 nodes |

> **Note**
> 
> Google Cloud reserves four addresses in every primary IPv4 subnet range: the first (network address), the second (default gateway), the second to last (reserved by Google) and the last (broadcast). In 10.40.0.0/20 those are 10.40.0.0, 10.40.0.1, 10.40.15.254 and 10.40.15.255.

---

## 3. Checking Ranges With a Small Script

Doing binary in your head during an incident is a bad idea. Tejas kept this small Python script, using only the standard `ipaddress` module, in the team's tools repo.

```python
import ipaddress
import sys

nets = [ipaddress.ip_network(a) for a in sys.argv[1:]]
for net in nets:
    total = net.num_addresses
    usable = max(total - 4, 0)
    print(f"{str(net):<15} mask {str(net.netmask):<15} total {total:>9,}  gcp usable {usable:>9,}  last {net[-1]}")
for i, a in enumerate(nets):
    for b in nets[i + 1:]:
        if a.overlaps(b):
            print(f"OVERLAP {a} and {b}")
```

*cidr.py prints the size of each range and warns when any two ranges overlap.*

```bash
python3 cidr.py 10.30.0.0/24 10.40.0.0/20 10.50.0.0/29
python3 cidr.py 10.40.0.0/19 10.40.16.0/20
```

With any Python 3 version the two runs print exactly this:

```plaintext
10.30.0.0/24    mask 255.255.255.0   total       256  gcp usable       252  last 10.30.0.255
10.40.0.0/20    mask 255.255.240.0   total     4,096  gcp usable     4,092  last 10.40.15.255
10.50.0.0/29    mask 255.255.255.248 total         8  gcp usable         4  last 10.50.0.7
10.40.0.0/19    mask 255.255.224.0   total     8,192  gcp usable     8,188  last 10.40.31.255
10.40.16.0/20   mask 255.255.240.0   total     4,096  gcp usable     4,092  last 10.40.31.255
OVERLAP 10.40.0.0/19 and 10.40.16.0/20
```

The second run shows a trap: a `/19` starting at 10.40.0.0 already contains 10.40.16.0/20. Bigger blocks swallow the smaller blocks that follow them.

---

## 4. Private Ranges and the Overlap Problem

Inside a VPC you normally use the private ranges from RFC 1918, which are never routed on the public internet.

- **10.0.0.0/8:** about 16.7 million addresses. The usual choice for cloud networks because it is so large.
- **172.16.0.0/12:** about 1 million addresses, from 172.16.0.0 to 172.31.255.255. Docker uses part of it for its default bridge.
- **192.168.0.0/16:** 65,536 addresses. Common on home and office routers, so best avoided in the cloud.

Google Cloud also accepts some other ranges for subnets, such as `100.64.0.0/10`, which helps when private space runs short. The real danger is overlap. VPC Network Peering refuses to connect two networks whose subnet ranges overlap, and a VPN to an office that also uses `10.40.0.0/16` will send traffic to the wrong place. Every network you might ever connect should get its own slice of the address space.

---

## 5. Primary and Secondary Ranges in a VPC

Each subnet has one **primary range** for VM and node IPs. It can also have **secondary ranges**, which GKE uses for pod and Service IPs through alias IPs. This is called a VPC native cluster.

```bash
gcloud compute networks subnets create gke-mumbai \
  --network=fleet-vpc \
  --region=asia-south1 \
  --range=10.40.0.0/20 \
  --secondary-range=pods=10.44.0.0/14,services=10.41.0.0/20

gcloud compute networks subnets describe gke-mumbai \
  --region=asia-south1 \
  --format="yaml(ipCidrRange,gatewayAddress,secondaryIpRanges)"
```

*A subnet with a /20 primary range for nodes and two named secondary ranges for pods and Services.*

The describe output looks like this:

```plaintext
gatewayAddress: 10.40.0.1
ipCidrRange: 10.40.0.0/20
secondaryIpRanges:
- ipCidrRange: 10.44.0.0/14
  rangeName: pods
- ipCidrRange: 10.41.0.0/20
  rangeName: services
```

The cluster then points at those ranges by name:

```bash
gcloud container clusters create fleet-prod \
  --region=asia-south1 \
  --network=fleet-vpc \
  --subnetwork=gke-mumbai \
  --enable-ip-alias \
  --cluster-secondary-range-name=pods \
  --services-secondary-range-name=services
```

Primary ranges can grow later with `gcloud compute networks subnets expand-ip-range gke-mumbai --region=asia-south1 --prefix-length=18`. The new range must contain the old one and must not overlap anything else in the VPC. Ranges can never shrink, so start sensibly and leave free space after each block.

---

## 6. Why Tejas's Cluster Stopped at 16 Nodes

With the default of 110 pods per node, GKE gives every node a `/24` slice of the pod range. Tejas did the maths the old range had hidden.

| Pod range | Addresses | /24 slices | Maximum nodes |
|---|---|---|---|
| 10.31.0.0/20 (old) | 4,096 | 16 | 16 |
| 10.44.0.0/16 | 65,536 | 256 | 256 |
| 10.44.0.0/14 (new) | 262,144 | 1,024 | 1,024 |

Sixteen slices meant sixteen nodes, no matter how much CPU the autoscaler wanted. The fix had two parts. On the night itself, Tejas added an extra pod range to the subnet and created a new node pool that used it, which GKE supports for exactly this situation. Afterwards Tejas designed a proper plan for the next cluster.

![Tejas's address plan from top to bottom: the company block 10.40.0.0/13 in black splits into three ranges. The node subnet 10.40.0.0/20 in yellow, which has room to grow and can expand up to /16, shown in grey. The services range 10.41.0.0/20 in white. The pods range 10.44.0.0/14 in yellow, which allows up to 1,024 nodes with one /24 per node.](../images/gcp-cidr/1796026858938-814925096.png)

*One block per environment, with space left after each range so it can grow.*

1. **Reserve a block:** give production all of `10.40.0.0/13` and record it in a shared IP plan so no other team uses it.
2. **Size nodes:** a `/20` primary range gives 4,092 node IPs, with the rest of `10.40.0.0/16` left free so it can expand.
3. **Size pods:** a `/14` pod range supports up to 1,024 nodes at 110 pods each.
4. **Size Services:** a `/20` gives 4,096 ClusterIP addresses, far more than needed.
5. **Check overlaps:** run `cidr.py` against every range, including the office VPN's `172.20.0.0/16`.
6. **Write it in code:** put the ranges in Terraform so changes go through review.

> 💡 **The lesson Tejas wrote in the postmortem**
> 
> The cluster did not run out of CPU or money. It ran out of numbers. A /20 that looked large on day one capped the whole cluster at 16 nodes, and the only real fix was planning ranges for the biggest day, not the first day.

At the next sale the cluster scaled to 41 nodes in twenty minutes, events never backed up, and parcel tracking stayed under a minute behind reality.

---

## 7. Common Myths

**✅ Pros**

- Reality: a smaller prefix number means a bigger range; /14 is 64 times larger than /20.
- Reality: GKE pod ranges often need far more addresses than node ranges.
- Reality: primary ranges can be expanded, but never shrunk, and only into free space.
- Reality: overlaps break peering and VPNs, so plan ranges across every network you own.

**❌ Cons**

- Myth: a /24 is bigger than a /20 because 24 is a bigger number.
- Myth: if the node subnet has free IPs, the cluster can always grow.
- Myth: you can fix a wrong subnet size later by shrinking or reshaping it.
- Myth: private ranges never clash because they are private.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Sizing ranges for today's traffic | Clusters hit a hard node cap at peak | Size for the biggest day you expect, then add margin |
| Forgetting the four reserved addresses | A /29 holds only 4 usable VM IPs | Subtract 4 from every primary range |
| Placing ranges back to back | A subnet cannot expand into its neighbour | Leave free space after each block |
| Using 192.168.0.0/16 in the cloud | Clashes with office and home networks over VPN | Use slices of 10.0.0.0/8 with a shared plan |
| No central IP plan | Two teams pick the same range and peering fails | Keep one owned list of every allocated block |

---

## 9. Interview Questions on This Topic

CIDR questions look basic, but they quickly turn into Kubernetes and hybrid network design.

| Question | What a strong answer includes |
|---|---|
| How many addresses are in a /22? | 2 to the 10, which is 1,024, and 1,020 usable in a GCP subnet |
| Which addresses does GCP reserve? | Network, gateway, second to last and broadcast in each primary range |
| What are secondary ranges for? | Alias IPs, mainly GKE pod and Service ranges in VPC native clusters |
| Can you resize a subnet? | Expand with expand-ip-range only into free space; never shrink |
| Why does overlap matter? | Peering is refused and VPN routing breaks when ranges overlap |

#### A weak answer and a strong one

> CIDR is a way to write IP addresses with a slash, and a bigger number after the slash means more IPs.

> CIDR writes a range as an address and a prefix. A /20 fixes 20 bits and leaves 12 for hosts, so 4,096 addresses, and Google Cloud keeps four of them in each primary subnet range. For GKE I plan the pod range separately, because each node takes a /24 at 110 pods. A /20 pod range caps a cluster at 16 nodes, which is exactly what bit us during a Diwali peak, so we moved to a /14 and leave free space after every range so it can expand.

The strong answer gets the maths right, explains the GKE impact and shows the person has hit the problem for real.

---

## 10. Try This Today

Practise CIDR for free in about 20 minutes. No cloud account is needed for the first part.

- **Script:** save `cidr.py` and run it on `10.0.0.0/24`, `10.0.0.0/22` and `10.0.0.0/16`. Check that each size matches 2 to the power of (32 minus the prefix).
- **Overlaps:** run it on `10.10.0.0/16` and `10.10.128.0/20` and explain why it prints OVERLAP.
- **Plan:** write an address plan for dev, staging and prod, each with a node, pod and Service range, and no overlaps.
- **Cloud:** in a free tier project, create a custom VPC with a `/24` subnet, then expand it to a `/23` with `expand-ip-range`, and delete it afterwards.

---

## 11. Key Takeaways

- CIDR writes a range as an address plus a prefix; a /n range holds 2 to the power of (32 minus n) addresses.
- A smaller prefix number means a bigger range, and each step doubles the size.
- Google Cloud reserves four addresses in every primary subnet range.
- GKE pods use secondary ranges, and each node takes a /24 at the default 110 pods, so the pod range sets the node limit.
- Plan non overlapping ranges for every network you may connect, and leave space so subnets can expand.
- Next up is **Subnets**, which covers creating, sizing and managing the regional subnets inside a Google Cloud VPC.
