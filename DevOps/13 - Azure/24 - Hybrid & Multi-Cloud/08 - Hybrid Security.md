# Hybrid Security

*Azure › Hybrid & Multi-Cloud*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-hybrid-security

Yuvan looked after infrastructure at a lending company in Pune. The company ran 62 virtual machines in Azure Central India, 49 Linux and Windows servers in a rented rack in a Hinjewadi data centre, and 12 EC2 instances in AWS Mumbai for a partner integration. The Azure side was in good shape: Microsoft Defender for Cloud, central logs, alerts going to the on call phone. Everything else was a set of separate islands that nobody watched.

One Monday a finance analyst noticed the outbound internet bill had tripled. The loan documents server in the data centre was pushing about 3 GB an hour to an unknown IP address. Over the weekend someone had tried 14,000 SSH passwords against it, and a forgotten test account with the password *Welcome@123* finally let them in. The evidence sat in `/var/log/auth.log` on that one box, and no alert ever fired. Scoping the damage took 9 days. The security head asked Yuvan a simple question: why does the company have two levels of security, one for Azure and one for everything else?

![Map of this topic. A black header node reads Hybrid Security and points to six parts. Azure Arc, one control plane. Identity and secrets, no passwords on disk. Defender for Cloud, posture and alerts. The network path, VPN and ExpressRoute. One log pipeline, the Azure Monitor Agent (AMA) and Sentinel. And interview questions, what they really ask.](../images/azure-hybrid-security/1796034100381-746996071.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Hybrid Security Really Means

> 💡 **In one line**
> 
> Hybrid security is applying the same identity, posture, threat detection, logging and network rules to every machine you run, whether it sits in Azure, in your own data centre or in another cloud, and managing all of it from one place.

Azure does a lot of security work for machines it hosts. A VM in Azure already has a resource ID, Azure RBAC, Azure Policy and a place in Defender for Cloud. A server in your rack has none of that. It is just an IP address with an SSH port. Hybrid security closes that gap so an attacker cannot simply pick the least watched part of your estate.

| Control | Azure VM by default | On premises or AWS server by default |
|---|---|---|
| Inventory | Listed in the subscription | A spreadsheet, if you are lucky |
| Security posture | Defender for Cloud recommendations | Nothing central |
| Logs | Easy to send to a workspace | Sitting in local files |
| Configuration rules | Azure Policy | Manual checks or nothing |
| Identity for apps | Managed identity | Passwords in config files |

---

## 2. Azure Arc: One Control Plane for Every Server

**Azure Arc enabled servers** is the piece that makes everything else possible. You install the **Connected Machine agent** on a Linux or Windows server anywhere, and it registers that server as a resource of type `Microsoft.HybridCompute/machines` in a resource group. From then on Defender for Cloud, Azure Policy, Azure Monitor and Azure Update Manager treat it almost like an Azure VM.

![Architecture from top to bottom. On the top row are the Pune data centre with 49 Linux and Windows servers and AWS Mumbai with 12 EC2 instances. Both point to the Connected Machine agent, highlighted in yellow, which talks outbound over HTTPS 443 only. The agent connects to Azure Resource Manager, shown in black, where the servers appear as HybridCompute machines. Resource Manager points to a dashed group of three services: Defender with Defender for Servers Plan 2, Azure Policy with machine config, and the Monitor Agent sending logs to one workspace.](../images/azure-hybrid-security/1796034101163-974408692.png)

*Arc turns every outside server into an Azure resource, so the same security tools reach it.*

The agent only makes outbound HTTPS connections on port 443. You never open an inbound port for Azure. On a Linux server the onboarding looks like this, using a service principal that has only the *Azure Connected Machine Onboarding* role.

```bash
wget https://gbl.his.arc.azure.com/azcmagent-linux -O install_linux_azcmagent.sh
sudo bash install_linux_azcmagent.sh

sudo azcmagent connect \
  --service-principal-id "$SP_ID" \
  --service-principal-secret "$SP_SECRET" \
  --tenant-id "$TENANT_ID" \
  --subscription-id "$SUB_ID" \
  --resource-group rg-arc-pune-dc \
  --location centralindia \
  --tags "Datacenter=Pune,Env=prod"
```

*Install the agent, then connect it. Keep the onboarding secret short lived and rotate it after the rollout.*

```bash
sudo azcmagent show
```

*Shows the agent's own view of its connection and the local services it runs.*

The output below is trimmed, from an Ubuntu 22.04 server in the data centre; your version and times will differ.

```plaintext
Resource Name                           : loan-docs-02
Resource Group Name                     : rg-arc-pune-dc
Location                                : centralindia
Agent Version                           : 1.58.03266.2178
Agent Status                            : Connected
Agent Last Heartbeat                    : 2026-11-30T05:42:17Z
Dependent Service Status
  Agent Service (himds)                 : running
  Extension Service (extd)              : running
  Guest Configuration Service (gcad)    : running
```

---

## 3. Defender for Cloud Across On Premises and Clouds

Once servers are Arc resources, the **Defender for Servers** plan in Microsoft Defender for Cloud covers them exactly like Azure VMs. Plan 2 adds Microsoft Defender for Endpoint, vulnerability assessment, file integrity monitoring and agentless scanning on top of the recommendations you get for free. For the AWS instances you can also add an AWS connector in Defender for Cloud, which reads the account's posture without installing anything.

```bash
az security pricing create --name VirtualMachines --tier Standard --subplan P2
az security pricing show --name VirtualMachines --query "{tier:pricingTier, subPlan:subPlan}"
```

*Turns on Defender for Servers Plan 2 for the whole subscription, then checks it.*

```plaintext
{
  "subPlan": "P2",
  "tier": "Standard"
}
```

Yuvan's team keeps this in Terraform so nobody can switch it off quietly in the portal.

```hcl
provider "azurerm" {
  features {}
}

resource "azurerm_security_center_subscription_pricing" "servers" {
  tier          = "Standard"
  resource_type = "VirtualMachines"
  subplan       = "P2"
}

data "azurerm_arc_machine" "loan_docs" {
  name                = "loan-docs-02"
  resource_group_name = "rg-arc-pune-dc"
}

resource "azurerm_arc_machine_extension" "ama" {
  name           = "AzureMonitorLinuxAgent"
  location       = "centralindia"
  arc_machine_id = data.azurerm_arc_machine.loan_docs.id
  publisher      = "Microsoft.Azure.Monitor"
  type           = "AzureMonitorLinuxAgent"
}
```

*The plan, plus the Azure Monitor Agent extension on one Arc server. In real code you loop over all machines.*

Azure Policy then checks configuration inside the machine through **machine configuration**, the feature earlier called guest configuration. The built in policy *Linux machines should meet requirements for the Azure compute security baseline* flags things like SSH password authentication being enabled, which is exactly the door the attacker used.

---

## 4. One Log Pipeline with Azure Monitor Agent and Sentinel

Logs left on the server go unread. The **Azure Monitor Agent** (the older Log Analytics agent was retired in 2024) ships them to a Log Analytics workspace, and a **data collection rule** (DCR) decides what to collect. Here is a DCR that collects only the security relevant syslog facilities.

```json
{
  "location": "centralindia",
  "properties": {
    "dataSources": {
      "syslog": [
        {
          "name": "authLogs",
          "streams": ["Microsoft-Syslog"],
          "facilityNames": ["auth", "authpriv"],
          "logLevels": ["Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
        }
      ]
    },
    "destinations": {
      "logAnalytics": [
        {
          "name": "lawSecurity",
          "workspaceResourceId": "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-security/providers/Microsoft.OperationalInsights/workspaces/law-sec-central"
        }
      ]
    },
    "dataFlows": [
      { "streams": ["Microsoft-Syslog"], "destinations": ["lawSecurity"] }
    ]
  }
}
```

*dcr-linux-auth.json: collect auth and authpriv messages and send them to one security workspace.*

```bash
az monitor data-collection rule create \
  --name dcr-linux-auth \
  --resource-group rg-security \
  --location centralindia \
  --rule-file dcr-linux-auth.json

az monitor data-collection rule association create \
  --name dcra-loan-docs-02 \
  --rule-id "$DCR_ID" \
  --resource "$ARC_MACHINE_ID"
```

*Create the rule once, then associate it with each Arc machine (or let a policy do the association at scale).*

With **Microsoft Sentinel** turned on for that workspace, the same data feeds detection rules and incidents. Sentinel is now run mainly from the unified Microsoft Defender portal, but it still reads the same workspace. This query is the heart of the rule Yuvan wished had existed that weekend.

```bash
QUERY='Syslog
| where TimeGenerated > ago(10m)
| where Facility in ("auth", "authpriv") and SyslogMessage has "Failed password"
| extend SrcIp = extract(@"from (\d+\.\d+\.\d+\.\d+)", 1, SyslogMessage)
| summarize Attempts = count() by Computer, SrcIp
| where Attempts > 50'

az monitor log-analytics query --workspace "$WORKSPACE_ID" --analytics-query "$QUERY" -o table
```

*The KQL counts failed SSH passwords per server and source IP over 10 minutes. WORKSPACE_ID is the workspace's customer ID, a GUID.*

Run during the replay of the attack, the output looked like this; your IPs and counts will differ.

```plaintext
Computer      SrcIp           Attempts    TableName
------------  --------------  ----------  -------------
loan-docs-02  185.220.101.47  1184        PrimaryResult
hr-files-01   185.220.101.47  612         PrimaryResult
```

![Detection flow in two rows. First row: a failed SSH login in the auth log on loan-docs-02, then the Azure Monitor Agent picks it up through a data collection rule, then the Log Analytics Syslog table, highlighted in yellow. Second row: a Sentinel rule, also yellow, that fires on more than 50 failures in 10 minutes, then the final outcome in black, an incident and playbook where the IP is blocked and the on call engineer is paged.](../images/azure-hybrid-security/1796034101774-66385190.png)

*From one log line on a data centre server to an incident in minutes.*

---

## 5. Identity and Secrets on Hybrid Machines

The breached server had a database password in a config file. Every Arc server gets a **system assigned managed identity**, so apps on it can fetch secrets from Azure Key Vault without storing any credential. You grant the identity a narrow role first.

```bash
PRINCIPAL_ID=$(az connectedmachine show --name loan-docs-02 --resource-group rg-arc-pune-dc --query identity.principalId -o tsv)

az role assignment create \
  --assignee-object-id "$PRINCIPAL_ID" \
  --assignee-principal-type ServicePrincipal \
  --role "Key Vault Secrets User" \
  --scope "$KV_ID"
```

*Lets this one machine read secrets from one vault, nothing more.*

On the server, the agent serves tokens on `localhost:40342`. It uses a challenge: the first call returns a path to a key file that only root or members of the `himds` group can read, which stops any random local process from grabbing tokens.

```bash
#!/usr/bin/env bash
set -euo pipefail
URL='http://localhost:40342/metadata/identity/oauth2/token?api-version=2019-11-01&resource=https%3A%2F%2Fvault.azure.net'
KEY_PATH=$(curl -s -D - -o /dev/null -H Metadata:true "$URL" | grep -i '^www-authenticate' | cut -d '=' -f 2 | tr -d '[:cntrl:]')
CHALLENGE=$(cat "$KEY_PATH")
TOKEN=$(curl -s -H Metadata:true -H "Authorization: Basic $CHALLENGE" "$URL" | jq -r .access_token)
curl -s -H "Authorization: Bearer $TOKEN" 'https://kv-lending-prod.vault.azure.net/secrets/loan-db-password?api-version=7.4' | jq -r .value
```

*get-secret.sh: run as root or as a member of the himds group.*

For people, the same idea applies: admins sign in to Arc Linux servers with Microsoft Entra ID through the `AADSSHLoginForLinux` extension and `az ssh arc`, so there are no shared local accounts like the forgotten test user.

---

## 6. Locking Down the Network Path

Hybrid traffic crosses networks you do not fully control, so each path needs a deliberate choice.

| Path | Encrypted by default? | Where it fits |
|---|---|---|
| Site to site VPN (IPsec, IKEv2) | Yes | Small and medium data centres, backup path |
| ExpressRoute private peering | No, it is private but not encrypted | Large steady traffic with predictable latency |
| ExpressRoute with IPsec or MACsec | Yes | Regulated data over a private circuit |
| Arc agent to Azure | Yes, TLS on port 443 | Management traffic; use Arc Private Link Scope to keep it off the internet |

- **Outbound allow list:** let the data centre firewall reach only the Arc, Entra ID and monitoring endpoints Microsoft documents, not the whole internet.
- **Hub firewall:** route on premises traffic into Azure through Azure Firewall in the hub, so spoke VNets never see it unfiltered.
- **No public SSH or RDP:** the attacked server had port 22 open to the internet for a vendor. Use a VPN or Entra ID SSH instead.

> **Note**
> 
> ExpressRoute is private, not encrypted. Auditors ask this often, and many teams assume the opposite until it shows up in a finding.

---

## 7. Yuvan's Rollout, Replayed Properly

Yuvan had three weeks and no extra headcount. This is the order that worked.

1. **Inventory:** onboard all 61 outside servers to Arc in groups of ten, tagged by data centre and environment.
2. **Posture:** enable Defender for Servers Plan 2 at subscription level through Terraform.
3. **Baseline:** assign the Linux and Windows security baseline policies and fix password SSH first.
4. **Logs:** deploy the Azure Monitor Agent and one DCR through policy, all into one security workspace.
5. **Detect:** turn on Sentinel, add the brute force rule and a playbook that blocks the IP at the firewall.
6. **Secrets:** move every config file password into Key Vault, read through managed identity.

Three months later a new IP tried the same trick against a different server. Sentinel raised an incident 6 minutes after the first attempt, the playbook blocked the address, and not one login worked because password SSH was already off everywhere.

> 💡 **What changed**
> 
> Not the attackers and not the servers. What changed was that every machine, wherever it ran, became visible in one inventory, one posture score and one log workspace. Attackers look for the gap; Yuvan removed it.

---

## 8. Common Myths

**✅ Pros**

- Reality: Arc agents only call out on port 443, so no inbound firewall hole is needed.
- Reality: the same Defender, Policy and Sentinel tools cover Arc servers and Azure VMs.
- Reality: ExpressRoute is private but you add IPsec or MACsec for encryption.
- Reality: Arc does not move workloads; servers stay where they are.

**❌ Cons**

- Myth: connecting servers to Azure means opening inbound ports to Microsoft.
- Myth: on premises servers need a completely separate security stack.
- Myth: a private circuit like ExpressRoute is automatically encrypted.
- Myth: Arc migrates your servers into Azure.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Onboarding with an Owner service principal | A leaked onboarding secret can control the subscription | Use the Azure Connected Machine Onboarding role and rotate it |
| Collecting every syslog facility | Workspace bill jumps with noise | Start with auth and authpriv, add more on purpose |
| Enabling Defender but ignoring recommendations | Score stays low, real gaps stay open | Assign owners and fix the top ten weekly |
| Leaving local admin and test accounts | One weak password undoes everything | Use Entra ID sign in and remove shared accounts |
| Assuming ExpressRoute is encrypted | Audit finding on data in transit | Add IPsec over ExpressRoute or MACsec |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you secure on premises servers with Azure tools? | Arc onboarding, Defender for Servers, Policy machine configuration, AMA and Sentinel |
| What ports does the Arc agent need? | Outbound HTTPS 443 only, optional proxy or Private Link Scope |
| How does an app on an Arc server read Key Vault? | System assigned managed identity, local token endpoint, challenge file, RBAC role |
| Is ExpressRoute encrypted? | No by default; IPsec over ExpressRoute or MACsec on ExpressRoute Direct |
| How would you detect SSH brute force across clouds? | AMA with a DCR, KQL on Syslog, Sentinel rule, automated response |

#### A weak answer and a strong one

> We put a firewall in front of the data centre and use antivirus, so it is secure.

> I onboard every outside server to Azure Arc so it becomes an Azure resource. Then Defender for Servers Plan 2 gives posture and endpoint protection, machine configuration enforces the baseline, and the Azure Monitor Agent sends auth logs to a Sentinel workspace. In my last project a Sentinel rule caught an SSH brute force on a data centre server in 6 minutes and a playbook blocked the IP.

The strong answer names the control plane first, shows how each layer reaches the server and ends with a measured result.

---

## 11. Try This Today

Practise the whole flow in about an hour on a free Azure account.

- **Get a machine:** use a local Ubuntu VM with Multipass or a free tier EC2 instance. Arc is meant for machines outside Azure, so do not practise on an Azure VM.
- **Onboard it:** in the Azure portal open Azure Arc, choose Add a single server, copy the script and run it. Then run `sudo azcmagent show`.
- **See posture:** open Defender for Cloud and look at the free recommendations for the new machine.
- **Collect logs:** create a small Log Analytics workspace and a DCR for auth logs, then try a few wrong SSH passwords and query the Syslog table.
- **Clean up:** run `sudo azcmagent disconnect` and delete the resource group so nothing keeps billing.

---

## 12. Key Takeaways

- Hybrid security means one set of controls for every machine, wherever it runs.
- Azure Arc turns outside servers into Azure resources over outbound port 443 only.
- Defender for Servers, machine configuration, the Azure Monitor Agent and Sentinel then work the same everywhere.
- Managed identity and Key Vault remove passwords from config files on hybrid servers too.
- ExpressRoute is private but not encrypted; add IPsec or MACsec when data in transit matters.
- Next up is **Fault Tolerance**, which shows how to design Azure systems that keep serving users when parts of them fail.
