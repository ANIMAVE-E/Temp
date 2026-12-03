# On-Premise Integration

*Azure › Hybrid & Multi-Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-on-premise-integration

Aarav ran the platform team at a general insurance company in Mumbai with 3,000 employees and 42 branch offices. Over one quarter the team moved the claims portal to Azure. The database became Azure SQL with a private endpoint and public access turned off, exactly as the security review asked. The site-to-site VPN from the Lower Parel data centre was up. The go live on a Saturday night looked perfect from Azure.

On Monday at 10 AM the branch reporting servers, still in the data centre, started failing. They looked up `claimsdb.database.windows.net`, got a public IP, and were refused because public access was off. 1,200 claims sat unapproved for six hours while Aarav's team pasted IPs into hosts files. The same week, staff complained about a second password for the Azure portal, and the auditors asked for a patch report covering both the Azure VMs and the 60 servers still on premises. The VPN had joined the networks. Nothing else was joined yet.

![Map of this topic. A black header node reads On-Premise Integration and points to six parts. Four layers: identity, DNS, servers and data. Servers via Azure Arc, one control plane. Hybrid identity with Entra Connect Sync. Files and apps: File Sync, Relay and the data gateway. Hybrid DNS with DNS Private Resolver. Interview questions: what they really ask.](../images/azure-on-premise-integration/1796034388028-318226551.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What On-Premise Integration Means

> 💡 **In one line**
> 
> On-premise integration is the work of making your own data centre and Azure behave like one estate: one identity for every user, one DNS that resolves private names both ways, one place to manage and patch every server, and safe paths for files and apps that still live on premises.

A VPN or ExpressRoute link is only the road. Integration is everything that has to travel on it. Aarav's Monday failure was not a network problem at all; the packets would have flowed fine if the name had resolved to the private IP.

| Layer | Question it answers | Azure service most teams use |
|---|---|---|
| Network | Can packets reach each other privately? | VPN Gateway or ExpressRoute |
| Identity | Is a user the same person in both places? | Microsoft Entra Connect Sync or Entra Cloud Sync |
| DNS | Does a name give the right private IP from both sides? | Azure DNS Private Resolver with conditional forwarders |
| Management | Can one team see, patch and govern every server? | Azure Arc-enabled servers, Azure Update Manager, Azure Monitor |
| Data and apps | Can files and old apps stay on premises safely? | Azure File Sync, App Service Hybrid Connections, on-premises data gateway |

---

## 2. Hybrid Identity: One Account in Both Places

The company already had Active Directory Domain Services on two domain controllers. Creating separate cloud accounts would mean two passwords, two leavers processes and two audit trails. Instead, a sync engine copies users and groups from Active Directory into Microsoft Entra ID.

![Identity sync from top to bottom. Active Directory with 3,000 users on premises feeds Entra Connect Sync, which runs a delta sync every 30 minutes, highlighted in yellow. It writes to Microsoft Entra ID, which holds the same users with hashed passwords, also yellow. The result, shown in black, is one sign-in everywhere: Azure RBAC, Microsoft 365 and VPN.](../images/azure-on-premise-integration/1796034389567-714166102.png)

*Active Directory stays the source of truth; Entra ID gets a synced copy.*

| Sign-in method | How the password is checked | When to pick it |
|---|---|---|
| Password hash sync | Entra ID checks a hash of the password hash | Default choice; works even if the data centre is down |
| Pass-through authentication | A small agent on premises checks against AD | Policy says passwords must be validated on premises |
| Federation with AD FS | Your own AD FS servers handle sign-in | Legacy needs like smart card rules; most teams move away from it |

Two sync tools exist. **Entra Connect Sync** is a Windows Server app with a full sync engine and many options. **Entra Cloud Sync** uses light agents and is configured from the cloud, and you can run several agents for high availability. Aarav kept Connect Sync because of a few custom attribute rules. On the sync server, two PowerShell commands answer most questions.

```powershell
Get-ADSyncScheduler
Start-ADSyncSyncCycle -PolicyType Delta
```

*Run on the Entra Connect server in an elevated PowerShell. The second command pushes a change now instead of waiting for the next cycle.*

On Aarav's sync server the output looked like this, trimmed; your times will differ.

```plaintext
AllowedSyncCycleInterval            : 00:30:00
CurrentlyEffectiveSyncCycleInterval : 00:30:00
NextSyncCyclePolicyType             : Delta
NextSyncCycleStartTimeInUTC         : 30-11-2026 05:00:12
SyncCycleEnabled                    : True
StagingModeEnabled                  : False

Result
------
Success
```

> **Note**
> 
> Keep a second Connect Sync server in staging mode. If the active one dies, you switch the staging server to active instead of rebuilding sync from scratch during an incident.

---

## 3. Hybrid DNS: Where Monday Went Wrong

A private endpoint gives Azure SQL a private IP, `10.20.2.5`, and a record in the private DNS zone `privatelink.database.windows.net`. Azure VMs linked to that zone resolve the private IP automatically. Servers in the data centre ask their own Windows DNS, which asks the internet, and the internet only knows the public IP.

The fix is an **Azure DNS Private Resolver** in the hub VNet. Its *inbound endpoint* is a private IP that on premises DNS can forward to. Its *outbound endpoint* plus a forwarding ruleset sends Azure lookups for company names back to the domain controllers.

![Hybrid DNS flow from top to bottom. A branch app server asks for the claimsdb name. Windows DNS on the domain controller has a conditional forwarder for database.windows.net. Over the VPN it forwards to the resolver inbound endpoint at 10.0.10.4 in the hub, highlighted in yellow. The resolver reads the private DNS zone privatelink.database.windows.net, also yellow. The private IP 10.20.2.5 is returned, shown in black, never the public one.](../images/azure-on-premise-integration/1796034388851-613709686.png)

*On premises DNS forwards Azure names to the resolver, and the private zone answers.*

#### Build the resolver in Terraform

```hcl
resource "azurerm_subnet" "dns_inbound" {
  name                 = "snet-dns-inbound"
  resource_group_name  = "rg-network-cin"
  virtual_network_name = "vnet-hub-cin"
  address_prefixes     = ["10.0.10.0/28"]

  delegation {
    name = "dnsresolver"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_private_dns_resolver" "hub" {
  name                = "dnspr-hub-cin"
  resource_group_name = "rg-network-cin"
  location            = "centralindia"
  virtual_network_id  = var.hub_vnet_id
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "in" {
  name                    = "in-hub-cin"
  private_dns_resolver_id = azurerm_private_dns_resolver.hub.id
  location                = "centralindia"

  ip_configurations {
    private_ip_allocation_method = "Dynamic"
    subnet_id                    = azurerm_subnet.dns_inbound.id
  }
}
```

*The endpoint subnet must be delegated to Microsoft.Network/dnsResolvers and be at least /28. Azure reserves the first four addresses, so the endpoint gets 10.0.10.4.*

```hcl
resource "azurerm_private_dns_resolver_outbound_endpoint" "out" {
  name                    = "out-hub-cin"
  private_dns_resolver_id = azurerm_private_dns_resolver.hub.id
  location                = "centralindia"
  subnet_id               = var.dns_outbound_subnet_id
}

resource "azurerm_private_dns_resolver_dns_forwarding_ruleset" "corp" {
  name                                       = "frs-corp"
  resource_group_name                        = "rg-network-cin"
  location                                   = "centralindia"
  private_dns_resolver_outbound_endpoint_ids = [azurerm_private_dns_resolver_outbound_endpoint.out.id]
}

resource "azurerm_private_dns_resolver_forwarding_rule" "corp_internal" {
  name                      = "corp-internal"
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.corp.id
  domain_name               = "corp.internal."
  enabled                   = true

  target_dns_servers {
    ip_address = "172.16.1.10"
    port       = 53
  }

  target_dns_servers {
    ip_address = "172.16.1.11"
    port       = 53
  }
}
```

*Azure VMs in VNets linked to this ruleset now resolve corp.internal names through the two domain controllers. Rule domain names end with a dot.*

#### Point Windows DNS at the resolver

```powershell
Add-DnsServerConditionalForwarderZone -Name "database.windows.net" -MasterServers 10.0.10.4 -ReplicationScope "Forest"
Add-DnsServerConditionalForwarderZone -Name "blob.core.windows.net" -MasterServers 10.0.10.4 -ReplicationScope "Forest"
```

*Forward the public service zone, not the privatelink zone, so the CNAME chain resolves fully. Run once on a domain controller; it replicates to the others.*

```plaintext
C:\> nslookup claimsdb.database.windows.net
Server:  dc01.corp.internal
Address:  172.16.1.10

Non-authoritative answer:
Name:    claimsdb.privatelink.database.windows.net
Address:  10.20.2.5
Aliases:  claimsdb.database.windows.net
```

That is the output from a branch reporting server after the change. The name now ends at the private IP, and the reports connected on the first try.

---

## 4. Servers: One Control Plane With Azure Arc

The auditors wanted one patch report for 140 Azure VMs and 60 on premises servers. Azure Arc-enabled servers install the Connected Machine agent on a physical or VMware server, which then appears in Azure as a resource with tags, RBAC, Azure Policy, Update Manager and Azure Monitor.

```bash
sudo azcmagent connect \
  --service-principal-id "$ARC_SP_ID" \
  --service-principal-secret "$ARC_SP_SECRET" \
  --tenant-id "$TENANT_ID" \
  --subscription-id "$SUBSCRIPTION_ID" \
  --resource-group rg-arc-mumbai-dc \
  --location centralindia \
  --tags "site=lowerparel,env=prod"
```

*Run on each Linux server after installing the agent. The service principal only has the Azure Connected Machine Onboarding role, and the values come from the onboarding script, not typed by hand.*

```bash
sudo azcmagent show | grep -E "Resource Name|Agent Status|Location"
```

```plaintext
Resource Name                           : rpt-app-07
Location                                : centralindia
Agent Status                            : Connected
```

The agent talks to Azure over outbound HTTPS on port 443, either through a proxy or through Azure Private Link over the VPN. No inbound port is opened in the data centre. The onboarding itself is free; you pay for what you switch on, such as Update Manager for Arc servers, Defender for Servers or Log Analytics data.

---

## 5. Files and Apps That Stay On Premises

Not everything moves. Aarav's branches still used a 9 TB claims document share, and one mainframe linked service could not leave the data centre. Each needs a different bridge.

| Need | Service | How it connects |
|---|---|---|
| Keep a file server but back it with the cloud | Azure File Sync | Agent on Windows Server syncs to an Azure file share; cloud tiering keeps only hot files local |
| Azure App Service calls one on premises TCP endpoint | App Service Hybrid Connections | Hybrid Connection Manager on premises connects outbound on port 443, no inbound rule |
| Power BI, Power Automate or Logic Apps read on premises data | On-premises data gateway | Gateway service on a Windows machine, outbound only |
| Azure workloads need the whole data centre network | VPN or ExpressRoute plus VNet integration | Full private routing between both sides |

For the document share, Aarav created a sync group with a cloud endpoint and then registered the file server as a server endpoint with cloud tiering on.

```powershell
New-AzStorageSyncServerEndpoint `
  -ResourceGroupName "rg-files-cin" `
  -StorageSyncServiceName "sss-claims-cin" `
  -SyncGroupName "sg-claims-docs" `
  -Name "fs-lowerparel-01" `
  -ServerResourceId $server.ResourceId `
  -ServerLocalPath "D:\Shares\ClaimsDocs" `
  -CloudTiering `
  -VolumeFreeSpacePercent 20
```

*`$server` comes from `Get-AzStorageSyncServer`. With 20% free space policy, older files are tiered to Azure and recalled when someone opens them.*

The local disk dropped from 9 TB used to about 1.8 TB of hot files, and the share now had Azure Backup through the cloud file share.

---

## 6. Aarav's Estate, Joined Properly

After that Monday the team wrote a simple rule: nothing goes live in Azure until all four layers are checked from both sides.

1. **Identity:** Entra Connect Sync with password hash sync, a staging server, and MFA through Conditional Access.
2. **DNS:** DNS Private Resolver in the hub, conditional forwarders for every Azure service zone in use, and a ruleset for corp.internal.
3. **Test resolution from both sides:** nslookup from a branch server and from an Azure VM before every go live.
4. **Servers:** all 60 on premises servers onboarded to Azure Arc with site and env tags.
5. **Patching:** one Azure Update Manager schedule for Azure and Arc servers, every second Saturday.
6. **Data and apps:** Azure File Sync for the document share, a Hybrid Connection for the mainframe linked service.

The next migration, the motor claims app, went live with zero DNS tickets. Staff signed into Azure with the same password and MFA prompt they used for email. The quarterly audit got one patch compliance report covering all 200 servers, produced in ten minutes instead of a week of spreadsheets.

> 💡 **What changed**
> 
> Aarav stopped treating the VPN as the finish line. The data centre and Azure became one estate only when names, people and servers were joined too, and each of those had a small, well known Azure service built for exactly that job.

---

## 7. Common Myths

**✅ Pros**

- Reality: a working tunnel still fails if private names resolve to public IPs.
- Reality: password hash sync stores a hash of the hash, and cloud sign-in keeps working if the data centre is down.
- Reality: Arc agents connect outbound on 443; no inbound ports are opened.
- Reality: many hybrid estates keep file servers on premises and back them with Azure File Sync.

**❌ Cons**

- Myth: once the VPN is up, integration is done.
- Myth: syncing passwords to the cloud copies them in plain text.
- Myth: managing on premises servers from Azure means opening the data centre to the internet.
- Myth: every file share must be migrated before you can use the cloud.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hosts file entries for private endpoints | IPs change and nobody remembers the files | Use the resolver and conditional forwarders |
| Forwarding the privatelink zone only | Lookups of the public name still go public | Forward the public service zone, like database.windows.net |
| One sync server and no staging server | Identity sync stops for days if it fails | Run a second server in staging mode |
| Onboarding Arc servers with an Owner account | A leaked script gives full subscription access | Use a service principal with only the onboarding role |
| Testing only from the Azure side | On premises clients break on go live day | Test DNS and access from both sides first |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| On premises servers cannot reach a private endpoint. Why? | They resolve the public IP; fix with DNS Private Resolver and conditional forwarders |
| Inbound or outbound endpoint? | Inbound for on premises to Azure lookups, outbound plus ruleset for Azure to on premises |
| Password hash sync or pass-through? | Hash sync by default for resilience, PTA only when policy demands on premises checks |
| How do you manage servers outside Azure? | Azure Arc agent, tags, Policy, Update Manager, Monitor, outbound only |
| App Service must call one on premises API. Options? | Hybrid Connections for one endpoint, VNet integration with VPN for wider access |

#### A weak answer and a strong one

> We set up a VPN between the data centre and Azure, so everything can talk to each other.

> The VPN carries packets, but integration has four layers. Identity through Entra Connect Sync with password hash sync. DNS through a Private Resolver, with on premises forwarders for zones like database.windows.net so private endpoints resolve privately. Servers through Azure Arc so one Update Manager schedule covers both sides. Then File Sync or Hybrid Connections for what stays on premises. We once lost six hours of claims processing to the DNS piece alone.

The strong answer shows the layers, names the right service for each and admits a real failure that taught the lesson.

---

## 10. Try This Today

Onboard a server that is not in Azure to Azure Arc, using only free pieces, in about 30 minutes.

- **Make a pretend data centre:** on a Mac run `multipass launch --name onprem01`, or use any Linux VM on your laptop.
- **Generate the script:** in the Azure portal open Azure Arc, choose Add a server, pick Linux and copy the onboarding script for a single server.
- **Onboard:** run the script inside the VM, then `sudo azcmagent show` until Agent Status says Connected.
- **Use it:** add a tag, then run an Azure Resource Graph query for `microsoft.hybridcompute/machines` and find your VM next to real Azure resources.
- **Clean up:** `sudo azcmagent disconnect`, then delete the VM. The Arc control plane itself costs nothing.

---

## 11. Key Takeaways

- A VPN joins networks; on-premise integration also joins identity, DNS, servers and data.
- Entra Connect Sync or Cloud Sync gives every user one account, and password hash sync is the resilient default.
- Private endpoints need hybrid DNS: forward public service zones to a DNS Private Resolver inbound endpoint.
- Azure Arc brings on premises servers under the same tags, Policy, patching and monitoring, over outbound 443 only.
- Azure File Sync, Hybrid Connections and the data gateway cover what has to stay on premises.
- Next up is **Kubernetes Hybrid Management**, which applies the same one control plane idea to clusters running in Azure and in your own data centre.
