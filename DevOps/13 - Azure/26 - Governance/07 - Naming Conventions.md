# Naming Conventions

*Azure › Governance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-naming-conventions

Charvi was an SRE at a telemedicine company in Hyderabad that handled about 18,000 doctor consultations a day. The Azure estate had grown to 1,400 resources across six subscriptions, and the names told the history of every rushed release: `test2`, `newstorage123`, `myvm-final` and three different virtual machines called `vm-app-01`.

At 11:20 one night an alert fired: *vm-app-01 CPU at 98%*. Charvi found a `vm-app-01`, restarted it and watched the graph. Nothing changed. That machine was in a UAT subscription. The real one sat in production, and patients waited 25 more minutes for video calls to connect. In the review, the head of engineering asked a simple question: why can a name not tell us which environment it lives in? Charvi took ownership of the fix.

![Map of this topic. A black header node, Naming Conventions, points to six parts. The CAF pattern, type, workload, environment and region. Type abbreviations such as rg, vnet, st and kv. Azure name rules for length, characters and scope. Names in Terraform from one locals block. Enforce with Policy by denying bad prefixes. And interview questions, what they really ask.](../images/azure-naming-conventions/1796034121498-45715213.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Naming Convention Is

> 💡 **In one line**
> 
> A naming convention is an agreed, written pattern for resource names, so that anyone reading a name can tell what the resource is, which workload it serves, which environment and region it runs in, without opening the portal.

Names matter more in Azure than in many other places for one reason: **most resources cannot be renamed**. A resource group, a storage account or a virtual machine keeps its name for life. To change it you create a new one and move or migrate everything. A bad name chosen in a hurry on day one stays in alerts, bills and runbooks for years.

A good convention is short enough to fit Azure's length limits, strict enough to be checked by a script, and boring enough that nobody has to think about it.

---

## 2. The Pattern Microsoft Recommends

The Microsoft Cloud Adoption Framework (CAF) suggests building names from a fixed set of parts, joined by hyphens where the resource allows them. Charvi adopted it almost as is.

![Anatomy of one name in two rows. First row: rg, the resource type in yellow, then telecare, the workload, then prod, the environment. Second row: cin for Central India, the region, then 001, the instance number, then the full name rg-telecare-prod-cin-001 in black.](../images/azure-naming-conventions/1796034122354-654600123.png)

*Each part answers one question. Read left to right: what, for whom, which stage, where, which copy.*

- **Resource type:** a short abbreviation such as `rg` or `vm`, always first so names sort by type.
- **Workload:** the application or service, such as `telecare` or `billing`.
- **Environment:** a small fixed list: `dev`, `uat`, `prod`.
- **Region:** a short code from one published table, such as `cin` for Central India.
- **Instance:** a padded number like `001`, so the tenth copy still sorts correctly.

With this pattern, the alert at 11:20 would have said `vm-telecare-prod-cin-001`, and nobody would restart a UAT box by mistake.

---

## 3. Resource Type Abbreviations

The CAF publishes a long list of abbreviations. These are the ones a DevOps engineer types every week.

| Resource | Abbreviation | Example name |
|---|---|---|
| Resource group | rg | rg-telecare-prod-cin-001 |
| Virtual network / subnet | vnet / snet | vnet-telecare-prod-cin-001, snet-app |
| Network security group | nsg | nsg-telecare-app-prod-cin-001 |
| Public IP address | pip | pip-agw-telecare-prod-cin-001 |
| Virtual machine | vm | vm-telecare-prod-cin-001 |
| Storage account | st | sttelecareprodcin001 |
| Key vault | kv | kv-telecare-prod-cin-001 |
| AKS cluster | aks | aks-telecare-prod-cin-001 |
| Container registry | cr | crtelecareprodcin001 |
| Log Analytics workspace | log | log-platform-prod-cin-001 |

> **Note**
> 
> Abbreviations are a convention, not an Azure rule. Azure accepts any valid name. The value comes from everyone in the company using the same list, so publish it in the platform repo next to the Terraform code.

---

## 4. Azure Name Rules You Cannot Ignore

Each resource type has its own allowed length, characters and uniqueness scope. A pattern that ignores them breaks at deploy time.

| Resource | Length | Allowed characters | Must be unique in |
|---|---|---|---|
| Resource group | 1 to 90 | Letters, digits, hyphens, underscores, periods, parentheses | Subscription |
| Storage account | 3 to 24 | Lowercase letters and digits only | All of Azure |
| Key vault | 3 to 24 | Letters, digits, hyphens; starts with a letter | All of Azure |
| Container registry | 5 to 50 | Letters and digits only | All of Azure |
| Windows VM computer name | 1 to 15 | No spaces or most symbols | Your network, in practice |
| Virtual network | 2 to 64 | Letters, digits, hyphens, underscores, periods | Resource group |

Two rules catch most teams. Storage accounts allow no hyphens and no capitals, which is why the example drops the hyphens to `sttelecareprodcin001`. Globally unique names can already be taken by another company, so check before you commit to one.

```bash
az storage account check-name --name sttelecareprodcin001
```

*Ask Azure whether a storage account name is free.*

When the name is free the response looks like this:

```plaintext
{
  "message": null,
  "nameAvailable": true,
  "reason": null
}
```

---

## 5. What Goes in a Name and What Goes in a Tag

Teams often try to squeeze everything into the name: owner, cost centre, project code. Names cannot change, but owners and cost centres do. Charvi used one simple test.

![Decision flow from top to bottom. A black node, new information such as owner, environment, region or cost. First question in yellow: can it ever change, as owners and teams do? If yes, put it in a tag such as owner, costCentre or team. If no, a second yellow question: is it needed at a glance, in alerts and bills? If yes, put it in the name: type, workload, environment, region. If no, put it in a tag such as project code or data class.](../images/azure-naming-conventions/1796034123283-534286516.png)

*Stable facts that you need at a glance go in the name. Everything else goes in tags.*

So `prod` and `cin` live in the name, while `owner=video-team` and `costCentre=CC-114` live in tags, where a reorg is a one line change.

---

## 6. Generating Names in Terraform

Hand typed names drift. Charvi moved name building into one Terraform `locals` block that every module reads, so nobody types a name twice.

```hcl
variable "workload" {
  type    = string
  default = "telecare"
}

variable "environment" {
  type    = string
  default = "prod"

  validation {
    condition     = contains(["dev", "uat", "prod"], var.environment)
    error_message = "environment must be dev, uat or prod."
  }
}

variable "region" {
  type    = string
  default = "centralindia"
}

variable "instance" {
  type    = string
  default = "001"
}

locals {
  region_codes = {
    centralindia = "cin"
    southindia   = "sin"
    westindia    = "win"
  }
  suffix = "${var.workload}-${var.environment}-${local.region_codes[var.region]}-${var.instance}"
  names = {
    resource_group = "rg-${local.suffix}"
    vnet           = "vnet-${local.suffix}"
    aks            = "aks-${local.suffix}"
    key_vault      = substr("kv-${local.suffix}", 0, 24)
    storage        = substr(replace("st${local.suffix}", "-", ""), 0, 24)
    registry       = replace("cr${local.suffix}", "-", "")
  }
}

output "names" {
  value = local.names
}
```

*One place builds every name. The validation block rejects environments outside the agreed list.*

Running `terraform plan` on this file alone shows the generated names without touching Azure:

```plaintext
Changes to Outputs:
  + names = {
      + aks            = "aks-telecare-prod-cin-001"
      + key_vault      = "kv-telecare-prod-cin-001"
      + registry       = "crtelecareprodcin001"
      + resource_group = "rg-telecare-prod-cin-001"
      + storage        = "sttelecareprodcin001"
      + vnet           = "vnet-telecare-prod-cin-001"
    }

You can apply this plan to save these new output values to the Terraform
state, without changing any real infrastructure.
```

Notice the `substr` on the key vault and storage names. It keeps them inside the 24 character limit even when someone picks a long workload name. Pass `-var environment=staging` and the plan stops with *environment must be dev, uat or prod*.

#### A quick check in CI

For names that do not come from Terraform, such as a vault created by a script, Charvi added a small check to the pipeline.

```bash
#!/usr/bin/env bash
set -uo pipefail
fails=0
check() {
  local kind=$1 name=$2 pattern=$3
  if [[ $name =~ $pattern ]]; then
    printf 'OK    %-3s %s\n' "$kind" "$name"
  else
    printf 'FAIL  %-3s %s\n' "$kind" "$name"
    fails=$((fails + 1))
  fi
}
check rg "rg-telecare-prod-cin-001" '^rg-[a-z0-9]+-(dev|uat|prod)-(cin|sin|win)-[0-9]{3}$'
check st "sttelecareprodcin001" '^st[a-z0-9]{1,22}$'
check st "st-telecare-prod" '^st[a-z0-9]{1,22}$'
check kv "kv-telecare-production-cin-001" '^kv-[a-z0-9-]{1,21}$'
echo "$fails name(s) break the convention"
exit "$fails"
```

*Each check is a regular expression for one resource type. The script exits non zero when any name breaks the rule, which fails the pipeline.*

Run locally with bash on a Mac or Linux machine, it prints:

```plaintext
OK    rg  rg-telecare-prod-cin-001
OK    st  sttelecareprodcin001
FAIL  st  st-telecare-prod
FAIL  kv  kv-telecare-production-cin-001
2 name(s) break the convention
```

---

## 7. Enforcing Names With Azure Policy

Scripts only check code that goes through the pipeline. People still click in the portal. Azure Policy closes that gap by checking the `name` field of every request. The `notLike` operator accepts one `*` wildcard, which is enough to enforce the type prefix.

```json
{
  "if": {
    "anyOf": [
      {
        "allOf": [
          { "field": "type", "equals": "Microsoft.Resources/subscriptions/resourceGroups" },
          { "field": "name", "notLike": "rg-*" }
        ]
      },
      {
        "allOf": [
          { "field": "type", "equals": "Microsoft.Network/virtualNetworks" },
          { "field": "name", "notLike": "vnet-*" }
        ]
      },
      {
        "allOf": [
          { "field": "type", "equals": "Microsoft.KeyVault/vaults" },
          { "field": "name", "notLike": "kv-*" }
        ]
      }
    ]
  },
  "then": {
    "effect": "deny"
  }
}
```

*Saved as naming-policy.json. Mode All is needed so the rule also sees resource groups.*

```bash
az policy definition create \
  --name naming-prefixes \
  --display-name "Names must start with the CAF type prefix" \
  --mode All \
  --rules naming-policy.json \
  --management-group mg-telecare
MG_ID=$(az account management-group show --name mg-telecare --query id -o tsv)
az policy assignment create \
  --name naming-prefixes \
  --display-name "Naming: CAF type prefixes" \
  --policy "$MG_ID/providers/Microsoft.Authorization/policyDefinitions/naming-prefixes" \
  --scope "$MG_ID"
az group create --name telecare-test --location centralindia
```

*Create the definition, assign it to the management group, then test it with a badly named resource group.*

The last command fails as intended. The error is trimmed here; your IDs will differ.

```plaintext
(RequestDisallowedByPolicy) Resource 'telecare-test' was disallowed by policy.
Policy identifiers: '[{"policyAssignment":{"name":"Naming: CAF type prefixes", ...}]'.
Code: RequestDisallowedByPolicy
```

> 💡 **Start with audit**
> 
> Charvi first assigned the rule with an audit effect for two weeks. The compliance report listed 212 old names. They were left alone, since renaming means recreating, and only new resources had to follow the pattern. The deny version went live after every pipeline was passing.

---

## 8. Charvi's Estate, Replayed Properly

1. **Write it down:** one page in the platform repo with the pattern, the abbreviation table and the region code table.
2. **Build names in code:** the shared Terraform locals block and the CI name check.
3. **Audit first:** assign the naming policy as audit and share the report with every team.
4. **Deny for new resources:** switch to deny once pipelines pass, with an exemption only for the legacy UAT subscription.
5. **Fix alerts:** include the resource group and subscription name in every alert, not just the resource name.
6. **Rename on rebuild:** when an old resource is rebuilt anyway, give it a proper name.

Two months later a similar alert fired at night: *vm-telecare-prod-cin-002 CPU at 97%*. The on call engineer knew the workload, environment and region from the name alone and fixed it in eight minutes.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: most Azure resources keep their name for life, so naming is a day one decision.
- Reality: changing facts like owner and cost centre belong in tags.
- Reality: a convention only works when code generates it and policy checks it.
- Reality: old names can stay; enforce the rule for new resources.

**❌ Cons**

- Myth: we can always rename things later.
- Myth: a good name should include the owner and the cost centre.
- Myth: a wiki page is enough to keep names consistent.
- Myth: adopting a convention means renaming everything at once.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hyphens or capitals in storage names | Deployment fails with an invalid name error | Drop hyphens and use lowercase for st names |
| No region code table | sin means South India to one team and Southeast Asia to another | Publish one region code table |
| Long workload names | Key vault and storage names pass 24 characters | Use short workload names and substr in code |
| Names like vm-app-01 everywhere | Same name in many subscriptions, wrong box restarted | Put environment and region in the name |
| Owner in the name | A team change leaves a misleading name forever | Use an owner tag |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What naming pattern do you use in Azure? | CAF style: type, workload, environment, region, instance, with an example |
| Why not rename later? | Most resources cannot be renamed; changing means recreate and migrate |
| Name or tag for cost centre? | Tag, because it changes and tags can be updated in place |
| How do you enforce a convention? | Names generated in IaC, CI regex checks, Azure Policy with audit then deny |
| Any tricky resource rules? | Storage: 3 to 24 lowercase letters and digits, globally unique; key vault 24 characters |

#### A weak answer and a strong one

> We name resources properly with the environment in the name so it is clear.

> We follow the CAF pattern, for example rg-telecare-prod-cin-001: type, workload, environment, region code and instance. Names come from one Terraform locals block, CI checks names from scripts, and an Azure Policy denies resources without the right prefix. Changing facts like owner go in tags. Storage and key vault names are trimmed to 24 characters because those limits break deployments otherwise.

The strong answer gives a real example, explains how the rule is enforced and shows awareness of Azure limits. That is what separates experience from reading.

---

## 11. Try This Today

This takes about 20 minutes and costs nothing.

- **Write your pattern:** pick five parts and write an abbreviation table for ten resource types you use.
- **Generate names:** copy the Terraform block from section 6, run `terraform init` and `terraform plan`, and change the variables to see the names change.
- **Break it:** set `workload` to a 20 letter word and see `substr` keep the key vault name within 24 characters.
- **Check a real name:** on a free Azure account, run `az storage account check-name` for your storage name.
- **Optional:** assign the naming policy in audit mode on your free subscription and read the compliance page the next day.

---

## 12. Key Takeaways

- Most Azure resources cannot be renamed, so pick a convention before the first deployment.
- The CAF pattern of type, workload, environment, region and instance makes names readable at 11 PM.
- Respect per resource rules: storage accounts take only lowercase letters and digits, up to 24 characters.
- Stable facts go in names; changing facts like owner and cost centre go in tags.
- Generate names in code and enforce them with CI checks and Azure Policy.
- Next up is **Landing Zones**, which brings naming, policy and subscriptions together into a ready, governed home for every new workload.
