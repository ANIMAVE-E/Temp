# Tags

*Azure › Governance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-tags

Esha was the DevOps engineer closest to finance at a B2B software company in Chennai that sold three products: payroll, HR and attendance. The Azure bill had crossed ₹38 lakh a month across six subscriptions and about 2,100 resources. The CFO wanted a simple table for the board: what does each product cost to run? Esha opened Cost Management, chose group by tag, and saw the biggest bar labelled *untagged*.

About 41% of resources had no tags at all. The rest used `env`, `Env` and `environment`, with values like `Prod`, `prod` and `production`. Esha spent two weeks building the report by hand in a spreadsheet, matching resource names to teams on Slack. Along the way, Esha found disks, public IPs and old VMs worth ₹4.2 lakh a month that no team would admit to owning. The CFO got the table, but asked if next month would also take two weeks.

![Map of this topic. A black header node labelled Tags points to a dashed box with six parts. Name and value pairs, rules and limits, in yellow. A tagging standard, with env, app, owner and costCenter. Hands on CLI, merge, replace and search. Enforce with Policy, deny, inherit and remediate, in yellow. Cost by tag, Esha's finance report. And interview questions, what they really ask, in grey.](../images/azure-tags/1796034334248-456386161.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Tags Are

> 💡 **In one line**
> 
> A tag is a name and value pair, such as env=prod or costCenter=CC-1042, that you attach to an Azure subscription, resource group or resource so you can organise, report on, govern and automate across them.

Tags are metadata. They do not change how a resource behaves, but almost every management tool understands them: Cost Management can group spend by them, Azure Policy can require them, scripts can filter on them and Azure Resource Graph can query them across every subscription at once.

One fact surprises nearly everyone: **tags are not inherited**. A tag on a resource group does not appear on the resources inside it. You make that happen with Azure Policy or with your infrastructure code, as later sections show.

---

## 2. Rules and Limits

| Rule | Detail |
|---|---|
| Where tags go | Subscriptions, resource groups and most resource types |
| Pairs per item | Up to 50 tag name and value pairs on each resource, group or subscription |
| Name length | 512 characters, or 128 for storage accounts |
| Value length | 256 characters |
| Case | Tag names are case insensitive for operations; values are case sensitive |
| Characters not allowed in names | Less than, greater than, percent, ampersand, backslash, question mark and forward slash |
| Visibility | Stored as plain text and readable by anyone with read access |

> **Note**
> 
> Never put secrets, passwords or personal data in tags. They show up in exports, billing files and anyone's portal view.

Some services are stricter, for example Azure DNS zones and Traffic Manager do not accept spaces in tag names. Short camelCase or lowercase names avoid all of these edge cases.

---

## 3. Designing a Tagging Standard

Esha's first move was not a command. It was a one page standard agreed with the three product leads and finance. Fewer tags that are always present beat twenty tags that are half filled.

| Tag | Allowed values | Why it exists |
|---|---|---|
| env | prod, staging, dev | Separate production cost and apply stricter rules |
| app | payroll, hrms, attendance, shared | Cost per product line for the board |
| owner | A team email address | Someone to ask before deleting |
| costCenter | Finance codes like CC-1042 | Charge back to the right budget |
| dataClass | public, internal, confidential | Optional, drives security reviews |

Notice the rules: one spelling per name, lowercase values from a fixed list, and a team address for `owner` rather than a person who might leave.

---

## 4. Applying Tags With Azure CLI

The most important thing to learn is the difference between *replace* and *merge*. Many tag commands replace the whole set, so a careless command can wipe tags other teams added.

```bash
az group update --name rg-payroll-prod --tags env=prod app=payroll owner=payroll-team@example.com costCenter=CC-1042

id=$(az storage account show --name stpayslipsprod --resource-group rg-payroll-prod --query id --output tsv)
az tag update --resource-id "$id" --operation Merge --tags env=prod app=payroll owner=payroll-team@example.com costCenter=CC-1042
```

*az group update with --tags replaces every tag on the group. az tag update with --operation Merge adds or updates only the tags you pass and keeps the rest.*

The `az tag update` call returns the full tag set now on the resource. From Azure Cloud Shell the output looks like this; the subscription ID will differ:

```plaintext
{
  "id": "/subscriptions/9b2d4c61-7e3a-4f0b-8c15-2a6d9e4f7b30/resourceGroups/rg-payroll-prod/providers/Microsoft.Storage/storageAccounts/stpayslipsprod/providers/Microsoft.Resources/tags/default",
  "name": "default",
  "properties": {
    "tags": {
      "app": "payroll",
      "costCenter": "CC-1042",
      "dataClass": "confidential",
      "env": "prod",
      "owner": "payroll-team@example.com"
    }
  },
  "type": "Microsoft.Resources/tags"
}
```

The `dataClass` tag survived because Merge leaves existing tags alone. With `--operation Replace` it would have been removed.

#### Finding things by tag

```bash
az resource list --tag app=payroll --query "[].{name:name, type:type, group:resourceGroup}" --output table
```

```plaintext
Name                Type                               Group
------------------  ---------------------------------  ---------------
stpayslipsprod      Microsoft.Storage/storageAccounts  rg-payroll-prod
app-payroll-api     Microsoft.Web/sites                rg-payroll-prod
asp-payroll-prod    Microsoft.Web/serverFarms          rg-payroll-prod
```

To find what is missing across all six subscriptions at once, Esha used Azure Resource Graph (the `resource-graph` CLI extension installs on first use).

```bash
az graph query -q "resources | where isnull(tags['costCenter']) | summarize count() by type | order by count_ desc | take 4" --query "data[].{type:type, count:count_}" --output table
```

```plaintext
Type                                     Count
---------------------------------------  -------
microsoft.compute/disks                  212
microsoft.network/networkinterfaces      188
microsoft.network/publicipaddresses      97
microsoft.compute/virtualmachines        64
```

Resource Graph returns types in lowercase. Disks and NICs topped the list because they were created automatically with VMs and nobody tagged them.

---

## 5. Tags in Infrastructure Code

For anything created by Terraform, tags belong in the code. The azurerm provider has no provider wide default tags, so a common pattern is a `locals` map merged into every resource.

```hcl
locals {
  common_tags = {
    env        = "prod"
    app        = "payroll"
    owner      = "payroll-team@example.com"
    costCenter = "CC-1042"
  }
}

resource "azurerm_resource_group" "payroll" {
  name     = "rg-payroll-prod"
  location = "southindia"
  tags     = local.common_tags
}

resource "azurerm_storage_account" "payslips" {
  name                     = "stpayslipsprod"
  resource_group_name      = azurerm_resource_group.payroll.name
  location                 = azurerm_resource_group.payroll.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  tags                     = merge(local.common_tags, { dataClass = "confidential" })
}
```

*Every resource gets the same four standard tags, and extra tags are merged in where needed.*

Terraform also exposes tag drift. If someone adds a tag in the portal, or a Policy modify effect adds one, the next `terraform plan` shows it being removed. Either add that tag to the code or tell Terraform to ignore tags that Policy owns, so the two do not fight on every run.

---

## 6. Enforcing Tags With Azure Policy

A standard on a wiki page decays in a month. Esha used Azure Policy to make it stick, with two kinds of rules.

![Policy flow from top to bottom. A create request for a new disk in rg-payroll-prod goes to Azure Policy, which evaluates it before creation, in yellow. Policy splits into two paths. The inherit policy copies costCenter from the resource group, and leads to the resource being created with the right tags, in black. The deny policy, in grey, blocks the request if there is still no costCenter.](../images/azure-tags/1796034335115-616208822.png)

*Inherit fixes what it can, deny blocks what it cannot.*

```json
{
  "if": {
    "field": "tags['costCenter']",
    "exists": "false"
  },
  "then": {
    "effect": "deny"
  }
}
```

*require-tag.json: the policy rule that denies any resource without a costCenter tag.*

```bash
az policy definition create --name require-costcenter-tag --display-name "Require costCenter tag on resources" --mode Indexed --rules require-tag.json

az policy assignment create --name require-costcenter --policy require-costcenter-tag --scope /subscriptions/9b2d4c61-7e3a-4f0b-8c15-2a6d9e4f7b30
```

*Indexed mode evaluates only resource types that support tags and location, so resource groups themselves are not checked by this rule.*

- **Start with audit:** change the effect to `audit` for two weeks, read the compliance report, then switch to `deny`.
- **Inherit from the group:** assign the built in policy *Inherit a tag from the resource group if missing* for each standard tag. It uses the modify effect and a managed identity.
- **Fix existing resources:** modify policies only act on new or updated resources, so create a remediation task to tag what already exists.

---

## 7. Cost by Tag, and Esha's Report

![Cost flow in two rows. First row, left to right: resources tagged with app, env and costCenter. Usage records carry the tags. Cost analysis groups by the app tag, in yellow. An arrow goes down to the second row: a saved view, monthly per product. Then the finance report, cost per product line, in black.](../images/azure-tags/1796034335765-843138127.png)

*Once tags are on resources, the monthly finance report is a saved view, not a spreadsheet.*

In Cost Management, open **Cost analysis**, set the scope to the management group or billing account, choose **Group by: Tag** and pick `app`. Save it as a view and schedule a monthly export. Two caveats matter. Tags appear in cost data only from the day they are applied, so last month stays untagged. And not every charge carries resource tags, so expect a small unallocated bucket. For Enterprise Agreement and Microsoft Customer Agreement accounts, the tag inheritance setting in Cost Management can apply subscription and group tags to usage records without touching the resources.

Tags also power automation. Esha's dev VMs now stop every night with one scheduled command:

```bash
az vm deallocate --ids $(az vm list --query "[?tags.env=='dev'].id" --output tsv)
```

#### How Esha rolled it out

1. Agreed the five tag standard with product leads and finance.
2. Ran the Resource Graph query to measure the gap: 41% untagged.
3. Tagged every resource group, then ran remediation for the inherit policies.
4. Assigned the costCenter rule in audit mode, fixed the noisy teams, then switched to deny.
5. Added the locals map to every Terraform module.
6. Built the saved cost view grouped by app and shared it with finance.

> 💡 **Six weeks later**
> 
> Tag coverage went from 59% to 97%. The board report now takes ten minutes. Every unowned resource got an owner or got deleted, which cut ₹3.6 lakh a month from the bill. The ₹4.2 lakh mystery was mostly orphaned disks and public IPs left behind by deleted VMs.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: tags are not inherited; use Policy or code to copy them down.
- Reality: tags only appear in cost data from the day they are added.
- Reality: a small enforced set beats a long list nobody fills in.
- Reality: tags are plain text metadata, never a place for secrets.

**❌ Cons**

- Myth: tagging the resource group tags everything inside it.
- Myth: adding tags today fixes last quarter's cost reports.
- Myth: more tags always means better governance.
- Myth: tags are hidden, so connection strings there are fine.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using replace when you meant merge | Other teams' tags vanish | Use az tag update with --operation Merge |
| Free text values | prod, Prod and production split every report | Fix allowed values and enforce them with Policy |
| Person names as owner | Owner leaves, resource is orphaned | Use a team email or group |
| Jumping straight to deny | Deployments break across teams on day one | Audit first, then deny |
| Forgetting existing resources | Only new resources comply | Run remediation tasks for modify policies |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Are Azure tags inherited? | No; use the inherit policy, Cost Management tag inheritance or IaC |
| How do you enforce tagging? | Azure Policy: audit then deny, modify to inherit, remediation tasks |
| How do you find untagged resources? | Azure Resource Graph query or Policy compliance view |
| Merge versus replace? | az tag update --operation Merge keeps existing tags; replace overwrites |
| What tags do you standardise? | env, app, owner, costCenter, with fixed allowed values |

#### A weak answer and a strong one

> Tags are labels on resources. We add env and owner tags so we know what is what.

> Tags are name and value pairs on subscriptions, groups and resources, up to 50 per item, and they are not inherited. We agreed five standard tags, enforced costCenter with a deny policy after an audit period, copied group tags down with the inherit policy plus remediation, and report cost per product from a saved Cost analysis view. Tag coverage went from 59% to 97% and we found ₹3.6 lakh a month of orphaned resources.

---

## 10. Try This Today

Free on any Azure subscription, because tags, Policy assignments and Resource Graph queries cost nothing. Use Cloud Shell.

- **Tag a group:** create `rg-tag-lab` with `env=dev` and `costCenter=CC-0001`, then create an empty storage account inside it.
- **See no inheritance:** run `az resource list --resource-group rg-tag-lab --query "[].tags"` and notice the account has no tags.
- **Merge versus replace:** add two tags with Merge, then one with Replace, and compare the results.
- **Query the gap:** run the Resource Graph query from section 4 on your subscription.
- **Clean up:** delete the resource group when done.

---

## 11. Key Takeaways

- Tags are name and value pairs on subscriptions, groups and resources, used for cost, governance and automation.
- They are not inherited, and they reach cost data only from the day they are applied.
- Agree a short standard with fixed values, and use a team address for owner.
- Prefer Merge over Replace, keep tags in Terraform, and find gaps with Resource Graph.
- Enforce with Azure Policy: audit, then deny, plus inherit with remediation.
- Next up is **Blueprints concepts**, which explains how Azure Blueprints packaged policies, roles and templates for repeatable environments, and what replaced them.
