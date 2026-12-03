# Cloud networking

*OpenShift › OpenShift on Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cloud-networking

Aarav was a DevOps engineer at a payments company in Gurugram. The team had just moved its settlement service from virtual machines to a new ROSA cluster in `ap-south-1`. Every night at 1 AM a settlement job had to read about 40,000 transactions from the core banking database, which still lived in the company's own data centre and was reachable over AWS Transit Gateway at `10.128.6.25`.

The first night on OpenShift, the job failed after 60 seconds with a connection timeout. So did the second and the third. From the old VMs the database answered in 3 ms. From any pod it never answered at all. Merchants were paid three days late, and finance sent a long email with a number in it: ₹2.1 crore in delayed settlements. The firewall team swore nothing was blocked. The real cause took Aarav a whole weekend to find: the cluster had been installed with the default pod network `10.128.0.0/14`, which covers `10.128.0.0` to `10.131.255.255`. To every node, the database address looked like just another pod.

![Map of this topic. A black header node labelled Cloud networking points to six parts. Four IP ranges, machine, pod and service. VPC layout, subnets, routes and NAT. Reaching on prem, Transit Gateway and VPN. Private clusters, PrivateLink and allowlists. Aarav's overlap, where 10.128 hit on prem. And interview questions, what they really ask.](../images/openshift-cloud-networking/1796028346219-173852160.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Networking Means for OpenShift

> 💡 **In one line**
> 
> Cloud networking for OpenShift is the plan for how the cluster sits inside a cloud network: which VPC or VNet and subnets the nodes use, which IP ranges the pods and services get, and how traffic reaches the internet, other VPCs and your data centre.

Inside the cluster, OVN-Kubernetes, the default and now the only supported network plugin, gives every pod an IP and handles services and network policies. Outside the cluster, the cloud decides everything else: route tables, NAT, security groups, private links and DNS. Most cloud networking incidents happen at the border between these two worlds, exactly where Aarav's packets disappeared.

---

## 2. The Four IP Ranges You Must Plan

Every OpenShift cluster uses three ranges of its own, and they all live next to the ranges your company already uses.

| Range | Default | What uses it | Can it change later? |
|---|---|---|---|
| Machine network | 10.0.0.0/16 | Node IPs, inside your VPC or VNet subnets | No |
| Cluster network | 10.128.0.0/14, hostPrefix 23 | Pod IPs, a /23 slice per node | Only limited expansion |
| Service network | 172.30.0.0/16 | ClusterIP services, never leaves the cluster | No |
| OVN internal | 100.64.0.0/16 and 100.88.0.0/16 | OVN-Kubernetes join and transit switches | Set before install to be safe |

A `hostPrefix` of 23 gives each node 510 usable pod IPs, and a /14 split into /23 blocks allows 512 nodes. The fourth column of every company's network is the one nobody writes down: the data centre, VPN users, peered VPCs and partner networks. None of the cluster ranges may overlap with anything the pods need to reach.

![Planning diagram. A black node says plan the ranges before you install. It branches to three white nodes: machine network 10.20.0.0/16, the VPC; cluster network 10.200.0.0/14 for pods; and service network 172.30.0.0/16. All three point to a yellow check: no overlap with on prem, VPN, peered networks or 100.64. That leads to a black node: install the cluster, the ranges are fixed after this.](../images/openshift-cloud-networking/1796028347651-988181887.png)

*Write all ranges in one sheet and check them against the whole company network.*

#### Where the ranges go in install-config.yaml

```yaml
networking:
  networkType: OVNKubernetes
  machineNetwork:
    - cidr: 10.20.0.0/16
  clusterNetwork:
    - cidr: 10.200.0.0/14
      hostPrefix: 23
  serviceNetwork:
    - 172.30.0.0/16
```

*For a self managed install. ROSA and ARO take the same values as CLI flags.*

---

## 3. How a Cluster Sits in a VPC

A typical production cluster on AWS uses one VPC with a private subnet in each of three zones for the nodes, and a small public subnet per zone for NAT gateways and public load balancers. The same idea applies on Azure with a VNet and on Google Cloud with a VPC.

![Traffic flow from top to bottom: a pod with IP 10.200.4.17, then a worker node in private subnet 10.20.1.0/24 highlighted in yellow, then the route table that picks the next hop. The route table points to three targets side by side: a NAT gateway for the internet and quay.io; a Transit Gateway, in yellow, for on prem 10.128.0.0/16; and an S3 gateway endpoint that avoids NAT charges.](../images/openshift-cloud-networking/1796028346920-677147018.png)

*Pod traffic leaving the cluster uses the node's IP and then follows the subnet's route table.*

One detail surprises people. By default, when a pod talks to anything outside the cluster, OVN-Kubernetes rewrites the source address to the **node's IP**. The data centre firewall sees `10.20.1.43`, not the pod IP. If a firewall team needs a fixed source address per app, use an **EgressIP**, which OpenShift supports on AWS, Azure and Google Cloud.

| Need | AWS | Azure | Google Cloud |
|---|---|---|---|
| Private network | VPC | Virtual Network (VNet) | VPC network |
| Outbound to internet | NAT gateway | NAT Gateway or Azure Firewall | Cloud NAT |
| Node level firewall | Security groups | Network security groups | VPC firewall rules |
| Link to data centre | Direct Connect, Site to Site VPN | ExpressRoute, VPN Gateway | Cloud Interconnect, Cloud VPN |
| Hub for many networks | Transit Gateway | Virtual WAN or hub VNet | Network Connectivity Center |
| Private API access | PrivateLink | Private Endpoint | Private Service Connect |

---

## 4. Creating Clusters into Your Own Network

For anything beyond a lab, create the VPC yourself and hand its subnets to the installer. That way the network team owns the ranges and the routes.

```hcl
resource "aws_vpc" "pay" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
}

resource "aws_subnet" "private" {
  for_each          = { a = "10.20.0.0/19", b = "10.20.32.0/19", c = "10.20.64.0/19" }
  vpc_id            = aws_vpc.pay.id
  cidr_block        = each.value
  availability_zone = "ap-south-1${each.key}"
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.pay.id
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.pay.id
  service_name      = "com.amazonaws.ap-south-1.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]
}
```

*Three private subnets, one per zone, and a free S3 gateway endpoint. DNS hostnames must be on for OpenShift nodes.*

Then create the cluster into those subnets. For ROSA with hosted control planes:

```bash
rosa create cluster --cluster-name pay-prod --hosted-cp --private \
  --region ap-south-1 \
  --subnet-ids subnet-0a1b2c3d4e5f60001,subnet-0a1b2c3d4e5f60002,subnet-0a1b2c3d4e5f60003 \
  --machine-cidr 10.20.0.0/16 --pod-cidr 10.200.0.0/14 \
  --service-cidr 172.30.0.0/16 --host-prefix 23 \
  --oidc-config-id 2k9f7example --operator-roles-prefix pay-prod
```

*With `--private`, the API is reached through AWS PrivateLink and nothing is exposed to the internet.*

On Azure the same choices are flags on `az aro create`: `--vnet`, `--master-subnet`, `--worker-subnet`, `--pod-cidr`, `--service-cidr`, and `--apiserver-visibility Private` with `--ingress-visibility Private`.

---

## 5. Private Clusters and Egress

Banks, insurers and most regulated companies in India run private clusters. A private cluster has no public API and no public router, so users reach it over VPN or Direct Connect. It still needs **outbound** access for images, updates and telemetry, through a NAT gateway or a central firewall.

- **Allowlist:** if outbound traffic goes through a proxy or firewall, it must allow Red Hat endpoints such as `quay.io`, `registry.redhat.io`, `api.openshift.com` and `sso.redhat.com`, plus the cloud's own APIs. Red Hat publishes the full list per product.
- **Cluster wide proxy:** set it at install time when all egress must go through a corporate proxy; OpenShift then injects it into its own components.
- **Gateway endpoints:** S3 traffic through a gateway endpoint skips the NAT gateway, which charges per GB processed. Image pulls and backups add up fast.
- **DNS:** the installer creates private DNS records for `api` and `*.apps`. Your corporate DNS must forward the cluster domain if people on prem need to reach it.

---

## 6. Debugging Aarav's Missing Packets

Here is how Aarav finally proved the overlap. First, read what the cluster thinks its networks are. On the ROSA cluster the output looked like this.

```bash
oc get network.config cluster -o jsonpath='{.spec}{"\n"}'
```

*Shows the pod and service networks and the network plugin.*

```plaintext
{"clusterNetwork":[{"cidr":"10.128.0.0/14","hostPrefix":23}],"externalIP":{"policy":{}},"networkType":"OVNKubernetes","serviceNetwork":["172.30.0.0/16"]}
```

Then ask a node how it would route the database address.

```bash
oc debug node/ip-10-0-17-42.ap-south-1.compute.internal -- chroot /host ip route get 10.128.6.25
```

*`ip route get` prints the route the kernel would choose for one address.*

```plaintext
Starting pod/ip-10-0-17-42ap-south-1computeinternal-debug-7xk2q ...
10.128.6.25 via 10.129.2.1 dev ovn-k8s-mp0 src 10.129.2.2 uid 0
    cache

Removing debug pod ...
```

The route goes to `ovn-k8s-mp0`, the OVN management port, instead of the VPC. The node believed `10.128.6.25` was a pod inside the cluster, so the packet never left. The firewall team was right: nothing was blocked, because nothing ever arrived.

> 💡 **The lesson**
> 
> When a pod cannot reach an address that a VM in the same subnet can, check for an IP overlap before you check firewalls. Overlaps fail silently with timeouts, and the cluster network cannot be moved to a new range after install.

---

## 7. Aarav's Fix, Done Properly

1. **Collect every range:** Aarav got the data centre, VPN pool, partner links and existing VPC ranges from the network team in one sheet.
2. **Pick free ranges:** machine `10.20.0.0/16`, pods `10.200.0.0/14`, services `172.30.0.0/16`, checked against the sheet and against `100.64.0.0/16` and `100.88.0.0/16`.
3. **Build the VPC with Terraform:** three private subnets, NAT gateways, the S3 endpoint and a Transit Gateway attachment.
4. **Create a new private ROSA cluster** into those subnets with the planned ranges.
5. **Ask for an EgressIP** for the settlement namespace, so the bank firewall could allow one fixed source address.
6. **Move the workloads** with GitOps and switch DNS, then delete the old cluster.

The next night the job read all 40,000 transactions in 4 minutes 20 seconds. The S3 endpoint also cut the NAT data bill for backups by about ₹18,000 a month.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: overlaps are silent; packets are routed into the cluster and time out.
- Reality: pod egress uses the node IP unless you configure EgressIP.
- Reality: private clusters still need outbound access to Red Hat and the cloud APIs.
- Reality: default ranges are fine only if nothing in your company uses them.

**❌ Cons**

- Myth: if a pod cannot connect, the firewall is always the reason.
- Myth: the data centre firewall sees each pod's own IP.
- Myth: a private cluster needs no internet access at all.
- Myth: the default CIDRs are always safe to keep.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping 10.128.0.0/14 without checking | On prem 10.128.x becomes unreachable | Check every range before install |
| Subnets too small | Scaling stops when subnet IPs run out | Use /19 or larger per zone |
| All S3 traffic through NAT | Large NAT data charges every month | Add an S3 gateway endpoint |
| Allowlist missing Red Hat hosts | Installs and upgrades fail on image pulls | Use the published egress list |
| Allowing whole pod CIDRs in on prem firewalls | Rules do nothing, traffic comes from node IPs | Allow node subnets or EgressIPs |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the IP ranges an OpenShift cluster uses | Machine, cluster with hostPrefix, service, plus OVN internal ranges |
| Why can a pod not reach an on prem host? | Overlap with pod or service CIDR, routes, security groups, SNAT |
| What source IP does on prem see? | The node IP by default, or an EgressIP |
| What is a private ROSA cluster? | API through PrivateLink, private ingress, egress through NAT or firewall |
| How do you cut NAT costs? | Gateway endpoints for S3, keep heavy traffic off NAT |

#### A weak answer and a strong one

> I would check the security group and maybe open all ports to see if it works.

> A VM in the same subnet could reach it, so the cloud path was fine. I ran ip route get on a node and saw the address routed to ovn-k8s-mp0, because our on prem range overlapped the default 10.128.0.0/14 pod network. Since that range cannot be moved after install, we rebuilt a private ROSA cluster with planned ranges and gave the app an EgressIP for the bank firewall.

The strong answer narrows the problem with a comparison, proves the cause with one command and knows which settings are fixed at install.

---

## 10. Try This Today

- **Plan on paper:** write the machine, pod and service ranges for an imaginary cluster, then list your home router, office VPN and any cloud VPCs you use, and check for overlaps.
- **Check a cluster:** on OpenShift Local (CRC) or the free Developer Sandbox, run `oc get network.config cluster -o yaml` if your access allows it and note the ranges.
- **Build a VPC:** in the AWS free tier, create a VPC with three private subnets and an S3 gateway endpoint. Both are free; avoid creating a NAT gateway, which is billed per hour.
- **Practise ip route get:** on any Linux machine, run `ip route get 8.8.8.8` and read which device and gateway it picks.

---

## 11. Key Takeaways

- Plan the machine, cluster and service networks before install; they cannot be moved later.
- No cluster range may overlap with on prem, VPN, peered networks or the OVN internal ranges.
- Pod traffic leaving the cluster uses the node IP unless an EgressIP is set.
- Private clusters use PrivateLink or private endpoints but still need an outbound allowlist.
- Gateway endpoints and good subnet sizing save money and scaling headaches.
- Next up is **Cloud load balancers**, which shows how the API, the router and LoadBalancer services become real NLBs, Azure load balancers and Google Cloud load balancers.
