# Azure Well-Architected Framework

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-azure-well-architected-framework

Aadhya was the lead cloud engineer at an edtech company in Hyderabad that ran live classes for about 1.2 lakh school students. Everything lived on Azure: App Service for the web app, AKS for the video signalling service, Azure SQL and a dozen storage accounts. The platform had grown fast, and it showed. The Azure bill had climbed to ₹14 lakh a month, there had been three outages in one quarter, and a security audit had just found a storage account with public blob access holding class recordings.

The new CTO did not want another round of quick fixes. The request was clear: review the whole platform properly, tell us what is wrong in order of importance, and give us a plan we can follow every quarter. Aadhya had heard of the Azure Well-Architected Framework but had never used it seriously. This lesson follows how that review went, and why it worked better than the firefighting that came before.

![Map of this topic. A black header node labelled Azure Well-Architected Framework points to a dashed box with six parts. The five pillars, what each one asks, in yellow. Tradeoffs, you cannot max everything, in yellow. The review cycle, assess, fix, repeat. Finding gaps with Advisor and Resource Graph. Guardrails in CI, PSRule on every pull request. And interview questions, what they really ask, in grey.](../images/azure-azure-well-architected-framework/1796033662405-893822575.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Well-Architected Framework Is

> 💡 **In one line**
> 
> The Azure Well-Architected Framework is Microsoft's set of design principles, checklists and tradeoff guidance, organised into five pillars, that helps you judge and improve the quality of a workload running on Azure.

It is not a product you deploy and it does not cost anything. It is guidance on Microsoft Learn plus a few tools that put it into practice:

- **Pillar guidance:** design principles, a checklist and tradeoffs for each of the five pillars.
- **Azure Well-Architected Review:** a free self assessment on Microsoft Learn that asks questions about your workload and produces prioritised recommendations.
- **Azure Advisor:** scans your real subscriptions and gives recommendations grouped in categories that line up with the pillars.
- **Service guides and reference architectures:** advice for specific services such as App Service, AKS and Azure SQL, and proven designs you can copy.

The key word is **workload**: a set of resources and code that delivers one business outcome, such as live classes or payments. You review workloads, not whole subscriptions.

---

## 2. The Five Pillars

| Pillar | The question it asks | Typical Azure features |
|---|---|---|
| Reliability | Does it stay up and recover within agreed targets? | Availability zones, failover groups, Front Door, backups |
| Security | Are identities, networks and data protected? | Microsoft Entra ID, managed identities, Key Vault, Defender for Cloud |
| Cost Optimization | Are we paying only for value we get? | Cost Management, budgets, reservations, savings plans, autoscale |
| Operational Excellence | Can we deploy, observe and change it safely? | IaC, pipelines, Azure Monitor, safe deployment practices |
| Performance Efficiency | Does it meet demand as load changes? | Autoscale, caching, CDN, right sized SKUs, load testing |

Each pillar has its own lesson after this one. For now, the point is that every architecture decision touches more than one pillar at the same time.

---

## 3. Tradeoffs: You Cannot Max Every Pillar

Adding a second region improves reliability but roughly doubles some costs. Inspecting all traffic through a firewall improves security but adds latency. The framework does not tell you to win every pillar. It asks you to make tradeoffs on purpose and write them down.

| Decision | Pillar that gains | Pillar that pays | How Aadhya decided |
|---|---|---|---|
| Zone redundant AKS node pools | Reliability | Cost | Yes for the signalling service, which is live class critical |
| Second region for the web app | Reliability | Cost and operations | No for now; RTO of 1 hour was acceptable |
| Private endpoints for storage | Security | Operational Excellence | Yes; recordings are children's data |
| Premium SSD for every database | Performance Efficiency | Cost | Only for the two busiest databases |

> **Note**
> 
> A tradeoff you wrote down is a decision. A tradeoff nobody noticed is a risk. Keep these in a short decision record next to the code.

---

## 4. The Review Cycle

A review is not a one time audit. Aadhya set it up as a loop that runs every quarter.

![Review cycle from top to bottom. Define the workload, its critical flows and targets. Run the review using the Well-Architected assessment, highlighted in yellow. Prioritise by impact against effort. Fix in code with Terraform or Bicep changes. Monitor with Advisor score and alerts, shown in black. A dashed arrow goes from Monitor back to Run the review, because the cycle repeats every quarter.](../images/azure-azure-well-architected-framework/1796033664034-679932313.png)

*The framework works when it becomes a habit, not a one off report.*

1. **Define the workload:** list the critical flows (join a live class, play a recording, pay fees) with an owner and a target for each.
2. **Run the review:** open the Azure Well-Architected Review on Microsoft Learn, choose the core pillars and answer honestly with the team in the room.
3. **Prioritise:** sort recommendations by business impact and effort. Aadhya got 41 of them and picked 12 for the first quarter.
4. **Fix in code:** every change goes through Terraform or Bicep and a pull request, never by clicking in the portal.
5. **Monitor:** track Advisor score and the open items, then run the review again next quarter and compare.

---

## 5. Finding Gaps With Advisor and Resource Graph

The assessment reflects what the team believes. Advisor and Azure Resource Graph show what is actually deployed. Advisor uses the categories Cost, Security, Reliability (called `HighAvailability` in the CLI), Operational Excellence and Performance.

```bash
az advisor recommendation list --query "[].{Category:category, Impact:impact, Problem:shortDescription.problem}" --output table
```

*Lists every Advisor recommendation in the current subscription with its category and impact.*

In Aadhya's subscription the output looked like this, trimmed to five rows; your list will differ:

```plaintext
Category               Impact    Problem
---------------------  --------  -------------------------------------------------------
Cost                   High      Right-size or shutdown underutilized virtual machines
Cost                   Medium    Consider virtual machine reserved instance to save money
HighAvailability       Medium    Use Availability zones for better resiliency and availability
Security               High      Storage account public access should be disallowed
OperationalExcellence  Low       Repair invalid log alert rules
```

Resource Graph answers questions across all subscriptions in seconds using KQL. Two queries Aadhya ran on day one:

```bash
az graph query -q "Resources | where type =~ 'microsoft.compute/virtualmachines' | where isnull(zones) | project name, resourceGroup, location" --query "data" --output table

az graph query -q "Resources | where type =~ 'microsoft.storage/storageaccounts' | where tobool(properties.allowBlobPublicAccess) == true | project name, resourceGroup" --query "data" --output table
```

*VMs not pinned to any zone, and storage accounts that still allow public blob access. Needs the resource-graph CLI extension.*

```plaintext
Name               ResourceGroup
-----------------  ---------------
stedulivecontent   rg-edu-prod
stedutempuploads   rg-edu-dev
```

```bash
az storage account update --name stedulivecontent --resource-group rg-edu-prod --allow-blob-public-access false
```

*The fix for the audit finding, later copied into Terraform so it cannot drift back.*

---

## 6. Guardrails in the Pipeline

Fixing today's gaps is half the job. The other half is stopping new ones. **PSRule for Azure** is an open source rule set from Microsoft that checks Bicep and ARM templates against Well-Architected rules, each tagged with its pillar. Aadhya's infrastructure team used Bicep, so this check runs on every pull request that touches `infra/`.

```yaml
name: waf-checks

on:
  pull_request:
    branches: [main]
    paths:
      - "infra/**"

permissions:
  contents: read

jobs:
  psrule:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Check Bicep against Well-Architected rules
        uses: microsoft/ps-rule@v2
        with:
          modules: PSRule.Rules.Azure
          inputPath: infra/
```

*.github/workflows/waf-checks.yml, checked with actionlint.*

```yaml
configuration:
  AZURE_BICEP_FILE_EXPANSION: true

input:
  pathIgnore:
    - ".github/"
    - "*.md"
```

*ps-rule.yaml at the repo root tells PSRule to expand Bicep files before checking them.*

When a rule fails, the pull request check fails and the log names the rule and the resource, so a public storage account or a missing TLS setting never reaches production again.

![How one finding becomes a fix, in two rows. Top row: a finding from Advisor or the assessment, a tradeoff check against agreed targets, highlighted in yellow, and a backlog item with an owner and due date. Bottom row: a pull request with the infrastructure as code change, the PSRule check where pillar rules pass, highlighted in yellow, and deployed, finding closed, shown in black.](../images/azure-azure-well-architected-framework/1796033665000-115970413.png)

*Every finding ends as a reviewed code change, never a silent portal click.*

---

## 7. Aadhya's First Quarter

The 12 chosen items, all shipped through Terraform and pull requests, covered every pillar:

- **Security:** public blob access turned off, recordings moved behind private endpoints, secrets moved to Key Vault with managed identities.
- **Reliability:** zone redundant AKS node pools for signalling and a tested database restore.
- **Cost:** 11 idle VMs removed, dev environments shut down at night, a one year reservation for steady compute.
- **Operational Excellence:** PSRule in CI and alerts tied to the critical flows.
- **Performance:** Azure Front Door caching for recorded class video.

> 💡 **What changed**
> 
> The bill dropped from ₹14 lakh to about ₹10.2 lakh a month, the next four months had no major outage, and the auditor closed the storage finding. More important, the team now had a list ordered by impact and a date for the next review, instead of reacting to whatever broke last.

---

## 8. Common Myths

**✅ Pros**

- Reality: it is free guidance and tools; you only pay for the changes you choose to make.
- Reality: the five pillars pull against each other, so the goal is balanced, recorded tradeoffs.
- Reality: Advisor sees deployed resources; the assessment also covers process and design.
- Reality: workloads change, so the review is repeated, often every quarter or after big changes.

**❌ Cons**

- Myth: the Well-Architected Framework is a paid Microsoft service.
- Myth: a good architecture scores the maximum on every pillar.
- Myth: Advisor alone is a Well-Architected review.
- Myth: you do the review once at launch and you are done.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reviewing a whole subscription at once | Hundreds of findings with no clear owner | Review one workload with its own team |
| Fixing everything Advisor lists | Money and time spent on low impact items | Prioritise by business impact and effort |
| Fixing in the portal | Changes drift back on the next Terraform apply | Make every fix an IaC pull request |
| Ignoring tradeoffs | A reliability fix quietly doubles the bill | Record each tradeoff and who approved it |
| Answering the assessment alone | Optimistic answers hide real gaps | Answer with developers, ops and security together |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the five pillars of the Azure Well-Architected Framework. | Reliability, Security, Cost Optimization, Operational Excellence, Performance Efficiency |
| How do you run a Well-Architected review? | Pick a workload, use the assessment, check reality with Advisor, prioritise, fix in code, repeat |
| Give a tradeoff between two pillars. | A concrete example like multi region versus cost, and how it was decided |
| How do you stop new issues from appearing? | Policy and PSRule style checks in CI, IaC only changes |
| What is the difference between Advisor and the assessment? | Advisor scans deployed resources; the assessment covers design and process too |

#### A weak answer and a strong one

> The Well-Architected Framework is Microsoft's best practices with five pillars. We follow it in our project.

> It is Microsoft's guidance for judging a workload across five pillars: reliability, security, cost, operational excellence and performance. In my last role we reviewed our live class platform with the Well-Architected assessment, checked it against Advisor and Resource Graph, picked 12 of 41 findings for the quarter, shipped them as Terraform changes and added PSRule to CI. The bill fell by about 27% and the public storage audit finding was closed.

The strong answer names the pillars, shows a process and gives measured results.

---

## 11. Try This Today

Everything here is free with an Azure free account.

- **Take the assessment:** search Microsoft Learn for the Azure Well-Architected Review and complete it for a small project of yours.
- **Read Advisor:** run the `az advisor recommendation list` command above and map each row to its pillar.
- **Query your estate:** install the extension with `az extension add --name resource-graph` and run the public storage query.
- **Add a guardrail:** put the PSRule workflow into a test repository with one Bicep file and open a pull request.

---

## 12. Key Takeaways

- The Azure Well-Architected Framework judges a workload across five pillars and is free to use.
- Pillars pull against each other, so good design means deliberate, written tradeoffs.
- Combine the assessment for design and process with Advisor and Resource Graph for what is really deployed.
- Ship every fix as an IaC pull request and add checks like PSRule so issues do not come back.
- Repeat the review regularly; Aadhya's first quarter cut the bill to ₹10.2 lakh and closed the audit finding.
- Next up is **Reliability**, which goes deep into the first pillar: targets, zones, failover and proving your recovery plan works.
