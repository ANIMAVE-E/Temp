# Landing Zones

*Azure › Governance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-landing-zones

Aarav led the platform team at a digital lending fintech in Bengaluru. The company had 40 applications in a rented data centre in Mumbai, and the lease ended in nine months. Every extra quarter in the data centre would cost about ₹45 lakh. The plan was to move everything to Azure, and the first three apps went fast: one subscription, one virtual network, done in three weeks.

Then the trouble started. The new virtual network used `10.0.0.0/16`, the same range as the office and data centre network, so the site to site VPN could not route traffic. Re addressing took two weeks. Logs sat in three different workspaces. Every new app needed twelve working days of tickets for network, firewall, roles and monitoring. At that speed the remaining 37 apps would take years, not months. Aarav stopped the migration for three weeks to build what should have come first: a landing zone.

![Map of this topic. A black header node, Landing Zones, points to six parts. Platform versus application, who owns what. Reference architecture, management groups and platform subscriptions. IP address plan, no overlaps ever. Deploy with ALZ, using the accelerator and Terraform. Policy at work, DeployIfNotExists in action. And interview questions, what they really ask.](../images/azure-landing-zones/1796034396345-250316487.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Landing Zone Is

> 💡 **In one line**
> 
> An Azure landing zone is a prepared, governed environment of management groups, subscriptions, networking, identity, policies and monitoring, built before workloads arrive, so every application lands in a place that is already secure, connected and compliant.

The name comes from aviation. A plane does not land in an open field; it lands on a runway with lights, a control tower, fuel and fire services already in place. In Azure, the runway is the shared platform, and each application is a plane that should touch down without building its own airport.

Everything from the earlier topics in this module comes together here. Management groups give scope, Azure Policy gives guardrails, tags and naming conventions make resources readable, and locks protect what matters. A landing zone is the package that applies all of them by default.

---

## 2. Platform and Application Landing Zones

Microsoft's Cloud Adoption Framework (CAF) splits a landing zone into two kinds, owned by different people.

|  | Platform landing zone | Application landing zone |
|---|---|---|
| Owned by | Central platform team | Application team, within guardrails |
| What it holds | Hub network, firewall, DNS, central logging, identity services | One workload's apps, databases and spoke network |
| Typical subscriptions | Management, Connectivity, Identity, Security | One per app and environment, such as loans prod |
| Changes how often | Rarely, through reviewed pull requests | Daily, through the team's own pipelines |
| Policies | Set by the platform team | Inherited from management groups above |

This split is a contract. The platform team promises a working network, logging and guardrails. The application team promises to build inside those guardrails. Aarav's twelve day onboarding happened because there was no contract, so every app negotiated everything from scratch.

---

## 3. The Reference Architecture

The Azure landing zone (ALZ) reference architecture gives a ready management group tree. Aarav kept it almost unchanged, because a familiar structure makes hiring and audits easier.

![ALZ management group tree from top to bottom. The Tenant Root Group, created by Azure, in black. Under it the alz intermediate root in yellow. Its children are Platform for shared services, Landing zones in yellow for application subscriptions, and Sandbox and Decommissioned in grey. Platform holds the platform subscriptions: Management, Connectivity, Identity and Security. Landing zones holds Corp, private apps reached through the hub, and Online, internet facing apps.](../images/azure-landing-zones/1796034397063-191840167.png)

*Groups follow how workloads are governed, not which department owns them.*

- **Management:** the central Log Analytics workspace, monitoring and automation for the whole estate.
- **Connectivity:** the hub virtual network or Virtual WAN hub, Azure Firewall, VPN or ExpressRoute gateways and private DNS zones.
- **Identity:** domain controllers or other identity services, only if the company still needs them.
- **Corp and Online:** Corp apps are private and reach on premises through the hub; Online apps face the internet with stricter edge controls.

> **Note**
> 
> The tree comes from a versioned library that Microsoft updates over time, and recent versions add groups such as Security under Platform. Pin a library version in code and upgrade on purpose, not by surprise.

---

## 4. Plan the IP Address Space First

Aarav's VPN failure is the most common landing zone mistake in India, because so many offices and data centres use `10.0.0.0/16`. A hub and spoke network only works if no two connected ranges overlap, and ranges are painful to change once workloads run. Aarav reserved `10.100.0.0/16` for Central India, gave the hub a `/22` and each spoke its own block, and wrote a small check that runs in the pipeline whenever someone proposes a range.

```python
import ipaddress
import sys

ON_PREM = ["10.0.0.0/16", "172.16.0.0/20"]

PLAN = {
    "hub-cin": "10.100.0.0/22",
    "spoke-loans-prod": "10.100.4.0/22",
    "spoke-kyc-prod": "10.100.8.0/22",
    "spoke-collections-prod": "10.100.10.0/23",
    "spoke-old-crm": "10.0.12.0/24",
}


def main():
    taken = [(f"on-prem {cidr}", ipaddress.ip_network(cidr)) for cidr in ON_PREM]
    problems = 0
    for name, cidr in PLAN.items():
        net = ipaddress.ip_network(cidr)
        clash = [other for other, used in taken if net.overlaps(used)]
        if clash:
            print(f"OVERLAP  {name:<24} {cidr:<16} with {', '.join(clash)}")
            problems += 1
        else:
            print(f"OK       {name:<24} {cidr:<16} {net.num_addresses} addresses")
        taken.append((name, net))
    print(f"{problems} problem(s) found")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
```

*Every planned range is checked against on premises ranges and every range listed before it.*

Run with Python 3 on any laptop, it prints:

```plaintext
OK       hub-cin                  10.100.0.0/22    1024 addresses
OK       spoke-loans-prod         10.100.4.0/22    1024 addresses
OK       spoke-kyc-prod           10.100.8.0/22    1024 addresses
OVERLAP  spoke-collections-prod   10.100.10.0/23   with spoke-kyc-prod
OVERLAP  spoke-old-crm            10.0.12.0/24     with on-prem 10.0.0.0/16
2 problem(s) found
```

Both problems are caught on paper, before any virtual network exists. The script exits with code 1, so a pull request that adds a clashing range fails its check.

---

## 5. Deploying With the ALZ Accelerator

Nobody builds this by hand any more. Microsoft offers three supported paths, and all of them produce the same architecture.

| Path | How it works | Best for |
|---|---|---|
| Portal accelerator | A guided portal wizard deploys the reference architecture | Small teams, demos, learning |
| IaC accelerator with Bicep | Bootstraps a repo and pipelines, deploys Azure Verified Modules in Bicep | Teams already standard on Bicep |
| IaC accelerator with Terraform | Same bootstrap, deploys the Terraform Azure Verified Modules | Teams using Terraform elsewhere |

Aarav's team already used Terraform, so they chose the IaC accelerator. It is driven by a PowerShell module that reads an inputs file and creates the GitHub or Azure DevOps repository, pipelines, state storage and managed identities with federated credentials.

```powershell
Install-Module -Name ALZ -Scope CurrentUser
Deploy-Accelerator -inputs "~/accelerator/config/inputs.yaml" -output "~/accelerator/output"
```

*Install the ALZ module, then run the bootstrap with your inputs file. The Microsoft docs list the fields the inputs file needs.*

The code it sets up is built on the `avm-ptn-alz` module. Stripped to its core, the management group tree and all ALZ policies come from a few lines.

```hcl
terraform {
  required_providers {
    alz = {
      source  = "Azure/alz"
      version = "~> 0.21"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.12"
    }
  }
}

provider "alz" {
  library_references = [
    {
      path = "platform/alz"
      ref  = "2026.11.0"
    }
  ]
}

provider "azapi" {}

variable "management_subscription_id" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

data "azapi_client_config" "current" {}

module "alz" {
  source  = "Azure/avm-ptn-alz/azurerm"
  version = "0.23.0"

  architecture_name  = "alz"
  location           = "centralindia"
  parent_resource_id = data.azapi_client_config.current.tenant_id

  subscription_placement = {
    management = {
      subscription_id       = var.management_subscription_id
      management_group_name = "management"
    }
  }

  policy_default_values = {
    log_analytics_workspace_id = jsonencode({ value = var.log_analytics_workspace_id })
  }
}
```

*The alz provider loads a pinned library version. The module builds the tree, assigns policies and places the management subscription.*

Notice `policy_default_values`. Many ALZ policies need the central workspace ID, and this one line feeds it to all of them. The older `caf-enterprise-scale` module is being replaced by this Azure Verified Modules path, so new builds should not start on it.

---

## 6. Policy at Work Inside a Landing Zone

Guardrails in a landing zone do more than deny. Many ALZ policies use `DeployIfNotExists`: when a resource is missing something the platform needs, the policy's managed identity adds it.

![Flow in two rows. First row: an app team deploys a new SQL database. Azure Policy runs a DeployIfNotExists check, shown in yellow. The diagnostic setting is missing, so the policy identity acts. Second row: a diagnostic setting is created automatically. Logs flow to the central workspace, shown in yellow. The result, in black, is compliant by default with no ticket needed.](../images/azure-landing-zones/1796034397934-291415838.png)

*The app team never files a logging ticket. The platform adds what is missing.*

Aarav checked this on the first database in the new loans landing zone, a few minutes after it was created:

```bash
DB_ID=$(az sql db show --resource-group rg-loans-prod-cin-001 \
  --server sql-loans-prod-cin-001 --name sqldb-loans --query id -o tsv)
az monitor diagnostic-settings list --resource "$DB_ID" \
  --query "[].{name:name, workspace:workspaceId}" -o table
az policy state list --resource "$DB_ID" \
  --filter "complianceState eq 'NonCompliant'" --query "[].policyDefinitionName" -o tsv
```

*List the diagnostic settings on the database, then any policy it still breaks.*

The output showed the setting pointing at the central workspace, and the second command printed nothing, which means no policy was failing. The setting name comes from the policy parameters, so yours may differ.

```plaintext
Name                      Workspace
------------------------  ----------------------------------------------------------------
setByPolicy-LogAnalytics  /subscriptions/9b2e.../resourceGroups/rg-management-cin/providers/
                          Microsoft.OperationalInsights/workspaces/log-platform-prod-cin-001
```

> 💡 **Why this changes onboarding**
> 
> Before the landing zone, logging, backup and Defender settings were tickets that waited in a queue. With DeployIfNotExists and inherited policies they happen on their own, so an application team gets a compliant setup on day one without asking anyone.

---

## 7. Aarav's Migration, Replayed Properly

1. **Pause and plan:** agree the eight CAF design areas in two workshops, including the IP plan and the region list.
2. **Bootstrap:** run the IaC accelerator, which creates the repo, pipelines and state storage.
3. **Deploy the platform:** management groups, policies, the central workspace and the Connectivity hub with Azure Firewall.
4. **Fix the early apps:** move the first three apps into proper Corp subscriptions with non overlapping spokes.
5. **Vend subscriptions:** a pull request with app name, environment, owner and address block gives a new application landing zone.
6. **Migrate in waves:** five to six apps per wave, each landing in a ready subscription.

Onboarding dropped from twelve working days to one. The remaining 37 apps moved in seven months, the data centre lease ended on time, and the auditors got their India only proof from the policy compliance page.

---

## 8. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: a landing zone can start small and grow; the tree and core policies matter most.
- Reality: it speeds teams up, because the slow decisions are made once.
- Reality: the architecture keeps evolving, so pin versions and upgrade on purpose.
- Reality: small companies benefit too; the portal accelerator takes an afternoon.

**❌ Cons**

- Myth: you need every feature of the reference design before moving one app.
- Myth: landing zones slow application teams down with rules.
- Myth: deploy it once and never touch it again.
- Myth: landing zones are only for banks and giant enterprises.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Migrating apps before the landing zone | Overlapping IPs, scattered logs, rework | Build at least the core platform first |
| Copying on premises 10.0.0.0/16 | VPN and ExpressRoute cannot route | Reserve non overlapping ranges and check them in CI |
| One big shared subscription | No clean boundary for cost, access or policy | One subscription per app and environment |
| Management groups by department | Every reorg means moving subscriptions | Group by how workloads are governed |
| Unpinned library versions | New policies appear and break deployments | Pin a version, read release notes, then upgrade |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an Azure landing zone? | Prepared environment of groups, subscriptions, network, identity, policy and monitoring |
| Platform vs application landing zone? | Who owns it, what it holds, how often it changes |
| Which platform subscriptions exist? | Management, Connectivity, Identity, and Security in newer versions |
| How do you deploy one? | Portal accelerator or IaC accelerator with Bicep or Terraform Azure Verified Modules |
| What breaks most often? | Overlapping IP ranges, apps moved first, unpinned versions |

#### A weak answer and a strong one

> A landing zone is a subscription where we deploy our applications with some security settings.

> A landing zone is the governed foundation built before workloads: the ALZ management group tree, platform subscriptions for management and connectivity, policies and a non overlapping IP plan. Application teams get their own subscription under Corp or Online that inherits all of that. We deployed it with the Terraform IaC accelerator and cut app onboarding from twelve days to one.

The strong answer separates platform from application, names real components and ends with a measurable result.

---

## 10. Try This Today

You can try the key ideas in under an hour, mostly for free.

- **Plan IPs:** copy the Python script from section 4, add your home or office range, and plan a hub and three spokes until it prints 0 problems.
- **Read the library:** open the Azure Landing Zones Library on GitHub and find the architecture definition file for alz; match each management group to the diagram above.
- **Validate the code:** copy the Terraform block from section 5 and run `terraform init -backend=false` and `terraform validate`. No Azure login is needed.
- **Optional:** on a free Azure account, assign one DeployIfNotExists policy for diagnostics and watch it create a setting on a new storage account.

---

## 11. Key Takeaways

- A landing zone is the governed foundation that workloads land in, built before the first migration.
- Platform landing zones hold shared services; application landing zones hold one workload each.
- The ALZ reference tree splits Platform, Landing zones, Sandbox and Decommissioned.
- Plan non overlapping IP ranges first and check them in CI.
- Deploy with the portal or IaC accelerator, pin versions, and let DeployIfNotExists policies make apps compliant by default.
- Next up is **Enterprise Architecture**, which zooms out to how landing zones, regions and many teams fit into one long term Azure design.
