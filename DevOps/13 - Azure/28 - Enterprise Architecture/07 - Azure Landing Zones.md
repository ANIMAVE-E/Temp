# Azure Landing Zones

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-azure-landing-zones

Kartik was a platform engineer at a general insurance company in Chennai. Over four years, eleven teams had created 52 Azure subscriptions, each in its own way. A security review in March found 23 virtual machines with public IP addresses and RDP open to the internet, logs scattered across nine Log Analytics workspaces, and one storage account allowing anonymous blob access to scanned claim forms. Nobody could say which subscription belonged to which cost centre.

The business side had a different complaint. A new motor claims team had waited three weeks for a subscription, because every request needed manual network approvals, firewall tickets and a role assignment from someone on leave. Kartik's manager gave a clear goal: in three months, new teams should get a safe, ready subscription in under an hour, and the mistakes from the review should not be possible any more. The answer was an Azure landing zone.

![Map of this topic. A black header node, Azure Landing Zones, points to six parts. What it is, platform and application. Policy guardrails assigned at management groups. Eight design areas from the Cloud Adoption Framework (CAF). Subscription vending, new teams in minutes. Management group tree, platform, apps and sandbox. And interview questions, what they really ask.](../images/azure-azure-landing-zones/1796033623121-427881883.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Azure Landing Zone Is

> 💡 **In one line**
> 
> An Azure landing zone is a prepared Azure environment, built as code from the Cloud Adoption Framework, where identity, networking, policy, logging and subscriptions are already set up, so every workload lands in a safe and consistent place.

Think of a new office building. Before any team moves in, the building already has electricity, security at the gate, fire alarms and network points in every room. Teams bring their desks and start working. A landing zone does the same for Azure: the platform team builds the shared foundation once, and application teams get subscriptions that plug into it.

Microsoft splits this into two kinds of landing zone:

- **Platform landing zones:** subscriptions that host shared services: central logging and monitoring, the hub network with Azure Firewall and VPN or ExpressRoute gateways, and identity services such as domain controllers. The platform team owns them.
- **Application landing zones:** subscriptions where workloads run. Each one sits under the right management group, inherits policies and connects to the hub. Application teams own what runs inside them.

> A landing zone is not one template you deploy once. It is the foundation every future subscription is built on.

---

## 2. The Eight Design Areas

The Cloud Adoption Framework lists eight design areas. Every landing zone has to answer each of them, even if the answer is "keep it simple for now".

| Design area | The question it answers | Typical decision |
|---|---|---|
| Azure billing and Microsoft Entra tenant | Which tenant and billing account do we use? | One tenant, an EA or MCA billing account |
| Identity and access management | Who gets which access, and how? | Entra ID groups, PIM for admin roles |
| Resource organization | How are management groups, subscriptions and names laid out? | Management group tree, naming and tagging standard |
| Network topology and connectivity | How do networks reach each other and on premises? | Hub and spoke or Virtual WAN, private DNS |
| Security | How do we detect and respond to threats? | Microsoft Defender for Cloud, Microsoft Sentinel |
| Management | How do we monitor, back up and patch? | Central Log Analytics workspace, Azure Monitor |
| Governance | Which rules are enforced everywhere? | Azure Policy at management group scope, budgets |
| Platform automation and DevOps | How is all of this deployed and changed? | Terraform or Bicep in Git with pipelines |

Kartik's review findings mapped straight onto this table. Public IPs and open RDP were governance and network gaps. Nine workspaces were a management gap. Three week waits were a platform automation gap.

---

## 3. The Management Group Hierarchy

Management groups sit above subscriptions. Policies and role assignments made on a management group flow down to every subscription and resource below it. The reference hierarchy keeps it shallow and organised by *how workloads are governed*, not by department, so a team reorganisation never forces you to move subscriptions.

![Management group tree from top to bottom. The Tenant Root Group, created by Azure, shown in black, contains mg-suraksha, highlighted yellow, which holds company policies. Under it are three groups: Platform for shared services, Landing Zones for app subscriptions, highlighted yellow, and Sandbox and Decommissioned for labs and retired subscriptions, shown grey. Platform contains the platform subscriptions: Management, Connectivity and Identity. Landing Zones contains Corp, private and reached through the hub, and Online, internet facing.](../images/azure-azure-landing-zones/1796033624773-48785312.png)

*Policies set high in the tree apply to everything below. Corp and Online differ mainly in which network rules apply.*

Kartik created the tree with the Azure CLI first, to understand it, before moving it into Terraform. Creating management groups needs the right permissions at the tenant root, which a platform team usually holds.

```bash
az account management-group create --name mg-suraksha --display-name "Suraksha"
az account management-group create --name mg-platform --display-name "Platform" --parent mg-suraksha
az account management-group create --name mg-landingzones --display-name "Landing Zones" --parent mg-suraksha
az account management-group create --name mg-corp --display-name "Corp" --parent mg-landingzones
az account management-group create --name mg-online --display-name "Online" --parent mg-landingzones
az account management-group create --name mg-sandbox --display-name "Sandbox" --parent mg-suraksha

az account management-group subscription add --name mg-corp --subscription "claims-prod"
az account management-group list --query "[].{Name:name, DisplayName:displayName}" -o table
```

*Build part of the tree, move an existing subscription into Corp, then list the groups.*

The list command prints every management group you can see. The first row is the tenant root group, whose name is your tenant ID; your ID will differ.

```plaintext
Name                                  DisplayName
------------------------------------  -----------------
3f9c2b1e-7a44-4d0b-9e1f-2c8a6d5e4b10  Tenant Root Group
mg-suraksha                           Suraksha
mg-platform                           Platform
mg-landingzones                       Landing Zones
mg-corp                               Corp
mg-online                             Online
mg-sandbox                            Sandbox
```

---

## 4. Guardrails With Azure Policy

A landing zone turns rules into Azure Policy assignments on management groups. Assign once at the top, and every current and future subscription below obeys it. The first guardrail Kartik added kept all resources in Indian regions.

```bash
LOC_POLICY=$(az policy definition list \
  --query "[?displayName=='Allowed locations'].name" -o tsv)

az policy assignment create \
  --name allowed-locations \
  --display-name "Allowed locations: India" \
  --policy "$LOC_POLICY" \
  --scope "/providers/Microsoft.Management/managementGroups/mg-suraksha" \
  --params '{"listOfAllowedLocations":{"value":["centralindia","southindia"]}}'
```

*Look up the built in Allowed locations policy by display name, then assign it at the top management group.*

Other guardrails followed the review findings. Each one is a built in policy or a policy from the landing zone library:

| Guardrail | Scope | Effect |
|---|---|---|
| Network interfaces should not have public IPs | Corp | Deny |
| Storage accounts should prevent anonymous blob access | mg-suraksha | Deny or audit |
| Send diagnostic logs to the central workspace | mg-suraksha | DeployIfNotExists |
| Enable Microsoft Defender for Cloud plans | mg-suraksha | DeployIfNotExists |
| Require a cost centre tag on resource groups | Landing Zones | Deny |

> **Note**
> 
> Start new deny policies in audit mode for a week or two. Existing resources that break the rule show up as non compliant without anything being blocked, and you can fix them before switching to Deny.

The same tree and guardrail written in Terraform look like this. This is what lives in Git and runs from a pipeline:

```hcl
data "azurerm_policy_definition" "allowed_locations" {
  display_name = "Allowed locations"
}

resource "azurerm_management_group" "root" {
  name         = "mg-suraksha"
  display_name = "Suraksha"
}

resource "azurerm_management_group" "landing_zones" {
  name                       = "mg-landingzones"
  display_name               = "Landing Zones"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "corp" {
  name                       = "mg-corp"
  display_name               = "Corp"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = "allowed-locations"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id
  parameters = jsonencode({
    listOfAllowedLocations = { value = ["centralindia", "southindia"] }
  })
}
```

*Management groups and a policy assignment with the azurerm provider. The provider block and backend are left out for space.*

---

## 5. Subscription Vending

Subscription vending is the part teams notice. Instead of tickets, a team opens a pull request with a small form: name, environment, cost centre, owners and network size. A pipeline does the rest.

![Subscription vending in two rows. Top row: the team request, a pull request with a form, goes to the vending pipeline running Terraform or Bicep, highlighted yellow, which creates a new subscription by alias. Second row: the subscription is placed in the Corp management group and inherits all policies, then a spoke VNet is created and peered to the hub, ending at a ready landing zone with RBAC, budget and logs, shown in black.](../images/azure-azure-landing-zones/1796033625960-21895455.png)

*Vending turns a three week ticket chain into one reviewed pull request.*

```bash
#!/usr/bin/env bash
set -euo pipefail

NAME="sub-motorclaims-prod"
BILLING_SCOPE="/providers/Microsoft.Billing/billingAccounts/${BILLING_ACCOUNT}/enrollmentAccounts/${ENROLLMENT_ACCOUNT}"

az account alias create --name "$NAME" \
  --billing-scope "$BILLING_SCOPE" \
  --display-name "motorclaims-prod" \
  --workload "Production"

SUB_ID=$(az account alias show --name "$NAME" --query properties.subscriptionId -o tsv)
az account management-group subscription add --name mg-corp --subscription "$SUB_ID"

az network vnet create --subscription "$SUB_ID" \
  --resource-group rg-motorclaims-network --name vnet-motorclaims-prod \
  --address-prefixes 10.20.4.0/22

az network vnet peering create --subscription "$SUB_ID" \
  --resource-group rg-motorclaims-network --vnet-name vnet-motorclaims-prod \
  --name motorclaims-to-hub --remote-vnet "$HUB_VNET_ID" \
  --allow-vnet-access --allow-forwarded-traffic --use-remote-gateways
```

*The core steps of a vending script for an Enterprise Agreement billing account. Billing and hub IDs come from pipeline variables, and the resource group is created in an earlier step.*

- **az account alias create:** creates a subscription through the Subscription Alias API. `--workload` is Production or DevTest.
- **management-group subscription add:** places it in Corp so every policy applies from the first minute.
- **--use-remote-gateways:** lets the spoke reach on premises through the hub's VPN or ExpressRoute gateway. The hub side of the peering needs gateway transit allowed.

In practice most teams wrap these steps in the Azure Verified Modules subscription vending module for Terraform or Bicep, which also adds role assignments and a budget.

---

## 6. Ways to Deploy a Landing Zone

| Option | Good for | Watch out for |
|---|---|---|
| Azure portal accelerator | Seeing the full reference quickly in a test tenant | Hard to change later without code |
| Bicep with Azure Verified Modules | Azure only teams who like native tooling | Needs pipeline and module version discipline |
| Terraform with Azure Verified Modules | Teams already using Terraform across clouds | State storage and provider upgrades to manage |
| Start small and grow | Smaller companies with a few workloads | Must still follow the same tree so it can grow |

The older Terraform module for this, `caf-enterprise-scale`, is being retired in favour of the Azure Verified Modules based accelerator, so new builds should start on the newer path. Whatever you pick, keep it in Git and change it only through pull requests.

---

## 7. Kartik's Estate, Replayed Properly

1. **Design first:** one page per design area, agreed with security, network and finance teams.
2. **Build the tree:** management groups in Terraform, with all 52 subscriptions mapped to Corp, Online, Sandbox or Decommissioned.
3. **Platform subscriptions:** one Log Analytics workspace in Management, a hub with Azure Firewall in Connectivity.
4. **Guardrails in audit mode:** two weeks to list every non compliant resource and fix the 23 public VMs and the open storage account.
5. **Switch to deny:** public IPs on Corp NICs and anonymous blob access now fail at deployment time.
6. **Open vending:** a pull request template and pipeline for new subscriptions.

> 💡 **What changed**
> 
> The motor claims team's next request, a UAT subscription, was merged and ready in 38 minutes, already peered to the hub, logging to the central workspace and blocked from creating public IPs. Nobody had to remember any rule, because the landing zone remembered all of them.

---

## 8. Common Myths

**✅ Pros**

- Reality: a landing zone is a living foundation managed as code and changed through pull requests.
- Reality: small companies use the same design with fewer subscriptions and simpler networking.
- Reality: good guardrails speed teams up because approvals are built in.
- Reality: management groups follow governance needs, not the org chart.

**❌ Cons**

- Myth: a landing zone is a template you deploy once and forget.
- Myth: landing zones are only for huge enterprises.
- Myth: policies and guardrails slow developers down.
- Myth: you should create one management group per department.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deep tree copied from the org chart | Every reorganisation means moving subscriptions | Keep it shallow and governance based |
| Assigning policies on each subscription | New subscriptions miss rules | Assign at management groups |
| Turning on Deny on day one | Existing deployments break in production | Audit first, fix, then deny |
| Building it by clicking in the portal | Nobody can review or repeat changes | Terraform or Bicep in Git with pipelines |
| Overlapping address ranges per team | Spokes cannot peer to the hub | Allocate IP ranges centrally during vending |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Azure landing zone? | Prepared environment from CAF, built as code, platform plus application landing zones |
| Name the design areas. | Billing and tenant, identity, resource organisation, network, security, management, governance, automation |
| Why use management groups? | Policy and RBAC inheritance across many subscriptions |
| Corp vs Online landing zones? | Corp is private through the hub, Online can be internet facing; different network policies |
| What is subscription vending? | Automated, reviewed creation of ready subscriptions with network, policy, RBAC and budget |

#### A weak answer and a strong one

> A landing zone is where we deploy our resources in Azure, like a resource group with a VNet.

> A landing zone is the prepared foundation from the Cloud Adoption Framework. Platform landing zones hold shared logging, the hub network and identity, and application landing zones are subscriptions under management groups like Corp and Online that inherit policy. At my last company we deployed it with Terraform, started deny policies in audit mode and cut new subscription time from weeks to under an hour with vending.

---

## 11. Try This Today

You can practise the core idea for free with a personal Azure account, because management groups and Azure Policy have no charge.

- **Build a mini tree:** create `mg-lab` with children `mg-lab-corp` and `mg-lab-sandbox`, and move your subscription into the sandbox.
- **Add a guardrail:** assign Allowed locations at `mg-lab` with only `centralindia`.
- **Test it:** try to create a storage account in `eastus` and read the policy error, then create one in Central India.
- **Clean up:** move the subscription back, delete the assignment and remove the management groups.

---

## 12. Key Takeaways

- A landing zone is a prepared, code managed Azure foundation that every workload plugs into.
- Platform landing zones host shared services; application landing zones host workloads.
- Eight design areas from the Cloud Adoption Framework guide every decision.
- Policies on management groups apply to every subscription below them, including future ones.
- Subscription vending turns weeks of tickets into one reviewed pull request.
- Next up is **Enterprise-Scale Architecture**, which shows the design principles and reference architecture that make landing zones work across hundreds of subscriptions.
