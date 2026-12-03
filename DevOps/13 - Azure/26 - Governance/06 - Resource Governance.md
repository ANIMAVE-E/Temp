# Resource Governance

*Azure › Governance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-resource-governance

Kartik was the only cloud engineer at an online exam platform in Pune that ran entrance test practice for about 4 lakh students. Over three years, nine teams had opened 38 Azure subscriptions. Everyone had Owner on their own subscription, and everyone did things a little differently. In August the finance team found ₹5.8 lakh of extra spend. A data science intern had started four GPU virtual machines in East US for a weekend experiment and forgotten them for 19 days.

The same month an ISO 27001 auditor asked two simple questions. Can you show every storage account that allows public access? Can you prove nobody can create resources outside India? Kartik spent three days running `az` commands subscription by subscription and pasting results into a spreadsheet. The answers were embarrassing: three public storage accounts, one holding scanned answer sheets. The CTO asked for something better: rules that stop these mistakes before they happen, and answers in minutes instead of days. That is resource governance.

![Map of this topic. A black header node, Resource Governance, points to six parts. Management groups, one scope for every rule. Azure Policy, deny, modify and audit. The toolkit, seven tools with one job. Resource Graph, the whole estate in KQL. Governance as code, Terraform for every rule. And interview questions, what they really ask.](../images/azure-resource-governance/1796033917260-204952725.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Resource Governance Means

> 💡 **In one line**
> 
> Resource governance is the set of scopes, rules, access controls and inventory tools that keep every Azure resource inside the company's security, cost and compliance decisions, automatically and across every subscription.

Governance is not a document on SharePoint. A document says "use only Indian regions". Governance makes a request for East US fail with an error, records who tried, and shows the auditor a compliance report. The rule lives in the platform, so it works at 2 AM and on the intern's first day.

Good governance answers four questions at any moment: **where** do rules apply (scope), **what** is allowed (policy), **who** can act (access) and **what exists** right now (inventory). If any one of these needs a spreadsheet, the estate is not governed yet.

---

## 2. The Governance Toolkit

Azure gives you several tools, and each answers a different question. Kartik needed all of them, wired together.

| Tool | Question it answers | Example from Kartik's estate |
|---|---|---|
| Management groups | Where does a rule apply? | One policy on mg-exam covers all 38 subscriptions |
| Azure Policy | What may be created and how? | Deny any region outside India |
| Azure RBAC | Who can do which action? | Developers get Contributor, not Owner |
| Resource locks | What must never be deleted by accident? | CanNotDelete on the results database |
| Tags | Who owns it and who pays? | costCentre and owner on every resource |
| Azure Resource Graph | What exists right now, everywhere? | All public storage accounts in one query |
| Cost Management budgets | When should someone be warned about spend? | Alert at 80% of ₹50,000 for sandbox |

> **Note**
> 
> Azure Blueprints used to bundle policies, roles and templates together. It was retired in 2026, and Microsoft points teams to Template Specs, Deployment Stacks and plain infrastructure as code instead. If an old runbook mentions Blueprints, treat it as history.

---

## 3. Scope First: Management Groups

A rule is only as useful as its scope. Assigning the same policy 38 times, once per subscription, is how drift starts. A **management group** is a container for subscriptions, and anything assigned to it, policies or roles, is inherited by every subscription and resource below it. A tenant can have up to 10,000 management groups, and the tree supports six levels of depth below the root.

![Management group tree from top to bottom. At the top is the Tenant Root Group, created by Azure, shown in black. Under it is mg-exam in yellow, which holds company wide policies. mg-exam has three children: Production with strict deny rules, Non Production with the same rules and smaller sizes, and Sandbox in grey with budget caps and no peering. Production holds two subscriptions, sub-exams-prod for the exam engine and sub-payments-prod for fee collection. Sandbox holds sub-ds-sandbox for data science tests.](../images/azure-resource-governance/1796033919098-391212991.png)

*Group subscriptions by how they must be governed, not by team names that change every reorg.*

Kartik built this tree with the Azure CLI. It needs management group permissions at the tenant root, which a Global Administrator can grant by elevating access once.

```bash
az account management-group create --name mg-exam --display-name "Exam Platform"
az account management-group create --name mg-exam-prod --display-name "Production" --parent mg-exam
az account management-group create --name mg-exam-nonprod --display-name "Non Production" --parent mg-exam
az account management-group create --name mg-exam-sandbox --display-name "Sandbox" --parent mg-exam
az account management-group subscription add --name mg-exam-prod --subscription "sub-exams-prod"
az account management-group subscription add --name mg-exam-sandbox --subscription "sub-ds-sandbox"
```

*Create a company level group, three children, and move subscriptions into place. A subscription can sit in only one management group.*

---

## 4. Guardrails With Azure Policy

**Azure Policy** checks resource requests against rules. Every rule has an *effect*: `Deny` blocks the request, `Audit` only reports, `Modify` and `Append` change the request, and `DeployIfNotExists` creates a missing companion resource such as diagnostic settings. Here is where policy sits in the life of one request.

![Flow of one request in two rows. First row: an engineer runs az vm create. Resource Manager checks the token. Azure RBAC, in yellow, checks whether the action is allowed. Second row: Azure Policy, in yellow, can deny or modify the request. The resource is created and locks guard it. Finally a compliance scan runs, with results in Resource Graph, shown in black.](../images/azure-resource-governance/1796033919786-953084545.png)

*RBAC decides who may act. Policy decides what the result may look like.*

#### Block regions outside India

Kartik started with the built-in *Allowed locations* policy, assigned once at `mg-exam`. Looking the definition up by display name avoids pasting GUIDs into scripts.

```bash
MG_ID=$(az account management-group show --name mg-exam --query id -o tsv)
POLICY=$(az policy definition list --query "[?displayName=='Allowed locations'].name" -o tsv)
az policy assignment create \
  --name allowed-locations-india \
  --display-name "Allowed locations: India only" \
  --policy "$POLICY" \
  --scope "$MG_ID" \
  --params '{"listOfAllowedLocations":{"value":["centralindia","southindia","westindia"]}}'
```

*The policy ignores resource groups and resources that use the global region, so services like Front Door still work.*

When someone tries East US again, Resource Manager refuses before a single rupee is spent. The CLI error looks like this, trimmed for space; your IDs will differ.

```plaintext
(RequestDisallowedByPolicy) Resource 'vm-gpu-trial' was disallowed by policy.
Policy identifiers: '[{"policyAssignment":{"name":"Allowed locations: India only",
"id":"/providers/Microsoft.Management/managementGroups/mg-exam/providers/
Microsoft.Authorization/policyAssignments/allowed-locations-india"}, ...}]'.
Code: RequestDisallowedByPolicy
```

#### A custom rule for public blobs

No built-in matched the exact wording the auditor wanted, so Kartik wrote a small custom rule. Saved as `deny-public-blob.json`, it denies any storage account unless public blob access is explicitly switched off.

```json
{
  "if": {
    "allOf": [
      {
        "field": "type",
        "equals": "Microsoft.Storage/storageAccounts"
      },
      {
        "not": {
          "field": "Microsoft.Storage/storageAccounts/allowBlobPublicAccess",
          "equals": "false"
        }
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
  --name deny-public-blob \
  --display-name "Deny public blob access on storage accounts" \
  --mode All \
  --rules deny-public-blob.json \
  --management-group mg-exam
az policy assignment create \
  --name deny-public-blob \
  --policy "$MG_ID/providers/Microsoft.Authorization/policyDefinitions/deny-public-blob" \
  --scope "$MG_ID"
```

*Create the definition at the management group so every child can use it, then assign it at the same scope.*

---

## 5. Fixing What Already Exists

A new `Deny` assignment only blocks new requests and changes. The three old public storage accounts kept running and simply showed as non compliant. For existing resources you have two choices: fix them by hand after the report, or let a `Modify` or `DeployIfNotExists` policy fix them through a **remediation task**.

Tags are the classic case. Finance wanted a `costCentre` tag on everything. The built-in *Inherit a tag from the resource group if missing* policy copies the tag down, and a remediation task applies it to the thousands of resources that already exist. The assignment needs a managed identity with a role that can write tags.

```bash
POLICY=$(az policy definition list --query "[?displayName=='Inherit a tag from the resource group if missing'].name" -o tsv)
az policy assignment create \
  --name inherit-costcentre \
  --policy "$POLICY" \
  --scope "$MG_ID" \
  --params '{"tagName":{"value":"costCentre"}}' \
  --mi-system-assigned --location centralindia \
  --role "Tag Contributor" --identity-scope "$MG_ID"
az policy remediation create \
  --name fix-costcentre-tags \
  --policy-assignment inherit-costcentre \
  --management-group mg-exam
az policy state summarize --management-group mg-exam \
  --query "results.{resources:nonCompliantResources, policies:nonCompliantPolicies}"
```

*Assign with a system assigned identity, run remediation for existing resources, then check the summary.*

On Kartik's tenant the summary looked like this before the cleanup; your counts will differ.

```plaintext
{
  "resources": 212,
  "policies": 3
}
```

Compliance results refresh on a standard cycle about every 24 hours, and also after a resource changes. To check sooner, `az policy state trigger-scan` starts an on demand scan for a subscription or resource group.

---

## 6. Seeing the Whole Estate With Resource Graph

The auditor's first question took Kartik three days. With **Azure Resource Graph** it takes one query. Resource Graph indexes resources across every subscription you can read, and you query it with KQL, the same language used in Log Analytics.

```bash
az extension add --name resource-graph
az graph query --management-groups mg-exam --query "data" -o table -q "
resources
| where type =~ 'microsoft.storage/storageaccounts'
| where properties.allowBlobPublicAccess == true
| project name, resourceGroup, subscriptionId"
```

*Find every storage account that still allows public blob access, across all subscriptions under mg-exam.*

```plaintext
Name               ResourceGroup          SubscriptionId
-----------------  ---------------------  ------------------------------------
stanswerscans01    rg-exams-prod-data     6f1c2a90-3b7e-4d1a-9c55-0e2b8f7a41d3
stmocktestassets   rg-mocktest-dev        b9e04d17-52a8-4c3f-8e61-7d2c9a0f13b6
stdsexperiments    rg-ds-sandbox          2d7a9c41-0f6e-4b8d-a3c2-5e91f0b7c824
```

```bash
az graph query --management-groups mg-exam --query "data" -o table -q "
resources
| where type =~ 'microsoft.compute/virtualmachines'
| summarize vms = count() by location
| order by vms desc"
```

*Count virtual machines by region. Anything outside India stands out at once.*

```plaintext
Location      Vms
------------  -----
centralindia  61
southindia    14
eastus        4
```

The four VMs in East US were the forgotten GPU machines. Resource Graph does not block anything; it is the eyes of governance, while policy is the hands. The `policyresources` table in the same service holds compliance states, so you can build one dashboard for both.

---

## 7. Governance as Code With Terraform

Rules clicked together in the portal are hard to review and easy to break. Kartik moved the management groups, policy assignments and locks into Terraform, so every change goes through a pull request and a plan.

```hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "exam_db_rg_id" {
  type = string
}

data "azurerm_policy_definition" "allowed_locations" {
  display_name = "Allowed locations"
}

resource "azurerm_management_group" "root" {
  name         = "mg-exam"
  display_name = "Exam Platform"
}

resource "azurerm_management_group" "prod" {
  name                       = "mg-exam-prod"
  display_name               = "Production"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = "allowed-locations-india"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id
  parameters = jsonencode({
    listOfAllowedLocations = {
      value = ["centralindia", "southindia", "westindia"]
    }
  })
}

resource "azurerm_management_lock" "exam_db" {
  name       = "lock-no-delete"
  scope      = var.exam_db_rg_id
  lock_level = "CanNotDelete"
  notes      = "Exam results database. Remove only with a change ticket."
}
```

*Management groups, the India only assignment and a delete lock, all reviewed in Git. The provider also needs a subscription to authenticate against when you run plan.*

> 💡 **Why code matters here**
> 
> A governance rule changes the behaviour of every subscription below it. A pull request with a plan output lets a second person see that a Deny effect is about to hit 38 subscriptions before it happens, not after the first failed deployment.

---

## 8. Kartik's Estate, Replayed Properly

Here is how the six weeks of work went, in the order Kartik would do it again.

1. **Inventory first:** run Resource Graph queries for regions, public endpoints and untagged resources, and share the numbers.
2. **Build the tree:** create mg-exam with Production, Non Production and Sandbox, and move all 38 subscriptions in.
3. **Fix access:** replace Owner with Contributor for developers and keep Owner for two platform engineers through Privileged Identity Management.
4. **Audit before deny:** assign the location and public blob policies with an audit effect for one week and read the report.
5. **Switch to deny:** after fixing the 11 real exceptions, change the effect to Deny and add a delete lock on the results database.
6. **Remediate tags:** run the costCentre remediation task and add a ₹50,000 monthly budget alert on the sandbox subscription.

Three months later the auditor asked the same two questions. Kartik answered both in under ten minutes from Resource Graph and the policy compliance page, and the sandbox has not crossed its budget since.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: Deny policies stop bad requests before any cost or exposure happens.
- Reality: assigning at a management group covers new subscriptions automatically.
- Reality: policy controls what resources look like, RBAC controls who acts; you need both.
- Reality: an audit week first keeps teams on your side.

**❌ Cons**

- Myth: a monthly report of bad resources is enough governance.
- Myth: each subscription owner should assign their own policies.
- Myth: tight RBAC alone keeps resources compliant.
- Myth: switch every rule to Deny on day one and deal with the noise later.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assigning policies per subscription | Rules drift and new subscriptions start ungoverned | Assign at the management group |
| Starting with Deny everywhere | Pipelines fail and teams ask for blanket exemptions | Audit for a week, fix, then Deny |
| Forgetting existing resources | Deny does not fix what already exists | Use remediation tasks or fix from the report |
| Long assignment names at management group scope | Creation fails, the limit there is 24 characters | Use short names and a clear display name |
| Everyone keeps Owner | Anyone can remove locks and assignments | Contributor for teams, Owner through PIM |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you govern 50 subscriptions? | Management group tree, policies and roles at group level, Resource Graph for inventory |
| Policy versus RBAC? | RBAC controls who can act, policy controls what the result may look like |
| What policy effects do you know? | Deny, Audit, Modify, Append, DeployIfNotExists, AuditIfNotExists, and when to use each |
| How do you fix resources created before a policy? | Compliance report, remediation tasks with a managed identity |
| What replaced Azure Blueprints? | Template Specs, Deployment Stacks and infrastructure as code with policy assignments |

#### A weak answer and a strong one

> We use Azure Policy to make sure resources are compliant, and we give people the right roles.

> I put all subscriptions under a management group tree split by environment, and assign policies and roles at that level so new subscriptions inherit them. Location and public access rules ran in audit for a week, then moved to Deny. Existing resources were fixed with remediation tasks, and Resource Graph answers audit questions in minutes. On my last platform that cut a three day audit to ten minutes.

The strong answer shows scope, rollout order, a plan for old resources and a measurable result. Interviewers often follow up on exactly those points.

---

## 11. Try This Today

You can try all of this on a free Azure account in about 30 minutes. Policy and Resource Graph themselves cost nothing.

- **Create a group:** make a management group called `mg-lab` and move your free subscription into it.
- **Assign a guardrail:** assign *Allowed locations* with only `centralindia` at `mg-lab`.
- **Test it:** create a resource group in `eastus` (allowed, because this policy skips resource groups), then try `az storage account create` in it and read the RequestDisallowedByPolicy error.
- **Query it:** run the Resource Graph region query from section 6 and confirm your resources appear.
- **Clean up:** delete the assignment and move the subscription back to the root group.

---

## 12. Key Takeaways

- Resource governance means scope, rules, access and inventory working together, enforced by the platform.
- Management groups give one place to assign policies and roles for many subscriptions.
- Azure Policy effects range from Audit to Deny to automatic fixes through Modify and DeployIfNotExists.
- Deny blocks new mistakes; remediation tasks and reports deal with old ones.
- Resource Graph answers estate wide questions in one KQL query.
- Next up is **Naming Conventions**, which shows how to name resources so anyone can tell what, where and which environment from the name alone.
