# Regulatory Requirements

*Azure › Governance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-regulatory-requirements

Vanya led the platform team at a payment aggregator in Gurugram that processed about 6 lakh UPI and card transactions a day on Azure. The company was preparing its paperwork for RBI, and part of that was a system audit by an external auditor. Vanya expected a few small findings. The report came back with three serious ones and a deadline: fix them within 90 days, before the file went to the regulator.

Finding one: a storage account in Southeast Asia held nightly exports of transaction data, created two years earlier for an analytics trial and forgotten. Finding two: the Log Analytics workspace kept logs for only 30 days, while CERT-In directions require 180. Finding three: there was no written process to report a cyber incident within six hours. None of these were hacks. Each was a gap between what Indian law requires and how the Azure tenant was actually configured.

![Map of this topic. A black header node, Regulatory Requirements, points to six parts. What they are: laws you must prove. The Indian rulebook: RBI, CERT-In and DPDP. Data residency: India regions only. Logs and reporting: 180 days and 6 hours. Vanya's 90 days, fixing three audit findings. And interview questions, what they really ask.](../images/azure-regulatory-requirements/1796034178603-942843059.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Regulatory Requirements Are

> 💡 **In one line**
> 
> Regulatory requirements are legal obligations set by governments and regulators, such as where data may be stored, how long logs are kept and how fast incidents are reported, which a company must meet and be able to prove, with penalties or lost licences if it cannot.

The previous topic was about compliance with standards such as ISO 27001, which a company chooses to follow. Regulations are different: they are not optional. If your company is a bank, an NBFC, a payment company, an insurer or a broker, a regulator can audit you, fine you or stop your business. Even an ordinary SaaS startup in India must follow the CERT-In directions and the Digital Personal Data Protection Act.

A DevOps engineer does not need to be a lawyer. The job is to take each legal sentence, turn it into a technical **control**, enforce it in the cloud and keep the evidence.

> Lawyers read the regulation. Engineers make it true in every subscription, every day.

---

## 2. The Indian Rulebook

These are the rules Indian DevOps engineers meet most often. Always read the current text of the regulation that applies to your company, because regulators update them.

| Rule | Who it applies to | What it means for your cloud setup |
|---|---|---|
| RBI storage of payment system data (2018) | Payment system operators and their providers | Full payment data stored only in systems in India |
| CERT-In directions (April 2022) | Service providers, intermediaries, data centres, body corporates | Report listed incidents within 6 hours, keep logs 180 days in India, sync clocks to NIC or NPL time |
| Digital Personal Data Protection Act 2023 and DPDP Rules 2025 | Anyone processing digital personal data of people in India | Security safeguards, breach notification, consent, data deletion |
| SEBI CSCRF (2024) | SEBI regulated entities such as brokers and AMCs | Cyber resilience controls, audits, log and incident duties |
| PCI DSS v4.0.1 | Anyone storing, processing or transmitting card data | Network segmentation, encryption, logging, quarterly scans |
| GDPR | Companies handling personal data of people in the EU | Lawful basis, transfer rules, breach notice within 72 hours |

The DPDP Rules were notified in November 2025, with most duties for companies taking effect 18 months later. Penalties under the Act go up to ₹250 crore for failing to take reasonable security safeguards. Where a sector regulator such as RBI is stricter, the stricter rule still applies.

---

## 3. Turning a Rule Into a Control

Every regulation clause should travel the same path before an audit.

![How one regulation clause becomes evidence, from top to bottom. The regulation clause: payment data stays in India. The control, highlighted in yellow: no resources outside India. The Azure mechanism: the Allowed locations policy with Deny. Monitoring through compliance state and Resource Graph. Finally evidence, exports kept for the auditor, shown as the black outcome node.](../images/azure-regulatory-requirements/1796034179436-778577493.png)

*A clause is only met when a control enforces it and evidence shows it.*

| Requirement | Control | Azure mechanism |
|---|---|---|
| Payment data stored only in India | Resources only in Indian regions | Allowed locations policy with Deny at the top management group |
| Logs kept 180 days in India | Central log store with long retention | Log Analytics workspace in Central India, retention 180 days or more |
| Report incidents within 6 hours | Detection plus a runbook with owners | Microsoft Sentinel or Azure Monitor alerts, action groups, on call rota |
| Reasonable security safeguards | Encryption, least privilege, private access | Key Vault, Entra ID PIM, Private Endpoints, Defender for Cloud |
| Prove it to an auditor | Continuous measurement | Regulatory compliance dashboard, policy state exports |

Azure Policy also ships built in regulatory initiatives, including ones for the RBI IT Framework for Banks and for PCI DSS v4. They are a useful starting point, but they map only the controls Azure can check. Process controls, such as the six hour reporting runbook, stay with you.

---

## 4. Data Residency on Azure

Azure's public India regions are Central India in Pune, South India in Chennai and West India in Mumbai. Central India and West India are both paired with South India, so geo redundant storage in an Indian region replicates to another Indian region. That matters: GRS in Central India keeps both copies inside the country.

Vanya started by finding everything that was not in India. Azure Resource Graph reads all subscriptions in one query.

```bash
az graph query -q "resources
| where location !in~ ('centralindia', 'southindia', 'westindia', 'global')
| summarize count() by location, type" --query data -o table
```

*List resource types outside India across every subscription you can read. Resources marked global are reviewed separately.*

```plaintext
Count_    Location       Type
--------  -------------  ----------------------------------------
1         southeastasia  microsoft.storage/storageaccounts
2         eastus         microsoft.insights/components 
1         eastus         microsoft.web/serverfarms
```

On Vanya's tenant that showed the forgotten Singapore storage account and an old App Service plan in the US. Next, Vanya made sure it could not happen again, written as Terraform so the rule lives in Git.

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
  subscription_id = var.subscription_id
}

