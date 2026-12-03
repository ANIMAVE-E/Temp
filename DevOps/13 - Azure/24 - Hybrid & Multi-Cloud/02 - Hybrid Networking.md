# Hybrid Networking

*Azure › Hybrid & Multi-Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-hybrid-networking

Kartik was the cloud network engineer at a health insurance company in Chennai. The claims portal had just moved to Azure Central India, but the core policy database had to stay in the company's Chennai datacentre for at least two more years. A consultant had joined the two with a single site to site VPN over the office's 100 Mbps internet line, and on the slide deck it looked finished.

In production it was not. Every night 40 GB of scanned claim documents synced to Azure, and the job took over four hours. Twice a week the ISP did maintenance and the VPN dropped for about 20 minutes, so hospital desks across Tamil Nadu saw "policy not found" errors on cashless approvals. Reporting servers in Chennai could not reach the new Azure SQL database through its private endpoint, because they kept resolving its public IP. And one new spoke network had been given 10.50.128.0/17, a range already used in the datacentre. Kartik was asked to fix hybrid networking properly, not patch it again.

![Map of this topic. A black header node reads Hybrid Networking and points to six parts. Connection options, VPN and ExpressRoute. Routing and BGP, learned routes. Hub and spoke, shared gateways. Hybrid at work, Kartik's insurer. DNS across sites, Private Resolver. And interview questions, what they really ask.](../images/azure-hybrid-networking/1796034482750-91933803.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Hybrid Networking Actually Is

> 💡 **In one line**
> 
> Hybrid networking is the set of private connections, routing and DNS that make an on premises network and Azure virtual networks behave like one network, so servers on both sides reach each other by private IP and name, securely and reliably.

A hybrid network has three jobs, and most failures come from forgetting one of them. The **link** carries packets between sites. **Routing** tells each side which address ranges live on the other side. **Name resolution** makes sure a name like `sql-claims-prod.database.windows.net` turns into the right private IP from both places. Kartik's original setup had a weak link, almost no routing design and no DNS plan at all.

---

## 2. The Building Blocks in Azure

| Building block | What it does | When you use it |
|---|---|---|
| Site to site VPN | IPsec tunnel over the internet from your firewall to an Azure VPN gateway | Quick start, small sites, backup path |
| Point to site VPN | Tunnel from a single laptop to an Azure VPN gateway | Admins and remote staff reaching private resources |
| ExpressRoute | Private circuit through a connectivity provider, not over the internet | Steady bandwidth, predictable latency, large data volumes |
| Azure Virtual WAN | Microsoft managed hubs that combine VPN, ExpressRoute and routing | Many branches and regions, less hand built routing |
| Azure Route Server | Exchanges BGP routes with network appliances in a VNet | Third party firewalls or SD-WAN appliances in Azure |
| Azure DNS Private Resolver | Inbound and outbound DNS endpoints inside a VNet | Resolving names across the on premises and Azure boundary |

Two rules apply to every gateway. VPN and ExpressRoute gateways live in a dedicated subnet that must be named exactly `GatewaySubnet`, and Microsoft recommends a /27 or larger. And no address range may exist on both sides. Azure cannot route to a range it also owns, so overlap is a design bug, not a tuning problem.

#### Plan addresses before you build

Kartik's first fix cost nothing: a list of every range on both sides, checked by a script before anyone created another VNet. Python's built in `ipaddress` module is enough.

```python
import ipaddress
import sys

PLAN = {
    "chennai-dc": "10.50.0.0/16",
    "hub": "10.100.0.0/16",
    "spoke-claims": "10.110.0.0/16",
    "spoke-data": "10.120.0.0/16",
    "spoke-legacy": "10.50.128.0/17",
}

nets = {name: ipaddress.ip_network(cidr) for name, cidr in PLAN.items()}
names = list(nets)
clashes = 0
for i, a in enumerate(names):
    for b in names[i + 1:]:
        if nets[a].overlaps(nets[b]):
            print(f"OVERLAP {a} {nets[a]} and {b} {nets[b]}")
            clashes += 1
print(f"checked {len(names)} ranges, {clashes} overlap(s)")
sys.exit(1 if clashes else 0)
```

*check_ranges.py: fail if any two planned ranges overlap. It runs in CI before network changes merge.*

Running `python3 check_ranges.py` on the old plan prints this and exits with code 1:

```plaintext
OVERLAP chennai-dc 10.50.0.0/16 and spoke-legacy 10.50.128.0/17
checked 5 ranges, 1 overlap(s)
```

The legacy spoke was rebuilt as 10.130.0.0/16. Moving a VNet's range later means redeploying what runs in it, so this check is far cheaper at design time.

---

## 3. Hub and Spoke With One Gateway

Instead of a gateway in every VNet, Azure's common pattern puts the gateways, firewall and DNS resolver in a **hub** VNet. Application VNets, the **spokes**, peer with the hub. With gateway transit, every spoke uses the hub's gateways to reach the datacentre.

![Hub and spoke hybrid design, top to bottom. A black node, the Chennai datacentre, 10.50.0.0/16 with ASN 65050. It connects with a solid line labelled ExpressRoute 1 Gbps to a yellow node, the ExpressRoute gateway in GatewaySubnet, and with a dashed line labelled IPsec VPN backup to a white node, the VPN gateway in GatewaySubnet. Both gateways point to a yellow node, the hub VNet 10.100.0.0/16 with firewall and DNS resolver. The hub connects by peering with remote gateway to two white spoke nodes: the claims app spoke at 10.110.0.0/16 and the data spoke at 10.120.0.0/16.](../images/azure-hybrid-networking/1796034483418-238275798.png)

*One hub holds the gateways. Spokes borrow them through peering.*

Peering is created from both sides. The hub side allows gateway transit, and the spoke side says it will use the remote gateway.

```bash
#!/usr/bin/env bash
set -euo pipefail

RG="rg-hub-network"
HUB_ID=$(az network vnet show --resource-group "$RG" --name vnet-hub --query id -o tsv)
SPOKE_ID=$(az network vnet show --resource-group rg-spoke-claims --name vnet-spoke-claims --query id -o tsv)

az network vnet peering create \
  --name hub-to-claims \
  --resource-group "$RG" \
  --vnet-name vnet-hub \
  --remote-vnet "$SPOKE_ID" \
  --allow-vnet-access \
  --allow-forwarded-traffic \
  --allow-gateway-transit

az network vnet peering create \
  --name claims-to-hub \
  --resource-group rg-spoke-claims \
  --vnet-name vnet-spoke-claims \
  --remote-vnet "$HUB_ID" \
  --allow-vnet-access \
  --allow-forwarded-traffic \
  --use-remote-gateways
```

*Peer the claims spoke with the hub so it reaches Chennai through the hub gateways.*

> **Note**
> 
> A spoke can use remote gateways only if the hub already has a gateway and the spoke has none of its own. Create the hub gateway first, then the peering.

---

## 4. Choosing VPN, ExpressRoute or Both

|  | Site to site VPN | ExpressRoute |
|---|---|---|
| Path | Encrypted IPsec over the public internet | Private circuit through a provider |
| Bandwidth | Depends on gateway SKU and your internet line | Circuits from 50 Mbps to 10 Gbps; ExpressRoute Direct at 10 or 100 Gbps |
| Latency | Varies with internet conditions | Predictable, provider backed |
| Encryption | Always, IPsec | Not encrypted by default; add MACsec or IPsec if needed |
| Setup time | Hours | Days to weeks, the provider must provision |
| Cost | Gateway hours plus egress | Circuit fee, provider fee, gateway hours |

Kartik picked both: a 1 Gbps ExpressRoute circuit as the main path and the existing site to site VPN as a backup in the same `GatewaySubnet`. When both paths advertise the same prefix, Azure prefers ExpressRoute, so the VPN carries traffic only when the circuit fails. The circuit is ordered with a provider and peering location from the list Azure returns.

```bash
az network express-route list-service-providers --query "[].name" -o tsv

az network express-route create \
  --name er-chennai \
  --resource-group rg-hub-network \
  --location centralindia \
  --bandwidth 1000 \
  --peering-location Chennai \
  --provider "Tata Communications" \
  --sku-family MeteredData \
  --sku-tier Standard

az network express-route show --name er-chennai --resource-group rg-hub-network \
  --query "{key:serviceKey, provider:serviceProviderProvisioningState}"
```

*List providers, create the circuit, then hand the service key to the provider.*

```plaintext
{
  "key": "5c1f2e7a-93b4-4d61-a0c2-7e8f91d3b6a4",
  "provider": "NotProvisioned"
}
```

The state changes to *Provisioned* once the provider finishes its side. Only then do you configure private peering and link the circuit to the hub's ExpressRoute gateway.

---

## 5. Routing and BGP: Check What Each Side Knows

Both ExpressRoute and a BGP enabled VPN exchange routes automatically. Azure VPN gateways use ASN 65515 by default, and Microsoft's side of ExpressRoute uses ASN 12076. When something cannot connect, look at the routes before blaming the firewall. These outputs come from Kartik's hub after the change; your prefixes will differ.

#### What has the gateway learned?

```bash
az network vnet-gateway list-learned-routes --name vgw-hub --resource-group rg-hub-network -o table
```

```plaintext
Network         NextHop     Origin    SourcePeer    AsPath    Weight
--------------  ----------  --------  ------------  --------  --------
10.100.0.0/16               Network   10.100.0.254            32768
10.50.0.0/16    10.50.0.1   EBgp      10.50.0.1     65050     32768
```

#### What does a VM in a spoke actually use?

```bash
az network nic show-effective-route-table --name nic-claims-app01 --resource-group rg-spoke-claims -o table
```

```plaintext
Source                 State    Address Prefix    Next Hop Type          Next Hop IP
---------------------  -------  ----------------  ---------------------  -------------
Default                Active   10.110.0.0/16     VnetLocal
Default                Active   10.100.0.0/16     VNetPeering
VirtualNetworkGateway  Active   10.50.0.0/16      VirtualNetworkGateway  10.100.0.254
Default                Active   0.0.0.0/0         Internet
```

The third line is the proof: the spoke VM sends Chennai traffic to the hub gateway, learned through peering with gateway transit. If that line is missing, check `--use-remote-gateways` on the spoke peering.

---

## 6. DNS Across the Boundary

Azure's internal resolver at 168.63.129.16 answers only from inside Azure. An on premises server asking its own DNS for `sql-claims-prod.database.windows.net` gets the public IP, and with public access disabled the connection fails. That was Kartik's reporting server problem.

The fix is **Azure DNS Private Resolver** in the hub. Its **inbound endpoint** gets a private IP, here 10.100.4.4, in a small dedicated subnet. On premises DNS forwards the `privatelink` zones to that IP. For the reverse direction, an **outbound endpoint** with a forwarding ruleset sends queries for internal names such as `corp.starinsure.local` to the Chennai DNS servers.

![DNS resolution flow in two rows. First row, left to right: a white node, the reporting server asks for the SQL name. A white node, on premises DNS with a conditional forwarder. A yellow node, the Private Resolver inbound endpoint at 10.100.4.4 in the hub. Second row: a yellow node, the private DNS zone privatelink.database, then a black node, the answer 10.110.2.5, the private endpoint IP.](../images/azure-hybrid-networking/1796034484227-461376114.png)

*On premises DNS hands Azure names to the resolver, which answers from the private zone.*

```powershell
Add-DnsServerConditionalForwarderZone -Name "privatelink.database.windows.net" -MasterServers 10.100.4.4 -ReplicationScope "Forest"
nslookup sql-claims-prod.database.windows.net
```

*Run on a Windows DNS server in Chennai, then test from a reporting server.*

```plaintext
Server:  dc01.corp.starinsure.local
Address:  10.50.1.10

Non-authoritative answer:
Name:    sql-claims-prod.privatelink.database.windows.net
Address:  10.110.2.5
Aliases:  sql-claims-prod.database.windows.net
```

---

## 7. Kartik's Network, Done Properly

1. **Audit ranges:** run the overlap check, rebuild the clashing spoke as 10.130.0.0/16.
2. **Build the hub:** GatewaySubnet /27, firewall subnet, resolver subnets, VPN gateway moved into the hub.
3. **Order ExpressRoute:** 1 Gbps at the Chennai peering location, private peering with BGP from the datacentre routers.
4. **Keep VPN as backup:** BGP on the tunnel so failover is automatic when the circuit drops.
5. **Peer spokes:** gateway transit on the hub, remote gateways on each spoke, check effective routes.
6. **Fix DNS:** Private Resolver inbound endpoint plus conditional forwarders for every privatelink zone in use.

> 💡 **What changed**
> 
> The 40 GB nightly sync finished in under 15 minutes over the circuit. During the next ISP maintenance window, BGP moved traffic to the VPN in seconds, and hospital desks saw nothing. Reporting servers resolved private IPs, and no one had to edit a hosts file again.

---

## 8. Common Myths

**✅ Pros**

- Reality: ExpressRoute is private but not encrypted by default; add MACsec or IPsec if policy needs it.
- Reality: connectivity alone is not enough; routing and DNS must be designed too.
- Reality: hub and spoke lets many VNets share one set of gateways through peering.
- Reality: a VPN backup on BGP gives automatic failover for a fraction of the cost of a second circuit.

**❌ Cons**

- Myth: ExpressRoute traffic is always encrypted because it is private.
- Myth: once the tunnel shows Connected, the hybrid network is done.
- Myth: every VNet needs its own VPN gateway to reach the datacentre.
- Myth: you need two ExpressRoute circuits before you have any redundancy.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Overlapping address ranges | Routes are ignored and some servers become unreachable | Keep one IP plan for all sites and check it in CI |
| GatewaySubnet too small or misnamed | Gateway creation fails or cannot grow later | Name it GatewaySubnet and use /27 or larger |
| Only one path to the datacentre | Every ISP blip is a production outage | ExpressRoute primary plus BGP VPN backup |
| Forgetting use remote gateways on spokes | Spokes cannot reach on premises | Set gateway transit on hub and remote gateways on spoke |
| Pointing on premises DNS at 168.63.129.16 | Queries never arrive, names resolve to public IPs | Forward to a Private Resolver inbound endpoint |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you connect a datacentre to Azure? | S2S VPN, ExpressRoute or both, with trade offs on bandwidth, latency, cost and setup time |
| Why hub and spoke? | Shared gateways, firewall and DNS; spokes use gateway transit through peering |
| How does failover between ExpressRoute and VPN work? | Both in GatewaySubnet, BGP on both, Azure prefers ExpressRoute for equal prefixes |
| On premises servers resolve a private endpoint to a public IP. Why? | No path to Azure DNS; use Private Resolver inbound endpoint and conditional forwarders |
| How do you debug a spoke that cannot reach on premises? | Learned routes on the gateway, effective routes on the NIC, peering flags, NSGs |

#### A weak answer and a strong one

> We connect on premises to Azure using a VPN gateway, or ExpressRoute if we need more speed.

> I design three things: the link, routing and DNS. We used a 1 Gbps ExpressRoute circuit with a BGP site to site VPN as backup in the hub's GatewaySubnet, spokes peered with gateway transit, and Azure DNS Private Resolver with conditional forwarders for privatelink zones. I verify with learned routes on the gateway and effective routes on a spoke NIC. Our nightly 40 GB sync dropped from four hours to under 15 minutes.

The strong answer shows a structure, explains failover and DNS, names the verification commands and ends with a measured result.

---

## 11. Try This Today

You can practise the routing half for free in about 30 minutes, without any gateway.

- **Build a hub and spoke:** create two VNets, 10.100.0.0/16 and 10.110.0.0/16, in one resource group on an Azure free account, and peer them both ways.
- **Add one VM:** create a free tier eligible B1s Linux VM in the spoke with no public IP.
- **Read the routes:** run `az network nic show-effective-route-table` on its NIC and find the VNetPeering line for the hub range.
- **Check your plan:** edit `check_ranges.py` with your home or office LAN range and see whether it clashes. Delete the resource group when done.

---

## 12. Key Takeaways

- Hybrid networking is three jobs: the link, routing and name resolution.
- Plan non overlapping address ranges across every site before building anything.
- Put gateways in a hub GatewaySubnet and let spokes use them through gateway transit.
- ExpressRoute gives private, predictable bandwidth; a BGP VPN makes a cheap, automatic backup.
- Use Azure DNS Private Resolver so on premises servers resolve private endpoints correctly.
- Next up is **VPN**, which goes deep into Azure VPN gateways, SKUs, IPsec settings and site to site configuration.
