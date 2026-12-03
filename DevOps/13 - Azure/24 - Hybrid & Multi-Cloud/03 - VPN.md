# VPN

*Azure › Hybrid & Multi-Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-vpn

Charvi was the only cloud engineer at a pharma distributor in Ahmedabad that supplied 260 chemist shops across Gujarat. The new order API ran on Azure in Central India. The stock system, an old ERP, still sat on servers in the company's own data centre. Every hour a script pushed a stock file over SFTP across the public internet, about 12 GB a day, through a firewall rule that allowed a list of Azure public IPs. Support engineers reached the Azure VMs with SSH on public addresses.

The finance team asked for a private link. A telecom partner quoted ₹2.4 lakh a month for a dedicated circuit and a ten week wait. Charvi proposed a site-to-site VPN instead: an encrypted tunnel over the internet lines the company already paid for. It went live on a Tuesday evening and the portal showed *Connected*. At 9 AM on Wednesday, 3,400 orders went out with wrong stock counts. The second warehouse, on a different subnet, had never synced. The tunnel was up, yet half the traffic was not using it.

![Map of this topic. A black header node reads VPN and points to six parts. Three VPN types: site, user and VNet. What enters the tunnel: prefixes and routes. Gateway and SKUs: VpnGw1AZ to VpnGw5AZ. Active-active and BGP: no single tunnel. Build a site-to-site with CLI and Terraform. Interview questions: what they really ask.](../images/azure-vpn/1796034186672-373925651.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Azure VPN Gateway Is

> 💡 **In one line**
> 
> Azure VPN Gateway is a managed virtual network gateway that sends encrypted IPsec or OpenVPN traffic between an Azure virtual network and other networks over the public internet, so on premises servers, laptops and other VNets can reach private Azure addresses.

A VPN is a tunnel. Packets are encrypted at one end, travel across the ordinary internet, and are decrypted at the other end. Nobody on the path can read or change them. Azure runs the Azure end for you as a pair of managed VMs that you never log into.

You use it in three shapes:

- **Site-to-site (S2S):** an IPsec tunnel between the Azure gateway and a VPN device in your office or data centre, such as a FortiGate, Palo Alto or Cisco firewall. Whole networks talk to whole networks.
- **Point-to-site (P2S):** individual laptops connect with a VPN client. Good for engineers working from home.
- **VNet-to-VNet:** an IPsec tunnel between two Azure VPN gateways, often across regions. VNet peering is usually simpler and faster, so this is less common today.

|  | Site-to-site VPN | ExpressRoute |
|---|---|---|
| Path | Encrypted over the public internet | Private circuit through a connectivity partner |
| Setup time | Hours | Weeks, because a circuit must be provisioned |
| Bandwidth | Up to about 10 Gbps aggregate on the largest SKU | 50 Mbps to 10 Gbps circuits, more with ExpressRoute Direct |
| Latency | Varies with the internet | Predictable |
| Common pattern | First link, small sites, backup path | Main link for heavy, steady traffic |

---

## 2. The Pieces and the SKU You Pick

A site-to-site setup always has the same four Azure objects.

- **GatewaySubnet:** a subnet with exactly this name inside the VNet. Microsoft recommends /27 or larger. Nothing else may be deployed in it.
- **Virtual network gateway:** the VPN gateway itself, with one or two Standard public IPs.
- **Local network gateway:** Azure's description of the other side: its public IP and the address ranges behind it, or its BGP details.
- **Connection:** joins the two gateways with a shared key and an IPsec policy.

![Site-to-site layout from top to bottom. The Ahmedabad data centre with 172.16.0.0/16 and the ERP servers connects to the on premises firewall with public IP 203.0.113.10. An edge labelled IPsec IKEv2, UDP 500 and 4500 leads to the Azure VPN gateway, a VpnGw2AZ in the GatewaySubnet, highlighted in yellow. The gateway sits in vnet-orders-cin with 10.20.0.0/16, which holds the order API VMs in snet-app 10.20.1.0/24, shown in black.](../images/azure-vpn/1796034187394-751709811.png)

*One tunnel joins two private networks across the public internet.*

The SKU decides throughput and how many tunnels and users you get. Microsoft is retiring the older non zone redundant VpnGw1 to VpnGw5 SKUs, so new gateways should use the AZ versions, which spread the gateway instances across availability zones.

| SKU | Aggregate throughput (approx.) | S2S tunnels (max) | P2S users with IKEv2 or OpenVPN (max) | BGP |
|---|---|---|---|---|
| VpnGw1AZ | 650 Mbps | 30 | 250 | Yes |
| VpnGw2AZ | 1 Gbps | 30 | 500 | Yes |
| VpnGw3AZ | 1.25 Gbps | 30 | 1,000 | Yes |
| VpnGw4AZ | 5 Gbps | 100 | 5,000 | Yes |
| VpnGw5AZ | 10 Gbps | 100 | 10,000 | Yes |

The Basic SKU still exists for tiny dev labs, but it has no BGP, no zone redundancy and no OpenVPN, so treat it as a toy. You can resize within the VpnGw family later, so start at the size your traffic needs today.

---

## 3. Building a Site-to-Site Tunnel

#### Create the gateway

```bash
az network vnet subnet create --resource-group rg-network-cin --vnet-name vnet-orders-cin \
  --name GatewaySubnet --address-prefixes 10.20.255.0/27

az network public-ip create --resource-group rg-network-cin --name pip-vpngw-1 \
  --sku Standard --allocation-method Static --zone 1 2 3

az network vnet-gateway create --resource-group rg-network-cin --name vpngw-orders-cin \
  --location centralindia --vnet vnet-orders-cin --public-ip-addresses pip-vpngw-1 \
  --gateway-type Vpn --vpn-type RouteBased --sku VpnGw2AZ \
  --vpn-gateway-generation Generation2 --no-wait
```

*Gateway creation usually takes 30 to 45 minutes, so `--no-wait` returns your terminal straight away.*

#### Describe the other side and connect

```bash
az network local-gateway create --resource-group rg-network-cin --name lgw-ahmedabad-dc \
  --gateway-ip-address 203.0.113.10 --local-address-prefixes 172.16.0.0/16

read -rs -p "Shared key: " PSK
az network vpn-connection create --resource-group rg-network-cin --name cn-orders-to-ahmedabad \
  --vnet-gateway1 vpngw-orders-cin --local-gateway2 lgw-ahmedabad-dc --shared-key "$PSK"
```

*`read -rs` keeps the shared key out of your shell history. The firewall team configures the same key and the Azure public IP on their side.*

Most companies pin the IPsec settings so both sides agree exactly, instead of relying on default proposals.

```bash
az network vpn-connection ipsec-policy add --resource-group rg-network-cin \
  --connection-name cn-orders-to-ahmedabad \
  --ike-encryption AES256 --ike-integrity SHA256 --dh-group DHGroup14 \
  --ipsec-encryption GCMAES256 --ipsec-integrity GCMAES256 --pfs-group PFS2048 \
  --sa-lifetime 27000 --sa-max-size 102400000
```

```bash
az network vpn-connection show --resource-group rg-network-cin --name cn-orders-to-ahmedabad \
  --query "{status:connectionStatus, inBytes:ingressBytesTransferred, outBytes:egressBytesTransferred}" -o table
```

Run a few minutes after the firewall side is configured, the output looks like this; your byte counts will differ.

```plaintext
Status     InBytes    OutBytes
---------  ---------  ----------
Connected  48211934   1290355712
```

#### The same tunnel in Terraform

Charvi later moved everything into Terraform so the test VNet got an identical gateway. This uses the azurerm 4.x provider.

```hcl
resource "azurerm_virtual_network_gateway" "orders" {
  name                = "vpngw-orders-cin"
  location            = "centralindia"
  resource_group_name = "rg-network-cin"
  type                = "Vpn"
  vpn_type            = "RouteBased"
  sku                 = "VpnGw2AZ"
  generation          = "Generation2"

  ip_configuration {
    name                 = "gw-ipconfig-1"
    public_ip_address_id = azurerm_public_ip.vpngw_1.id
    subnet_id            = azurerm_subnet.gateway.id
  }
}

resource "azurerm_local_network_gateway" "ahmedabad" {
  name                = "lgw-ahmedabad-dc"
  location            = "centralindia"
  resource_group_name = "rg-network-cin"
  gateway_address     = "203.0.113.10"
  address_space       = ["172.16.0.0/16", "172.17.10.0/24"]
}

resource "azurerm_virtual_network_gateway_connection" "ahmedabad" {
  name                       = "cn-orders-to-ahmedabad"
  location                   = "centralindia"
  resource_group_name        = "rg-network-cin"
  type                       = "IPsec"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.orders.id
  local_network_gateway_id   = azurerm_local_network_gateway.ahmedabad.id
  shared_key                 = var.vpn_shared_key

  ipsec_policy {
    ike_encryption   = "AES256"
    ike_integrity    = "SHA256"
    dh_group         = "DHGroup14"
    ipsec_encryption = "GCMAES256"
    ipsec_integrity  = "GCMAES256"
    pfs_group        = "PFS2048"
    sa_lifetime      = 27000
  }
}
```

*`var.vpn_shared_key` is declared as a sensitive variable and filled from Key Vault in the pipeline, never written in the file.*

---

## 4. How Azure Decides What Goes Into the Tunnel

This is where Charvi's Wednesday went wrong. A tunnel being *Connected* only means the two gateways agreed on keys. Whether a packet actually enters the tunnel depends on routes. With a static setup, the only ranges Azure sends into the tunnel are the ones listed on the local network gateway.

![Routing decision from top to bottom. The order API VM sends a packet to 172.17.10.25. A yellow decision node asks: is the prefix known to the gateway? If yes, the next hop is the VPN gateway and the packet is encrypted with ESP, and the warehouse server, shown in black, replies through the tunnel. If no, the next hop is the Internet, shown in grey, and the packet never reaches the data centre.](../images/azure-vpn/1796034188236-972042489.png)

*If the range is not on the local network gateway or learned over BGP, the packet takes the default internet route.*

```bash
az network nic show-effective-route-table --resource-group rg-orders-prod --name nic-vm-orders-01 \
  --query "value[].{source:source, state:state, prefix:addressPrefix[0], nextHop:nextHopType}" -o table
```

On Charvi's VM that Wednesday morning the output looked like this, trimmed to the routes that matter.

```plaintext
Source                 State    Prefix          NextHop
---------------------  -------  --------------  ---------------------
Default                Active   10.20.0.0/16    VnetLocal
VirtualNetworkGateway  Active   172.16.0.0/16   VirtualNetworkGateway
Default                Active   0.0.0.0/0       Internet
```

There it was. The second warehouse used `172.17.10.0/24`, which was not covered by `172.16.0.0/16`, so replies from Azure went towards the internet and died. The fix was one command.

```bash
az network local-gateway update --resource-group rg-network-cin --name lgw-ahmedabad-dc \
  --local-address-prefixes 172.16.0.0/16 172.17.10.0/24
```

> **Note**
> 
> If the on premises device is policy based, it also matches traffic by exact pairs of source and destination ranges, called traffic selectors. A range missing on either side breaks the flow even though the tunnel shows Connected. Route based devices with BGP avoid most of this.

---

## 5. Point-to-Site for Engineers at Home

Charvi also wanted the 35 support engineers off public SSH. Point-to-site gives each laptop its own encrypted tunnel. The modern choice is OpenVPN with Microsoft Entra ID sign-in, so access follows the same accounts, MFA and Conditional Access as email.

```bash
TENANT_ID=$(az account show --query tenantId -o tsv)
az network vnet-gateway update --resource-group rg-network-cin --name vpngw-orders-cin \
  --address-prefixes 172.31.100.0/24 \
  --client-protocol OpenVPN \
  --vpn-auth-type AAD \
  --aad-tenant "https://login.microsoftonline.com/$TENANT_ID/" \
  --aad-audience c632b3df-fb67-4d84-bdcf-b95ad541b5c8 \
  --aad-issuer "https://sts.windows.net/$TENANT_ID/"

az network vnet-gateway vpn-client generate --resource-group rg-network-cin --name vpngw-orders-cin -o tsv
```

*The address pool 172.31.100.0/24 is handed to laptops and must not overlap Azure or office ranges. The audience is the app ID Microsoft registers for the Azure VPN Client in the public cloud.*

The last command prints a short lived download link to a zip with the client profile. Engineers import it into the Azure VPN Client, sign in with their work account, and reach `10.20.1.0/24` directly. Public IPs on the VMs could then be removed.

| P2S authentication | Protocols | Good for |
|---|---|---|
| Microsoft Entra ID | OpenVPN | Company laptops, MFA and Conditional Access |
| Certificates | OpenVPN, IKEv2, SSTP | Devices without Entra accounts, older setups |
| RADIUS | OpenVPN, IKEv2, SSTP | Existing NPS or RADIUS servers on premises |

---

## 6. Active-Active and BGP

A single gateway already has two instances, but in the default active-standby mode one tunnel carries traffic and a failover can drop connections for a short while. In active-active mode both instances get their own public IP and each builds a tunnel to your device. With BGP, both tunnels carry routes and traffic, and losing one simply removes its routes.

```bash
az network public-ip create --resource-group rg-network-cin --name pip-vpngw-2 \
  --sku Standard --allocation-method Static --zone 1 2 3

az network vnet-gateway create --resource-group rg-network-cin --name vpngw-orders-cin \
  --location centralindia --vnet vnet-orders-cin \
  --public-ip-addresses pip-vpngw-1 pip-vpngw-2 \
  --gateway-type Vpn --vpn-type RouteBased --sku VpnGw2AZ \
  --vpn-gateway-generation Generation2 --asn 65515 --no-wait

az network local-gateway update --resource-group rg-network-cin --name lgw-ahmedabad-dc \
  --asn 65010 --bgp-peering-address 172.16.255.1

az network vpn-connection update --resource-group rg-network-cin --name cn-orders-to-ahmedabad \
  --enable-bgp true
```

*Two public IPs make a new gateway active-active; an existing one can be switched under Configuration in the portal. 65515 is the default ASN of an Azure VPN gateway, and 65010 is the private ASN of the office firewall.*

```bash
az network vnet-gateway list-bgp-peer-status --resource-group rg-network-cin --name vpngw-orders-cin \
  --query "value[].{neighbor:neighbor, asn:asn, state:state, routes:routesReceived}" -o table
```

Once the firewall team enabled BGP on their side, the output looked like this. The second row is the other gateway instance, which always peers internally.

```plaintext
Neighbor      Asn    State      Routes
------------  -----  ---------  --------
172.16.255.1  65010  Connected  3
10.20.255.5   65515  Connected  4
```

The three routes received were `172.16.0.0/16`, `172.17.10.0/24` and a new `172.17.20.0/24` for a third warehouse. Nobody had to edit the local network gateway for it, which is the whole point of BGP.

---

## 7. Charvi's Link, Fixed Properly

After the Wednesday scare, Charvi rebuilt the setup over two weeks.

1. **Write an address plan:** every on premises, Azure and P2S range on one page, with no overlaps.
2. **Resize and protect:** a zone redundant VpnGw2AZ, sized for the 12 GB daily sync plus headroom.
3. **Pin the crypto:** one custom IPsec policy agreed with the firewall team, the same on both ends.
4. **Go active-active with BGP:** two tunnels, routes learned automatically.
5. **Move people to P2S:** OpenVPN with Entra ID, then remove every public IP from the VMs.
6. **Watch it:** diagnostic logs to Log Analytics and an alert when a tunnel stays disconnected for five minutes.

The SFTP job was replaced by a direct private database sync that ran every five minutes instead of every hour. Stock errors dropped to zero in the next month. The ₹2.4 lakh circuit was postponed to the next financial year, and when it comes, the VPN stays as its backup path.

> 💡 **What changed**
> 
> Charvi stopped trusting the word Connected. A tunnel is only half of a VPN. The other half is routing, and once routes were learned through BGP and checked on a real VM, new warehouses joined without anyone touching Azure.

---

## 8. Common Myths

**✅ Pros**

- Reality: Connected only means keys were agreed; routes decide what flows.
- Reality: the gateway is managed, but SKU, mode and routing are your choices.
- Reality: VPN over the internet is encrypted end to end and is a valid production link for many companies.
- Reality: active-active with BGP removes most single tunnel outages.

**❌ Cons**

- Myth: if the portal says Connected, all traffic is flowing.
- Myth: Azure manages the gateway, so there is nothing to design.
- Myth: only ExpressRoute is good enough for production.
- Myth: one tunnel is fine because Azure handles failover silently.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| GatewaySubnet smaller than /27 | Later features or resizing need a rebuild | Create it at /27 or larger from day one |
| Missing ranges on the local network gateway | Some subnets silently use the internet route | List every range, or better, use BGP |
| Default IPsec proposals on both sides | Rekeys fail after hours and the tunnel flaps | Set one custom IPsec policy on both ends |
| P2S pool overlapping office ranges | Users at the office lose access | Pick a dedicated range in the address plan |
| Shared key pasted in scripts | The key ends up in Git and shell history | Read it at runtime or pull it from Key Vault |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| S2S, P2S and VNet-to-VNet? | Network to network, laptop to network, gateway to gateway, with real uses |
| What is a local network gateway? | Azure's record of the remote public IP and its ranges or BGP details |
| Tunnel Connected but no traffic, what next? | Effective routes, local ranges, traffic selectors, NSGs, on premises routes back |
| Active-standby or active-active? | Two public IPs, two tunnels, BGP for automatic failover |
| VPN or ExpressRoute? | Internet path versus private circuit, setup time, bandwidth, VPN as backup |

#### A weak answer and a strong one

> A VPN gateway connects on premises to Azure securely. You create it and give it the shared key.

> An Azure VPN gateway sits in GatewaySubnet, and for site-to-site you add a local network gateway for the remote device and a connection with a shared key and a pinned IPsec policy. I use a zone redundant AZ SKU in active-active mode with BGP, so routes are learned automatically. When a tunnel says Connected but an app fails, I check the NIC's effective routes first, because a missing prefix is the usual cause.

The strong answer names every object, explains the design choice and shows a real debugging habit.

---

## 11. Try This Today

Build a VNet-to-VNet tunnel in about two hours on an Azure free account. The starting credit covers a few hours of two small gateways; delete everything the same day.

- **Create two VNets:** `10.1.0.0/16` in Central India and `10.2.0.0/16` in South India, each with a /27 GatewaySubnet and a small app subnet.
- **Create two gateways:** VpnGw1AZ in each, with `--no-wait`, and go for chai while they build.
- **Connect them:** run `az network vpn-connection create` twice, once from each side, with `--vnet-gateway2` and the same shared key.
- **Prove it:** put a small VM in each app subnet, ping across, and read `show-effective-route-table` on both NICs.
- **Clean up:** `az group delete --name rg-vpn-lab --yes --no-wait`.

---

## 12. Key Takeaways

- Azure VPN Gateway gives encrypted site-to-site, point-to-site and VNet-to-VNet links over the internet.
- A site-to-site setup is a GatewaySubnet, a gateway, a local network gateway and a connection.
- Choose zone redundant AZ SKUs, and pin one IPsec policy on both ends.
- Connected means keys agreed; effective routes tell you what really enters the tunnel.
- Active-active with BGP gives two tunnels and learns new ranges automatically.
- Next up is **On-Premise Integration**, which builds on this tunnel to join identity, DNS, servers and files between your data centre and Azure.
