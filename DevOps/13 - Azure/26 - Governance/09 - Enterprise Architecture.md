# Enterprise Architecture

*Azure › Governance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-enterprise-architecture

Saanvi was the principal cloud engineer at a mid sized pharma company in Hyderabad. In January the company bought a chain of diagnostic labs in Pune, and with it came a second Azure world. Within a month Saanvi was looking at two Microsoft Entra tenants, 87 subscriptions and an Azure bill of ₹46 lakh a month. The labs ran their own hub network with its own ExpressRoute circuit, so the company was now paying for two private links into the same Azure region.

The audit team added more pain. An ISO 27001 review found 19 storage accounts open to public networks, and 34% of resources had no owner or cost centre tag, so nobody could say who should fix them. The CIO asked Saanvi for one thing: a single enterprise architecture for Azure, written down, enforced, and visible on one page, within 90 days. The bill had to come down by at least 15% along the way.

![Map of this topic. A black header node, Enterprise Architecture, points to six parts. What it means on Azure, four views and one blueprint. Guardrails and visibility with Policy and Resource Graph. The resource hierarchy from tenant down to resource. The operating model, who owns which layer. Hierarchy as code with Azure CLI and Terraform. And interview questions, what they really ask.](../images/azure-enterprise-architecture/1796033826710-485956311.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Enterprise Architecture Means on Azure

> 💡 **In one line**
> 
> Enterprise architecture on Azure is the agreed blueprint for how the whole organisation uses the cloud: how tenants, management groups and subscriptions are laid out, which shared platform services exist, which standards apply everywhere, and who owns each part, all enforced with tools rather than slide decks.

Enterprise architecture is older than the cloud. It describes how a business, its applications, its data and its technology fit together. The cloud changes one thing: the blueprint can now be **enforced**. A rule like "production data stays in India" used to live in a PDF. On Azure it becomes a policy assignment that rejects a deployment to any other region.

Most enterprises borrow from a few well known frameworks instead of inventing their own.

| Framework | What it gives you | When you use it |
|---|---|---|
| TOGAF | A general method for enterprise architecture, cloud or not | Large firms with a formal architecture board |
| Microsoft Cloud Adoption Framework | Methodologies from Strategy and Plan to Ready, Adopt, Govern, Secure and Manage | Deciding how the organisation adopts and governs Azure |
| Azure Well Architected Framework | Five pillars: reliability, security, cost optimization, operational excellence, performance efficiency | Reviewing the design of one workload |
| Azure Architecture Center | Reference architectures and design patterns | Starting a new workload from a proven shape |

> The Cloud Adoption Framework shapes the estate. The Well Architected Framework shapes each workload inside it.

---

## 2. The Four Views, Mapped to Azure

Classic enterprise architecture looks at four views of the organisation. Each one turns into concrete Azure decisions.

| View | The question it answers | How it shows up on Azure |
|---|---|---|
| Business | Which business units and products exist? | Management groups and subscriptions per business unit or product |
| Application | Which systems run, and how do they connect? | Workload subscriptions, App Service, AKS, APIs behind API Management |
| Data | Where does each kind of data live, and who may see it? | Allowed regions, storage and database standards, Microsoft Purview for data catalogue |
| Technology | Which shared platforms does everyone use? | Hub network, ExpressRoute, central Log Analytics, Microsoft Entra ID |

For Saanvi this was the first useful exercise. The business view showed two business units, pharma and diagnostics. The technology view showed two of everything: two hubs, two ExpressRoute circuits, two log workspaces. That duplication was the clearest place to save money.

---

## 3. The Resource Hierarchy Is the Backbone

Every Azure enterprise architecture sits on the same hierarchy. Policies and role assignments set at a level flow down to everything below it, so where you place a subscription decides which rules it follows.

![Azure resource hierarchy from top to bottom. A black node, the Microsoft Entra tenant, one identity boundary. Below it the Tenant Root Group, created by Azure. Below that the yellow management group mg-pharma, which holds company wide policies. It has three children: Platform with the hub network, logs and identity; Landing Zones in yellow for application subscriptions; and Sandbox in grey for labs with a budget. Under Landing Zones sits the subscription sub-erp-prod, then the resource group rg-erp-prod-cin, then a black node for the resources, VMs, databases and storage.](../images/azure-enterprise-architecture/1796033827425-269758840.png)

*Rules set high in the tree apply to everything beneath them.*

- **Tenant:** the Microsoft Entra ID directory. It is the identity boundary, and every subscription trusts exactly one tenant.
- **Management groups:** folders for subscriptions. A tree can be up to six levels deep below the Tenant Root Group, not counting the subscription level.
- **Subscriptions:** the unit of billing, quota and access. Enterprises use many subscriptions to separate workloads and environments.
- **Resource groups:** a lifecycle container. Things that are deployed and deleted together live in one resource group.

> **Note**
> 
> One tenant for the whole company is the usual target. Separate tenants are justified for a real legal or regulatory split, not because two teams started separately. Saanvi's two tenants existed only because of the acquisition.

---

## 4. Building the Hierarchy as Code

An architecture that lives only in the portal drifts within weeks. Saanvi defined the tree in code so every change went through a pull request. The quick version uses the Azure CLI.

```bash
az account management-group create --name mg-pharma --display-name "Pharma Group"
az account management-group create --name mg-platform --display-name "Platform" --parent mg-pharma
az account management-group create --name mg-landingzones --display-name "Landing Zones" --parent mg-pharma
az account management-group create --name mg-sandbox --display-name "Sandbox" --parent mg-pharma

az account management-group subscription add --name mg-landingzones --subscription "sub-erp-prod"
az account management-group show --name mg-pharma --expand --query "children[].{Name:name, Type:type}" -o table
```

*Create the top of the tree, move an existing subscription under Landing Zones, then list the children of mg-pharma.*

The last command prints the direct children. In a lab tenant it looks like this; your names will match whatever you created.

```plaintext
Name             Type
---------------  -----------------------------------------
mg-platform      Microsoft.Management/managementGroups
mg-landingzones  Microsoft.Management/managementGroups
mg-sandbox       Microsoft.Management/managementGroups
```

For the long term, the same tree lives in Terraform with the azurerm provider. The subscription ID comes in as a variable so no IDs are hard coded.

```hcl
variable "erp_prod_subscription_id" {
  type = string
}

resource "azurerm_management_group" "root" {
  name         = "mg-pharma"
  display_name = "Pharma Group"
}

resource "azurerm_management_group" "landing_zones" {
  name                       = "mg-landingzones"
  display_name               = "Landing Zones"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group_subscription_association" "erp_prod" {
  management_group_id = azurerm_management_group.landing_zones.id
  subscription_id     = "/subscriptions/${var.erp_prod_subscription_id}"
}
```

*Management groups and a subscription placement. The provider and backend blocks are left out for space.*

---

## 5. Guardrails and Visibility

Writing a standard is easy. Making it true in 87 subscriptions is the real work. Saanvi used a simple loop: every standard became an architecture decision record in Git, then an Azure Policy definition, then an assignment at the right management group, then a report.

![A two row flow. Top row: a standard is agreed and written as a record in Git. It becomes policy as code, reviewed in a pull request, highlighted in yellow. A pipeline assigns it at a management group. Bottom row: Azure evaluates old and new resources. A Resource Graph report, in yellow, shows the gaps per subscription. The black final node says the standard is enforced everywhere.](../images/azure-enterprise-architecture/1796033828125-204981213.png)

*Each standard travels from a decision record to an enforced rule with a report.*

#### A tagging rule as policy

This rule blocks any new resource group without a `costCenter` tag. It is the `policyRule` part of a custom definition, saved as `rules.json`.

```json
{
  "if": {
    "allOf": [
      {
        "field": "type",
        "equals": "Microsoft.Resources/subscriptions/resourceGroups"
      },
      {
        "field": "[concat('tags[', parameters('tagName'), ']')]",
        "exists": "false"
      }
    ]
  },
  "then": {
    "effect": "deny"
  }
}
```

```bash
az policy definition create \
  --name require-rg-tag \
  --display-name "Require a tag on resource groups" \
  --mode All \
  --rules rules.json \
  --params '{"tagName":{"type":"String"}}' \
  --management-group mg-pharma

az policy assignment create \
  --name require-costcenter \
  --policy "/providers/Microsoft.Management/managementGroups/mg-pharma/providers/Microsoft.Authorization/policyDefinitions/require-rg-tag" \
  --scope "/providers/Microsoft.Management/managementGroups/mg-pharma" \
  --params '{"tagName":{"value":"costCenter"}}'
```

*Save the definition at mg-pharma, then assign it at the same level so every subscription below inherits it.*

#### Seeing the whole estate

Azure Resource Graph queries every subscription you can read in a second or two. The query below counts resources that still have no cost centre tag. It needs the `resource-graph` CLI extension.

```bash
az graph query -q "Resources | where isempty(tostring(tags['costCenter'])) | summarize untagged=count() by subscriptionId | order by untagged desc" --first 3 --query "data[].{Subscription:subscriptionId, Untagged:untagged}" -o table
```

On the merged tenant in week two, the output looked like this; your IDs and counts will differ.

```plaintext
Subscription                          Untagged
------------------------------------  ----------
4c1e8a2d-93b7-4f61-a0de-7b52c6e91f38  412
9a07d3f5-2e8c-4b19-8d46-1f3c7e5ab290  288
0d6b4f9e-71a2-4c3e-b85f-e2a9c4d17b63  175
```

---

## 6. The Operating Model: Who Owns What

Architecture fails when nobody owns a layer. Most enterprises settle on a small central team and many workload teams, with clear lines between them.

| Layer | Owner | Typical tasks |
|---|---|---|
| Tenant and management groups | Cloud platform team | Tree design, policy assignments, break glass accounts |
| Shared platform subscriptions | Platform and network teams | Hub network, firewall, ExpressRoute, central logs |
| Security baseline | Security team | Microsoft Defender for Cloud, policy initiatives, reviews |
| Cost and budgets | FinOps lead with finance | Tag standard, budgets, monthly cost reviews |
| Workload subscriptions | Application teams | Their apps, pipelines and resource groups inside the guardrails |
| Standards and exceptions | Architecture board or Cloud Center of Excellence | Approve decision records, time bound policy exemptions |

> 💡 **The real job of the central team**
> 
> A good platform team does not deploy every application. It builds the roads, the traffic rules and the speed cameras, and then lets application teams drive. If every request still needs a ticket to the central team, the architecture has become a bottleneck.

---

## 7. Saanvi's 90 Days, Replayed Properly

Here is how the merger clean up actually ran, in the order that worked.

1. **Map the four views:** one spreadsheet listing business units, applications, data classes and shared platforms, with an owner for each row.
2. **Pick one tenant:** the pharma tenant became the home. Role assignments for the 41 lab subscriptions were exported first, because changing a subscription's directory removes them.
3. **Build the tree in Terraform:** mg-pharma with Platform, Landing Zones and Sandbox, reviewed as a pull request.
4. **Move subscriptions in waves:** ten a week, each placed under Landing Zones so it inherited the guardrails on day one.
5. **Merge the platforms:** one hub network, one Log Analytics workspace, and the second ExpressRoute circuit retired after its traffic moved.
6. **Enforce and report:** tag and network policies at mg-pharma, with a weekly Resource Graph report sent to every owner.

By day 90, untagged resources had fallen from 34% to 2%, no storage account allowed public network access, and the monthly bill dropped from ₹46 lakh to ₹38.5 lakh, a saving of about 16%. The CIO got the one page view as a Resource Graph dashboard pinned in the portal.

---

## 8. Common Myths

**✅ Pros**

- Reality: enterprise architecture on Azure is enforced with policy, RBAC and code, not just documented.
- Reality: one tenant with a good management group tree serves most companies, even large ones.
- Reality: guardrails let application teams move faster because the safe path is already built.
- Reality: the architecture changes through pull requests and decision records as the business changes.

**❌ Cons**

- Myth: enterprise architecture is a set of diagrams for the architecture board.
- Myth: every business unit needs its own tenant to stay independent.
- Myth: governance always slows delivery down.
- Myth: once the design is approved, it never needs to change.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Management groups shaped like the org chart | Every reorganisation forces subscriptions to move | Shape the tree by policy needs, such as corp, online and sandbox |
| Assigning policies at each subscription | Hundreds of copies drift apart | Assign once at a management group and let it inherit |
| One giant subscription for everything | Quotas, access and cost all tangle together | Separate subscriptions per workload and environment |
| Starting with deny on day one | Existing deployments break without warning | Begin with audit, fix the gaps, then switch to deny |
| Building the tree by hand in the portal | Nobody can see who changed what | Keep the hierarchy and policies in Terraform or Bicep |

---

## 10. Interview Questions on This Topic

Senior DevOps and cloud architect interviews often open with a design question about many teams on Azure.

| Question | What a strong answer includes |
|---|---|
| How would you organise Azure for 50 teams? | One tenant, a management group tree, subscriptions per workload, policy and RBAC inherited |
| CAF versus Well Architected Framework? | CAF for the estate and adoption, WAF for reviewing a single workload |
| How do you enforce a standard in every subscription? | Policy definition, assignment at a management group, audit first, then deny |
| How do you find non compliant resources fast? | Azure Resource Graph queries and the Policy compliance view |
| When do you need more than one tenant? | Real legal or regulatory isolation, not team preference |

#### A weak answer and a strong one

> I would create a subscription for each team and give them owner access so they can work independently.

> I would keep one Entra tenant and build a management group tree with Platform, Landing Zones and Sandbox. Each workload gets its own subscriptions, placed under Landing Zones so tag, region and network policies inherit automatically. The tree and policies live in Terraform, and a weekly Resource Graph report shows gaps. During a merger I used this to cut untagged resources from 34% to 2%.

The strong answer names the structure, explains how rules reach every subscription, says how the design stays in code and ends with a measured result.

---

## 11. Try This Today

Management groups, Azure Policy and Resource Graph cost nothing on their own, so a free Azure account is enough. Plan about 40 minutes.

- **Create a small tree:** `mg-lab` with two children, `mg-lab-prod` and `mg-lab-sandbox`, using the CLI commands from section 4.
- **Place your subscription:** move your free subscription under `mg-lab-sandbox`.
- **Add a guardrail:** assign the tag rule from section 5 with the effect changed to `audit`, then create one tagged and one untagged resource group.
- **Query the estate:** run the Resource Graph query from section 5 and check that the untagged group appears.
- **Clean up:** remove the policy assignment and definition, move the subscription back, and delete the lab management groups.

---

## 12. Key Takeaways

- Enterprise architecture on Azure is a blueprint that is enforced with tools, not only drawn.
- The tenant, management group, subscription and resource group hierarchy is the backbone, and rules flow down it.
- Keep the hierarchy and policies in code so every change is reviewed.
- Policy enforces standards, and Resource Graph shows where the estate stands.
- A clear operating model says who owns each layer, so the central team builds roads instead of becoming a queue.
- Next up is **Azure Cost Management**, which shows how to see, split and control what all these subscriptions actually cost.