variable "subscription_id" {
  type = string
}

data "azurerm_management_group" "platform" {
  name = "mg-platform"
}

resource "azurerm_management_group_policy_assignment" "india_only" {
  name                 = "allowed-locations-in"
  display_name         = "Allowed locations: India only"
  management_group_id  = data.azurerm_management_group.platform.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = ["centralindia", "southindia", "westindia"]
    }
  })
}

resource "azurerm_log_analytics_workspace" "audit" {
  name                = "log-platform-audit"
  location            = "centralindia"
  resource_group_name = "rg-security"
  sku                 = "PerGB2018"
  retention_in_days   = 180
}
```

*main.tf: assign the built in Allowed locations policy at the top management group and create the audit workspace with 180 day retention.*

- **policy_definition_id:** the built in Allowed locations policy. Its effect is Deny, so a deployment to any other region fails.
- **management_group_id:** assigning at the top management group covers every current and future subscription.
- **retention_in_days = 180:** the CERT-In minimum. Many banks keep a year or more, and older data can move to cheaper long term retention.

> **Note**
> 
> The built in Allowed locations policy skips resources whose location is global, such as Azure DNS zones and Front Door profiles. Those services still process data at the edge, so review them in your data flow diagram instead of assuming the policy covers them.

---

## 5. Logs, Clocks and the Six Hour Clock

CERT-In's directions have three technical duties that land straight on the platform team: keep logs of ICT systems for a rolling 180 days within India, report listed incident types to CERT-In within six hours of noticing them, and keep system clocks synced to the NTP servers of NIC or NPL, or to sources traceable to them.

![The incident reporting flow. Top row from left to right: an incident is detected and an alert fires, which starts the clock. Triage, highlighted in yellow, decides whether it is reportable. Logs are pulled from the 180 day store in India. The second row continues: report to CERT-In within 6 hours, also yellow, then follow up with RBI, customers and the Data Protection Board, shown as the black final node.](../images/azure-regulatory-requirements/1796034180142-391009726.png)

*Six hours is short. The runbook and the log store must exist before the incident, not during it.*

For an existing workspace, the retention change is one command. The second command confirms it; on Vanya's tenant the output looked like this.

```bash
az monitor log-analytics workspace update \
  --resource-group rg-security \
  --workspace-name log-platform-audit \
  --retention-time 180

az monitor log-analytics workspace show \
  --resource-group rg-security \
  --workspace-name log-platform-audit \
  --query "{Name:name, Location:location, Retention:retentionInDays}" -o table
