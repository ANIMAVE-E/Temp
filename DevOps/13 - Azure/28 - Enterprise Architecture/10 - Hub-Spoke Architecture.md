# Hub-Spoke Architecture

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-hub-spoke-architecture

Saanvi joined a logistics company in Hyderabad as its second platform engineer. The company ran 14 product teams on Azure, and every team had built its own virtual network over three years. Nine of those VNets had their own VPN gateway back to the Hyderabad warehouse data centre. Six had public IPs on VMs for SSH. Nobody could draw the network on one page.

The trouble surfaced on a Monday. The orders team needed to call the tracking API privately, and someone suggested peering every VNet with every other VNet. Saanvi did the maths: 14 VNets in a full mesh means 91 peerings, each one to create, secure and remember. The network bill was already ₹6.8 lakh a month, mostly gateways nobody had sized. The security team wanted one place to see and control traffic, and there was none. Saanvi proposed a hub-spoke design instead.

![Map of this topic. A black header node reads Hub-Spoke Architecture and points to six parts. Hub and spokes, one shared centre. VNet peering, which is not transitive. Inside the hub: firewall, gateway and Bastion. Spoke to spoke, route tables via the firewall. Mesh or Virtual WAN, when to pick which. Interview questions, what they really ask.](../images/azure-hub-spoke-architecture/1796033582522-96664963.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Hub-Spoke Architecture Is

> 💡 **In one line**
> 
> Hub-spoke is a network topology where one central virtual network, the hub, holds shared services like the firewall, VPN or ExpressRoute gateway and Bastion, and every workload virtual network, a spoke, connects only to the hub through VNet peering.

Think of a bus depot in a city. Every route starts and ends at the depot, where fuel, repairs and security checks live. Routes do not need their own depot. In the same way, spokes do not need their own gateway or firewall. They borrow the hub's.

This is the standard topology in the Azure landing zone guidance, and Microsoft offers two ways to build it: a hub VNet you manage yourself, or Azure Virtual WAN, where Microsoft manages the hub. This lesson builds the first one, because it shows every moving part.

---

## 2. What Lives in the Hub and What Lives in a Spoke

![Hub-spoke topology from top to bottom. Offices and the data centre connect over VPN or ExpressRoute to the hub VNet with address space 10.0.0.0/22, highlighted in yellow, which holds the firewall, gateway and Bastion. The hub connects by peering to three spokes in a row: the orders spoke at 10.1.0.0/22, the tracking spoke at 10.2.0.0/22 and the billing spoke at 10.3.0.0/22.](../images/azure-hub-spoke-architecture/1796033588498-208097269.png)

*One hub, many spokes. Spokes never peer with each other directly.*

| Component | Where it lives | Why |
|---|---|---|
| Azure Firewall | Hub, in AzureFirewallSubnet (/26) | One place to inspect and allow traffic |
| VPN or ExpressRoute gateway | Hub, in GatewaySubnet (/27 or larger) | One connection to offices, shared by all spokes |
| Azure Bastion | Hub, in AzureBastionSubnet (/26 or larger) | Admin access without public IPs on VMs |
| DNS Private Resolver | Hub | One DNS path between Azure and on premises |
| App VMs, AKS, App Service integration | Spokes | Each team owns its workload network |
| Private endpoints for team data | Usually spokes | Data stays close to the team that owns it |

Spokes usually sit in different subscriptions owned by different teams. The hub sits in a connectivity subscription owned by the platform team. That split is what lets 14 teams move fast without touching shared plumbing.

---

## 3. Building the Hub with Azure CLI

#### Plan addresses first

Peering fails if two VNets overlap, and fixing overlap later means rebuilding networks. Saanvi wrote the plan before any command.

```plaintext
Hub        vnet-hub-cin         10.0.0.0/22
  AzureFirewallSubnet           10.0.0.0/26
  GatewaySubnet                 10.0.0.64/27
  AzureBastionSubnet            10.0.0.128/26
Orders     vnet-orders-prod     10.1.0.0/22
Tracking   vnet-tracking-prod   10.2.0.0/22
Billing    vnet-billing-prod    10.3.0.0/22
On premises warehouse DC        172.16.0.0/16
```

*One /22 per spoke leaves room for 1,000 addresses each and never overlaps the data centre range.*

#### Create the hub network and firewall

```bash
az network vnet create \
  --resource-group rg-hub-network \
  --name vnet-hub-cin \
  --location centralindia \
  --address-prefixes 10.0.0.0/22 \
  --subnet-name AzureFirewallSubnet \
  --subnet-prefixes 10.0.0.0/26

az network vnet subnet create --resource-group rg-hub-network --vnet-name vnet-hub-cin \
  --name GatewaySubnet --address-prefixes 10.0.0.64/27
az network vnet subnet create --resource-group rg-hub-network --vnet-name vnet-hub-cin \
  --name AzureBastionSubnet --address-prefixes 10.0.0.128/26

az network firewall policy create --resource-group rg-hub-network --name fwp-hub --sku Standard
az network firewall create --resource-group rg-hub-network --name afw-hub-cin \
  --location centralindia --tier Standard --firewall-policy fwp-hub
az network firewall ip-config create --resource-group rg-hub-network --firewall-name afw-hub-cin \
  --name fw-ipconfig --public-ip-address pip-afw-hub --vnet-name vnet-hub-cin
```

*The subnet names AzureFirewallSubnet, GatewaySubnet and AzureBastionSubnet are fixed by Azure. The firewall commands need the azure-firewall CLI extension and an existing Standard public IP.*

```bash
az network firewall show --resource-group rg-hub-network --name afw-hub-cin \
  --query "ipConfigurations[0].privateIPAddress" -o tsv
```

```plaintext
10.0.0.4
```

Azure reserves the first four addresses in every subnet, so the firewall takes `10.0.0.4`. Every spoke route will point at this address.

---

## 4. Peering Spokes to the Hub

A peering is created from both sides. The hub side offers its gateway, and the spoke side agrees to use it.

```bash
HUB_ID=$(az network vnet show --resource-group rg-hub-network --name vnet-hub-cin --query id -o tsv)
SPOKE_ID=$(az network vnet show --resource-group rg-orders-prod --name vnet-orders-prod --query id -o tsv)

az network vnet peering create \
  --resource-group rg-hub-network --vnet-name vnet-hub-cin \
  --name hub-to-orders --remote-vnet "$SPOKE_ID" \
  --allow-vnet-access --allow-forwarded-traffic --allow-gateway-transit

az network vnet peering create \
  --resource-group rg-orders-prod --vnet-name vnet-orders-prod \
  --name orders-to-hub --remote-vnet "$HUB_ID" \
  --allow-vnet-access --allow-forwarded-traffic --use-remote-gateways
```

- **--allow-forwarded-traffic:** accepts packets that did not start in the peered VNet, which is exactly what traffic passing through the firewall looks like.
- **--allow-gateway-transit:** on the hub side, lets spokes use the hub's VPN or ExpressRoute gateway.
- **--use-remote-gateways:** on the spoke side, uses that gateway. It fails if the hub has no gateway yet, so add it after the gateway exists.

```bash
az network vnet peering list --resource-group rg-hub-network --vnet-name vnet-hub-cin \
  --query "[].{name:name, state:peeringState, sync:peeringSyncLevel}" -o table
```

```plaintext
Name             State      Sync
---------------  ---------  -----------
hub-to-orders    Connected  FullyInSync
hub-to-tracking  Connected  FullyInSync
hub-to-billing   Connected  FullyInSync
```

Most teams keep this in Terraform so every new spoke gets the same flags. This is the spoke side with the azurerm provider.

```hcl
resource "azurerm_virtual_network_peering" "orders_to_hub" {
  name                         = "orders-to-hub"
  resource_group_name          = "rg-orders-prod"
  virtual_network_name         = "vnet-orders-prod"
  remote_virtual_network_id    = var.hub_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  use_remote_gateways          = true
}
```

---

## 5. Spoke to Spoke Traffic Through the Firewall

Here is the rule that surprises most people: **VNet peering is not transitive**. Orders is peered with the hub, tracking is peered with the hub, but orders cannot reach tracking through the hub on its own. You need a router in the middle, and in this design that is Azure Firewall.

![Spoke to spoke flow in two rows. First row from left to right: the orders VM at 10.1.1.4, then a route table sending 10.0.0.0/8 to 10.0.0.4, highlighted in yellow, then the peering to the hub with forwarded traffic on. This leads down to the second row: Azure Firewall with a rule allowing orders to tracking, highlighted in yellow, then the peering from the hub to the tracking spoke, then the tracking API at 10.2.1.4 on port 443, shown in black.](../images/azure-hub-spoke-architecture/1796033589982-674007118.png)

*A user defined route sends the packet to the firewall, and the firewall decides.*

```bash
az network route-table create --resource-group rg-orders-prod --name rt-orders-via-hub \
  --disable-bgp-route-propagation true

az network route-table route create --resource-group rg-orders-prod --route-table-name rt-orders-via-hub \
  --name private-via-firewall --address-prefix 10.0.0.0/8 \
  --next-hop-type VirtualAppliance --next-hop-ip-address 10.0.0.4
az network route-table route create --resource-group rg-orders-prod --route-table-name rt-orders-via-hub \
  --name internet-via-firewall --address-prefix 0.0.0.0/0 \
  --next-hop-type VirtualAppliance --next-hop-ip-address 10.0.0.4

az network vnet subnet update --resource-group rg-orders-prod --vnet-name vnet-orders-prod \
  --name snet-app --route-table rt-orders-via-hub
```

*Send private and internet traffic to the firewall. The tracking spoke gets the same table so replies come back the same way.*

Check what a VM's network card really uses. The output below is trimmed to the routes that matter.

```bash
az network nic show-effective-route-table --resource-group rg-orders-prod --name nic-vm-orders-01 -o table
```

```plaintext
Source    State    Address Prefix    Next Hop Type     Next Hop IP
--------  -------  ----------------  ----------------  -------------
Default   Active   10.1.0.0/22       VnetLocal
Default   Active   10.0.0.0/22       VNetPeering
Default   Invalid  0.0.0.0/0         Internet
User      Active   10.0.0.0/8        VirtualAppliance  10.0.0.4
User      Active   0.0.0.0/0         VirtualAppliance  10.0.0.4
```

The local VNet and the hub keep their more specific routes. Everything else private, like 10.2.0.0/22, now goes to the firewall. Then one rule in the firewall policy allows exactly the call the orders team asked for.

```bash
az network firewall policy rule-collection-group create --resource-group rg-hub-network \
  --policy-name fwp-hub --name rcg-spokes --priority 200

az network firewall policy rule-collection-group collection add-filter-collection \
  --resource-group rg-hub-network --policy-name fwp-hub \
  --rule-collection-group-name rcg-spokes \
  --name allow-orders-to-tracking --collection-priority 210 --action Allow \
  --rule-name orders-to-tracking-api --rule-type NetworkRule \
  --source-addresses 10.1.0.0/22 --destination-addresses 10.2.1.4 \
  --destination-ports 443 --ip-protocols TCP
```

> **Note**
> 
> Azure Firewall denies traffic that no rule allows. So adding a spoke gives it no access to other spokes until someone writes a rule, which is the safe default the security team wanted.

---

## 6. Hub-Spoke Compared With Mesh and Virtual WAN

|  | Full mesh peering | Self managed hub-spoke | Azure Virtual WAN |
|---|---|---|---|
| Peerings for 14 VNets | 91 | 14 | 14 hub connections |
| Who runs the hub | No hub | Your platform team | Microsoft manages the virtual hub |
| Central inspection | Hard, traffic goes direct | Azure Firewall or a partner NVA | Secured virtual hub with Azure Firewall |
| Spoke to spoke routing | Direct | Route tables you write | Built in, set with routing intent |
| Best fit | Two or three VNets | Most single region estates, full control | Many regions and branches |

Azure Virtual Network Manager can also create and keep hub-spoke peerings for you from a connectivity configuration, which helps when spokes are added every week.

---

## 7. Saanvi's Network, Rebuilt Properly

The migration ran over six weekends, one or two spokes at a time.

1. **Plan:** a non overlapping address plan; two VNets that overlapped were rebuilt first.
2. **Build the hub:** a connectivity subscription with Azure Firewall, one ExpressRoute gateway and Bastion.
3. **Peer each spoke:** gateway transit on the hub side, remote gateways on the spoke side.
4. **Route through the firewall:** route tables on every spoke subnet, then firewall rules for real flows only.
5. **Remove the old pieces:** nine spoke gateways deleted, public IPs removed from VMs, SSH through Bastion.
6. **Guard it:** an Azure Policy that denies new public IPs on network interfaces in spoke subscriptions.

The orders team got its private call to the tracking API through one firewall rule. Peerings went from a possible 91 to 14, gateways from nine to one, and the monthly network bill fell from ₹6.8 lakh to about ₹4.1 lakh. For the first time the security team had firewall logs showing which spoke talked to which.

> 💡 **What changed**
> 
> Saanvi did not add more connections. The design moved shared things into one place and made every spoke follow the same pattern, so a new team now gets a VNet, a peering and a route table in an afternoon.

---

## 8. Common Myths

**✅ Pros**

- Reality: peering is not transitive, so spokes need a firewall or router with route tables to talk.
- Reality: the hub is shared plumbing; workloads belong in spokes.
- Reality: Virtual WAN is the same hub-spoke idea with a Microsoft managed hub.
- Reality: a /22 per spoke and a written plan avoid painful rebuilds later.

**❌ Cons**

- Myth: once two spokes peer with the hub, they can reach each other.
- Myth: put shared apps in the hub because everyone can reach it.
- Myth: Virtual WAN replaces hub-spoke with something different.
- Myth: address ranges can be sorted out after go live.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Overlapping spoke address ranges | Peering cannot be created | Write an address plan before the first VNet |
| Forgetting allow forwarded traffic | Packets through the firewall are dropped | Set it on both sides of every peering |
| Route table on only one spoke | Replies take a different path and fail | Apply matching route tables to both spokes |
| Using remote gateways before the gateway exists | The peering command fails | Create the hub gateway first, then peer |
| Wide any to any firewall rules | The hub inspects nothing useful | Allow specific sources, destinations and ports |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is hub-spoke? | Central hub with shared services, spokes peered only to the hub |
| Is VNet peering transitive? | No; spoke to spoke needs a firewall or NVA and route tables |
| What do gateway transit and use remote gateways do? | Hub shares its VPN or ExpressRoute gateway, spokes use it |
| Hub-spoke or Virtual WAN? | Self managed for control, Virtual WAN for many regions and branches |
| How do you add a spoke safely? | Non overlapping range, peering from IaC, route table, deny by default rules |

#### A weak answer and a strong one

> Hub-spoke is when you connect all the VNets to one VNet so everything can talk to everything.

> Hub-spoke puts the firewall, gateway and Bastion in one hub VNet and peers each workload VNet only to the hub. Peering is not transitive, so spoke to spoke goes through Azure Firewall using route tables with the firewall as next hop, and the firewall denies anything without a rule. At my last company we moved 14 VNets to this and cut gateways from nine to one.

The strong answer explains the non transitive rule, the routing that fixes it and a real result.

---

## 11. Try This Today

Build a tiny hub-spoke on a free Azure account in about 40 minutes. Skip the firewall and gateway so it costs almost nothing.

- **Create three VNets:** `vnet-hub` 10.0.0.0/22, `vnet-a` 10.1.0.0/22 and `vnet-b` 10.2.0.0/22 in one resource group.
- **Peer a and b to the hub:** use `az network vnet peering create` from both sides with `--allow-vnet-access`.
- **Prove it is not transitive:** put a small VM in a and in b, then ping b from a. It fails, even though both peer with the hub.
- **Inspect routes:** run `az network nic show-effective-route-table` on the VM in a and look for 10.2.0.0/22. It is not there.
- **Clean up:** `az group delete --name rg-hubspoke-lab --yes`.

---

## 12. Key Takeaways

- Hub-spoke puts shared services in one hub VNet and connects every workload VNet to it with peering.
- Peering is not transitive, so spoke to spoke traffic needs route tables pointing at a firewall or NVA.
- Gateway transit lets every spoke share one VPN or ExpressRoute gateway.
- Plan non overlapping address ranges before building anything.
- Virtual WAN is the Microsoft managed version of the same idea, suited to many regions and branches.
- Next up is **Zero Trust Architecture**, which builds on this network by verifying every request on identity and device, not on which VNet it came from.
