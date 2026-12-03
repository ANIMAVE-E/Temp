# Hybrid Cloud

*Azure › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-hybrid-cloud

Harsh was the only cloud engineer at an auto components maker in Chakan, near Pune. The company had three plants, 640 employees and an ERP on 38 servers in its own small data centre. In March the sales team launched a dealer portal on Azure in Central India,, and every dealer order had to reach the ERP to check stock.

The portal and the ERP were joined by one site to site VPN running over a 200 Mbps business internet line. That tunnel dropped three or four times a week, for anything between two and twelve minutes. In one bad week 2,300 dealer orders failed with timeouts, and the sales head started calling Harsh directly. Staff also had separate passwords for the office network and Azure, the portal config had ERP IP addresses typed in by hand, and no single screen showed both sides.

The ERP could not simply move to Azure. It talked to machines on the plant floor that needed answers in a few milliseconds, and the hardware lease ran for four more years. Harsh needed both worlds to work as one system. That is hybrid cloud, and this lesson follows how Harsh built it properly.

![Map of this topic. A black header node reads Hybrid Cloud and points to six parts in a dashed box. The network link, VPN or ExpressRoute, in yellow. One identity, Entra Connect sync, in yellow. Names everywhere, DNS Private Resolver, in white. One view, Arc, Monitor and Resource Graph, in white. Harsh's rollout, dealer orders stop failing, in white. Interview questions, what they really ask, in grey.](../images/azure-hybrid-cloud/1796034176404-104216116.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Hybrid Cloud Really Means

> 💡 **In one line**
> 
> Hybrid cloud means running some workloads in your own data centre and some in a public cloud like Azure, joined by a private network, one identity system, shared DNS and one management plane, so they behave like a single environment.

Servers in two places are just two islands. Real hybrid needs these layers working across both sides.

| Layer | What it solves | Main Azure services |
|---|---|---|
| Network | Private, reliable traffic between the data centre and Azure | VPN Gateway, ExpressRoute |
| Identity | One user account and one password everywhere | Microsoft Entra ID with Entra Connect Sync or Cloud Sync |
| Name resolution | Both sides can find each other's servers by name | Azure DNS Private Resolver, on premises DNS |
| Management | One place for inventory, policy, updates and monitoring | Azure Arc, Azure Monitor, Azure Update Manager, Defender for Cloud |
| Data and platform | Files, databases and Azure services close to the plant | Azure File Sync, Azure Local, Azure Backup |

Companies stay hybrid for real reasons: low latency to plant equipment, hardware already paid for, data placement rules, or a long migration.

---

## 2. Choosing the Network Link

|  | Site to Site VPN | ExpressRoute |
|---|---|---|
| Path | Encrypted IPsec tunnel over the public internet | Private circuit through a connectivity provider, not the internet |
| Bandwidth | Limited by your internet line and gateway SKU | Fixed circuit sizes from 50 Mbps up to 10 Gbps, more with ExpressRoute Direct |
| Latency | Changes with internet conditions | Steady and predictable |
| Encryption | Always encrypted by IPsec | Private but not encrypted by default; add MACsec or IPsec if needed |
| Setup time | Hours, mostly waiting for the gateway | Days to weeks, the provider has to provision it |
| Typical use | Small sites, dev, backup path | Production traffic between data centre and Azure |

![Hybrid network for Harsh's company from top to bottom. The Chakan data centre with 192.168.0.0/16 and the ERP connects to the edge routers running BGP with ASN 65010. From the routers, a solid arrow labelled primary goes to the yellow ExpressRoute circuit at the Mumbai peering location with 1 Gbps, and a dotted arrow labelled backup goes to a grey Site to Site VPN, IPsec over the internet. Both paths reach the yellow hub VNet gateways, ErGw1AZ and VpnGw2AZ, which lead to the black spoke VNet where the dealer portal runs on AKS.](../images/azure-hybrid-cloud/1796034177862-836850411.png)

*ExpressRoute carries production traffic. The VPN waits as a backup over the internet line.*

Both gateways can live in the same hub VNet as long as the `GatewaySubnet` is a /27 or larger. When the same routes arrive over both paths, Azure prefers ExpressRoute, and if the circuit goes down, BGP withdraws those routes and traffic shifts to the VPN.

---

## 3. Building the Link: VPN First, ExpressRoute Next

Harsh started with a proper VPN, because ExpressRoute provisioning would take a few weeks. The hub VNet needs a subnet named exactly `GatewaySubnet`.

```bash
az network vnet create -g rg-hybrid -n vnet-hub --location centralindia \
  --address-prefixes 10.20.0.0/16 \
  --subnet-name GatewaySubnet --subnet-prefixes 10.20.255.0/27

az network public-ip create -g rg-hybrid -n pip-vpngw --sku Standard --zone 1 2 3

az network vnet-gateway create -g rg-hybrid -n vpngw-hub --vnet vnet-hub \
  --public-ip-addresses pip-vpngw --gateway-type Vpn --vpn-type RouteBased \
  --sku VpnGw2AZ --asn 65515 --no-wait
```

*A zone redundant VPN gateway with BGP. Creating the gateway can take 45 minutes or more, so `--no-wait` returns straight away.*

Next comes the local network gateway, which is Azure's description of the data centre: its public IP, its address ranges and its BGP details. Then the connection ties the two together with a shared key.

```bash
az network local-gateway create -g rg-hybrid -n lgw-chakan \
  --gateway-ip-address 203.0.113.10 --local-address-prefixes 192.168.0.0/16 \
  --asn 65010 --bgp-peering-address 192.168.255.1

az network vpn-connection create -g rg-hybrid -n cn-chakan-vpn \
  --vnet-gateway1 vpngw-hub --local-gateway2 lgw-chakan \
  --shared-key "$VPN_PSK" --enable-bgp

az network vpn-connection show -g rg-hybrid -n cn-chakan-vpn \
  --query connectionStatus -o tsv
```

*The shared key comes from an environment variable, never typed into scripts. The edge router on premises gets the same key and the Azure gateway's public IP.*

```plaintext
Connected
```

#### Adding ExpressRoute

For the production path, Harsh ordered a 1 Gbps circuit from a connectivity provider at the Mumbai peering location. The circuit is created in Azure first, and its service key goes to the provider.

```bash
az network express-route create -g rg-hybrid -n er-chakan-mumbai \
  --peering-location Mumbai --provider "Tata Communications" \
  --bandwidth 1000 --sku-tier Standard --sku-family MeteredData

az network express-route show -g rg-hybrid -n er-chakan-mumbai \
  --query "{key:serviceKey, provider:serviceProviderProvisioningState}"
```

*Bandwidth is in Mbps. Pick the provider and peering location from `az network express-route list-service-providers`.*

```plaintext
{
  "key": "6b1f4c2e-93d7-4a0e-b8f5-2d4c7e1a9f30",
  "provider": "NotProvisioned"
}
```

When the provider finishes, the state becomes `Provisioned`. Layer 3 providers set up private peering for you; with layer 2 you do it yourself. Then connect the circuit to an `ErGw1AZ` gateway in the same hub:

```bash
az network express-route peering create -g rg-hybrid --circuit-name er-chakan-mumbai \
  --peering-type AzurePrivatePeering --peer-asn 65010 --vlan-id 210 \
  --primary-peer-subnet 172.16.0.0/30 --secondary-peer-subnet 172.16.0.4/30

az network vpn-connection create -g rg-hybrid -n cn-chakan-er \
  --vnet-gateway1 ergw-hub --express-route-circuit2 er-chakan-mumbai
```

*Every circuit has a primary and a secondary link, each needing its own /30 for BGP.*

---

## 4. One Identity Across Both Sides

Two passwords per person is a security risk: leavers get disabled in one place but not the other. Harsh installed **Microsoft Entra Connect Sync** on a Windows Server in the data centre. It reads users and groups from Active Directory and writes them to Microsoft Entra ID, with password hash sync so the same password works for Azure, Microsoft 365 and the portal admin pages.

The lighter **Entra Cloud Sync** agent is a good first choice for new setups when its features are enough. Either way, sync runs every 30 minutes by default:

```powershell
Get-ADSyncScheduler
```

*Run on the Entra Connect Sync server. The output below is from Harsh's server; your times will differ.*

```plaintext
AllowedSyncCycleInterval            : 00:30:00
CurrentlyEffectiveSyncCycleInterval : 00:30:00
CustomizedSyncCycleInterval         :
NextSyncCyclePolicyType             : Delta
NextSyncCycleStartTimeInUTC         : 11/30/2026 6:42:10 AM
PurgeRunHistoryInterval             : 7.00:00:00
SyncCycleEnabled                    : True
MaintenanceEnabled                  : True
StagingModeEnabled                  : False
SchedulerSuspended                  : False
SyncCycleInProgress                 : False
```

To push a new joiner through without waiting, trigger a delta sync:

```powershell
Start-ADSyncSyncCycle -PolicyType Delta
```

```plaintext
Result
------
Success
```

---

## 5. Names That Resolve Everywhere

Hard coded ERP IPs broke the portal whenever a server moved. **Azure DNS Private Resolver**, a managed service in the hub VNet, fixes DNS in both directions.

- **Azure to on premises:** an outbound endpoint plus a forwarding ruleset sends queries for `corp.local` to the data centre DNS servers.
- **On premises to Azure:** an inbound endpoint gets a private IP, and on premises DNS forwards Azure private zones such as `privatelink.database.windows.net` to it.

![Name lookup from Azure to on premises. Top row from left to right: the portal pod calls erp.corp.local, then the Private Resolver outbound endpoint in yellow, then a forwarding rule that sends corp.local to 192.168.10.5. Second row: the on premises DNS server answers with 192.168.40.12, then the portal makes an HTTPS call to the ERP API over the private link, shown in black.](../images/azure-hybrid-cloud/1796034178606-218633888.png)

*The portal asks for a name. The resolver forwards it, and the answer comes from the data centre's own DNS.*

```bash
az dns-resolver forwarding-rule create -g rg-hybrid \
  --ruleset-name frs-hub --name corp-local --domain-name "corp.local." \
  --forwarding-rule-state Enabled \
  --target-dns-servers '[{ip-address:"192.168.10.5",port:53},{ip-address:"192.168.10.6",port:53}]'
```

*The domain name ends with a dot. Two target servers keep lookups working when one DNS server is patched.*

On the Windows DNS servers in Chakan, one conditional forwarder sends Azure private endpoint names to the resolver's inbound IP:

```powershell
Add-DnsServerConditionalForwarderZone -Name "privatelink.database.windows.net" `
  -MasterServers 10.20.0.4 -ReplicationScope "Forest"
```

---

## 6. One View of Every Server

The 38 data centre servers were invisible in the Azure portal. **Azure Arc** fixes that by installing the Connected Machine agent on each server, which turns it into an Azure resource of type `Microsoft.HybridCompute/machines`. From then on, Azure Policy, Azure Monitor, Azure Update Manager and Defender for Cloud treat it much like a VM in Azure.

With everything in Azure Resource Manager, one Resource Graph query counts both sides:

```bash
az graph query -q "Resources | where type in~ ('microsoft.compute/virtualmachines', 'microsoft.hybridcompute/machines') | summarize machines = count() by type" \
  --query "data" -o table
```

*Needs the `resource-graph` CLI extension. Output from Harsh's subscription.*

```plaintext
Machines    Type
----------  ----------------------------------
12          microsoft.compute/virtualmachines
38          microsoft.hybridcompute/machines
```

Harsh also added a small script to the team's runbook to check both network paths in one go:

```bash
#!/usr/bin/env bash
set -euo pipefail

rg="rg-hybrid"

vpn=$(az network vpn-connection show -g "$rg" -n cn-chakan-vpn --query connectionStatus -o tsv)
er=$(az network express-route show -g "$rg" -n er-chakan-mumbai --query serviceProviderProvisioningState -o tsv)

printf 'VPN tunnel:        %s\n' "$vpn"
printf 'ExpressRoute:      %s\n' "$er"

if [[ "$vpn" != "Connected" || "$er" != "Provisioned" ]]; then
  echo "One hybrid path is not healthy" >&2
  exit 1
fi
```

*check-links.sh: a quick health check for both paths.*

```plaintext
VPN tunnel:        Connected
ExpressRoute:      Provisioned
```

For workloads that need Azure services inside the plant, these options also exist:

| Option | What it is | When it fits |
|---|---|---|
| Azure Arc | Agent that projects existing servers, Kubernetes clusters and SQL Server into Azure | You keep current hardware and want one control plane |
| Azure Local | Microsoft validated hardware running Azure VMs and AKS on premises (formerly Azure Stack HCI) | Low latency apps at a plant or branch |
| Azure Stack Hub | An integrated system that runs a subset of Azure services, even disconnected | Sites that can be offline for long periods |
| Azure File Sync | Syncs Windows file servers to Azure Files with cloud tiering | File shares that must stay local but need cloud backup |

> 💡 **The real goal**
> 
> Hybrid is finished when the team can answer three questions in one place: can the two sides talk, who is allowed in, and is everything healthy.

---

## 7. Harsh's Rollout, Step by Step

1. **Map the dependencies:** list every call from the portal to the ERP, with ports and hostnames. There were 14.
2. **Fix the VPN first:** rebuild it on a zone redundant VpnGw2AZ gateway with BGP, so it can serve as a backup later.
3. **Order ExpressRoute:** 1 Gbps at the Mumbai peering location, connected to an ErGw1AZ gateway in the same hub.
4. **Sync identity:** Entra Connect Sync with password hash sync, then turn on multifactor authentication for Azure access.
5. **Replace IPs with names:** Private Resolver, forwarding rules and conditional forwarders, then change the portal config to `erp.corp.local`.
6. **Onboard servers to Arc:** all 38 servers, with Azure Monitor and Update Manager on the same schedules as Azure VMs.
7. **Test failover:** shut down the primary ExpressRoute link in a planned window and watch traffic move.

In the failover test, traffic moved to the VPN in under a minute and the portal showed no failed orders. Over the next 60 days, not one dealer order timed out because of the link. The circuit and provider line cost about ₹1.9 lakh a month, approved in one meeting after the 2,300 failed orders.

---

## 8. Common Myths

**✅ Pros**

- Reality: hybrid is often the right long term design, not only a step during migration.
- Reality: ExpressRoute is private but not encrypted by default, so sensitive traffic may still need MACsec or IPsec.
- Reality: Arc gives on premises servers Azure policy, updates and monitoring without moving them.

**❌ Cons**

- Myth: hybrid cloud just means you have not finished migrating yet.
- Myth: ExpressRoute traffic is encrypted because it avoids the internet.
- Myth: servers outside Azure cannot be managed from the Azure portal.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Overlapping address ranges | Azure VNet and data centre both use 10.0.0.0/16, routing breaks | Plan non overlapping ranges before creating any VNet |
| GatewaySubnet smaller than /27 | Cannot add ExpressRoute and VPN gateways side by side later | Create a /27 or larger GatewaySubnet on day one |
| Hard coding IP addresses | Apps break when servers move or fail over | Use hybrid DNS with the Private Resolver |
| Only one ExpressRoute path | A single provider outage stops all traffic | Use both circuit links and keep a VPN backup |
| Never testing failover | The backup path fails on the day it is needed | Run a planned failover test every quarter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is hybrid cloud? | On premises plus Azure joined by network, identity, DNS and management, with reasons to stay hybrid |
| VPN or ExpressRoute? | Internet IPsec versus private circuit, bandwidth, latency, encryption, VPN as backup |
| How do apps in Azure resolve on premises names? | DNS Private Resolver outbound endpoint and forwarding ruleset, inbound endpoint for the reverse |
| How do you give users one identity? | Entra Connect Sync or Cloud Sync, password hash sync, MFA |
| How do you manage servers outside Azure? | Azure Arc Connected Machine agent, then Policy, Monitor, Update Manager |

#### A weak answer and a strong one

> Hybrid cloud is when you use both on premises and cloud together. We connect them with a VPN.

> Hybrid cloud is on premises and Azure working as one environment. We carried production traffic on a 1 Gbps ExpressRoute circuit with a BGP site to site VPN as backup, synced Active Directory to Entra ID, used DNS Private Resolver so the portal called the ERP by name, and onboarded 38 servers to Azure Arc. A planned failover moved traffic to the VPN in under a minute.

The strong answer covers every layer and ends with a real test result.

---

## 11. Try This Today

You can practise the hybrid network without a data centre by using two VNets in the same free or pay as you go subscription. Gateways are billed by the hour, so delete everything the same day.

- **Create two VNets:** `vnet-azure` with 10.20.0.0/16 and `vnet-onprem` with 192.168.0.0/16, each with a /27 `GatewaySubnet`.
- **Create two VPN gateways:** use the `VpnGw1AZ` SKU with Standard public IPs and wait for both to finish.
- **Connect them:** create a VNet to VNet connection in each direction with the same shared key, then check `connectionStatus` shows *Connected*.
- **Test it:** put a small VM in each VNet and ping one from the other using private IPs.
- **Clean up:** run `az group delete -n rg-hybrid-lab --yes --no-wait` so the gateways stop billing.

---

## 12. Key Takeaways

- Hybrid cloud means network, identity, DNS and management working across the data centre and Azure, not just servers in two places.
- ExpressRoute gives private, steady bandwidth; a BGP site to site VPN is a cheap backup path.
- Plan non overlapping address ranges and a /27 or larger GatewaySubnet before building anything.
- Entra Connect Sync or Cloud Sync gives every person one identity, and DNS Private Resolver lets both sides use names.
- Azure Arc brings on premises servers into Azure Policy, Monitor and Update Manager.
- Next up is **Azure Arc**, which shows how to onboard servers, Kubernetes clusters and SQL Server into Azure and manage them like native resources.