```

```plaintext
Name                Location      Retention
------------------  ------------  -----------
log-platform-audit  centralindia  180
```

Retention alone is not enough. Every subscription must actually send its activity logs and resource diagnostics to that workspace, which is exactly what DeployIfNotExists policies from the previous topic are good at.

---

## 6. Vanya's 90 Days

1. **Inventory**: the Resource Graph query found 4 resources outside India; the Singapore export moved to Central India and the old copy was deleted.
2. **Enforce residency**: the Terraform assignment applied Allowed locations with Deny at the top management group.
3. **Fix logging**: retention went to 180 days, and a diagnostic settings initiative sent every subscription's logs to the central workspace.
4. **Write the runbook**: who triages, who files the CERT-In report, who informs RBI and customers, with phone numbers and a template.
5. **Rehearse**: a tabletop drill timed the team from alert to draft report in 2 hours 40 minutes.
6. **Collect evidence**: policy compliance exports, the Terraform pull requests, the drill notes and the runbook went into the audit folder.

> 💡 **What changed**
> 
> The auditor re-checked all three findings on day 71 and closed them. The real change was that each requirement now had an owner, a control in code and evidence that refreshes itself, so the next audit would be a review, not a fire drill.

---

## 7. Common Myths

**✅ Pros**

- Reality: choosing an India region is only a start; backups, exports and logs can still leave.
- Reality: Microsoft's certifications cover the platform; regulatory duties stay with your company.
- Reality: CERT-In directions and DPDP apply to ordinary startups too, not only banks.
- Reality: built in initiatives help, but process controls like incident reporting are yours.

**❌ Cons**

- Myth: our app runs in Central India, so data residency is solved.
- Myth: Azure is compliant with RBI rules, so we are too.
- Myth: regulations only matter for banks and big companies.
- Myth: assigning a regulatory initiative makes us compliant.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Default 30 day log retention | Audit finding against the 180 day rule | Set 180 days or more on the central workspace |
| Allowed locations at one subscription | New subscriptions can deploy anywhere | Assign at the top management group |
| Forgetting exports and test copies | Regulated data quietly sits abroad | Run a residency query across all subscriptions monthly |
| No incident runbook | The six hour window passes while people search for owners | Write, assign and rehearse the runbook |
| Treating global services as covered | Edge services handle data outside the policy | Review global resources in the data flow separately |

---

## 9. Interview Questions on This Topic

Fintech, banking and insurance interviews in India ask these almost every time.

| Question | What a strong answer includes |
|---|---|
| How do you enforce data residency in Azure? | Allowed locations with Deny at the top management group, Indian region pairs, a Resource Graph audit |
| What do the CERT-In directions require? | 6 hour incident reporting, 180 day logs in India, clocks synced to NIC or NPL |
| Compliance versus regulatory requirement? | Standards are chosen; regulations are law, with regulators who audit and penalise |
| How do you prove log retention? | Workspace settings in code, diagnostic settings policy, compliance exports |
| What does DPDP change for engineers? | Security safeguards, breach notification, deletion and consent handling |

#### A weak answer and a strong one

> We keep everything in an India region, so we follow RBI rules.

> For RBI payment data storage I assign Allowed locations with Deny at the top management group, keep GRS within Indian region pairs and run a monthly Resource Graph check for anything outside India. For CERT-In, our central workspace keeps 180 days of logs and we rehearse a six hour reporting runbook. In my last role that closed three audit findings in 71 days.

The strong answer names the regulations, maps each to a control and shows proof from real work.

---

## 10. Try This Today

On a free Azure account, about 30 minutes, at no cost:

- **Query:** run the Resource Graph residency query above in Cloud Shell and note any resources outside India.
- **Enforce:** assign the built in Allowed locations policy to a test resource group with only `centralindia` allowed.
- **Test:** try `az storage account create` in `eastus` in that group and read the policy error.
- **Read:** skim the CERT-In directions of 28 April 2022 and list every duty that touches your platform.

---

## 11. Key Takeaways

- Regulations are law; standards are chosen. Both need controls and evidence.
- RBI payment data rules, CERT-In directions and DPDP are the main Indian rules for cloud teams.
- Enforce residency with Allowed locations at the top management group and check with Resource Graph.
- Keep logs 180 days in India and rehearse a six hour incident reporting runbook.
- Built in regulatory initiatives cover technical checks; process duties remain yours.
- Next up is **Resource Governance**, which brings management groups, policy, RBAC and tags together into one operating model.
