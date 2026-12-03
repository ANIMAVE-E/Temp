# Operational Excellence

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-operational-excellence

Samar was a site reliability engineer at a logistics company in Chennai. The shipment tracking API ran on Azure App Service and Azure SQL, and about 3 lakh parcels a day depended on it. Releases happened on Friday nights. One senior engineer uploaded a zip file through the portal, restarted the app and refreshed the browser until it looked fine. Each release meant about 45 minutes of downtime, and 3 of the last 8 releases had been rolled back by hand.

Then came the Diwali peak. A release went out at 11 PM, and a config value someone had changed in the portal weeks earlier, without telling anyone, broke the new code. Tracking updates stopped for 40,000 shipments. The team found out 50 minutes later from customer complaints on social media, and the fix took another hour because nobody knew what the old setting had been.

The CTO asked Samar for one thing: make releases boring. The Operational Excellence pillar of the Azure Well-Architected Framework became Samar's playbook, and this lesson follows it.

![Map of this topic. A black header node reads Operational Excellence and points to six parts in a dashed box. Five principles, from culture to automation. Safe releases with slots, swaps and rollback. Everything as code with Terraform and drift checks. See and respond with alerts, KQL and postmortems. Pipelines with Azure Pipelines stages. And interview questions, what they really ask.](../images/azure-operational-excellence/1796033882588-931788660.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Operational Excellence Actually Is

> 💡 **In one line**
> 
> Operational Excellence is the Well-Architected pillar about running a workload predictably: defining everything as code, releasing through automated and reversible pipelines, observing the system closely, and learning from every incident so the same failure does not happen twice.

Reliability asks whether the system stays up. Operational Excellence asks how your team builds, changes and runs it. A system can be perfectly designed and still go down because someone edited a setting by hand. Microsoft describes the pillar with five design principles.

| Design principle | What it means in practice | Azure tools |
|---|---|---|
| Embrace DevOps culture | Shared ownership, blameless learning, small changes | Azure Boards, postmortem templates |
| Establish development standards | Code review, branching rules, shared conventions | Azure Repos or GitHub, branch policies |
| Evolve operations with observability | Measure health, alert on what users feel | Azure Monitor, Application Insights, Log Analytics |
| Deploy with confidence | Automated, gradual and reversible releases | Azure Pipelines, deployment slots, environments |
| Automate for efficiency | Remove repetitive manual work and toil | Terraform or Bicep, Azure Automation, runbooks |

---

## 2. The Release Path Samar Built

The first change was the shape of a release. Instead of one person uploading a zip, every change follows the same path, and every step can be repeated or reversed.

![Release path from top to bottom. Merge to main through a reviewed pull request. Build and test, one artifact per commit. Deploy to the staging slot and smoke test the healthz endpoint, highlighted in yellow. Approval gate on the track-prod environment. Swap into production, a warm slot with no downtime, highlighted in yellow. At the bottom, in black, watch and roll back, with alerts and a fast swap back.](../images/azure-operational-excellence/1796033883857-8712072.png)

*The same artifact moves from staging to production. Nothing is rebuilt along the way.*

- **One artifact:** the zip that passed the tests in staging is exactly the zip that reaches production.
- **Deployment slots:** App Service runs a staging copy of the app on the same plan. Slots need the Standard tier or higher.
- **Swap:** Azure warms up the staging slot, then switches the routing, so users never hit a cold app.
- **Rollback:** swapping again puts the previous version back in about a minute or two.

---

## 3. Everything as Code, Including the App Settings

The Diwali outage came from a setting nobody could see in Git. Samar moved the App Service, its staging slot and its health check into Terraform, so every change goes through a pull request.

```hcl
resource "azurerm_service_plan" "track" {
  name                = "asp-track-prod"
  resource_group_name = "rg-track-prod"
  location            = "centralindia"
  os_type             = "Linux"
  sku_name            = "P1v3"
}

resource "azurerm_linux_web_app" "track" {
  name                = "app-track-api"
  resource_group_name = "rg-track-prod"
  location            = "centralindia"
  service_plan_id     = azurerm_service_plan.track.id
  https_only          = true

  site_config {
    always_on                         = true
    health_check_path                 = "/healthz"
    health_check_eviction_time_in_min = 5

    application_stack {
      node_version = "22-lts"
    }
  }

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_linux_web_app_slot" "staging" {
  name           = "staging"
  app_service_id = azurerm_linux_web_app.track.id

  site_config {
    always_on                         = true
    health_check_path                 = "/healthz"
    health_check_eviction_time_in_min = 5

    application_stack {
      node_version = "22-lts"
    }
  }
}
```

*App Service plan, app and staging slot with a health check. Validated with terraform validate on the azurerm 4.x provider.*

Code only helps if reality matches it. A nightly pipeline runs this script to catch **drift**, changes made outside Terraform.

```bash
#!/usr/bin/env bash
set -uo pipefail
terraform init -input=false
terraform plan -input=false -detailed-exitcode -out=drift.tfplan
rc=$?
if [ "$rc" -eq 2 ]; then
  echo "Drift detected in production"
  terraform show -no-color drift.tfplan | head -40
  exit 1
fi
exit "$rc"
```

*With -detailed-exitcode, plan exits 0 for no changes, 1 for an error and 2 when changes are pending.*

The first night it ran, it found two settings changed in the portal. This is what that part of the plan looks like; your resources will differ.

```plaintext
  # azurerm_linux_web_app.track will be updated in-place
  ~ resource "azurerm_linux_web_app" "track" {
        id   = "/subscriptions/.../resourceGroups/rg-track-prod/providers/Microsoft.Web/sites/app-track-api"
        name = "app-track-api"
      ~ site_config {
          ~ always_on = false -> true
        }
    }

Plan: 0 to add, 1 to change, 0 to destroy.
Drift detected in production
```

---

## 4. One Pipeline for Every Release

Samar wrote the release path as an Azure Pipelines YAML file in the repo. The production stage targets an **environment** called `track-prod`, where the team configured an approval check, so a human confirms before the swap.

```yaml
trigger:
  branches:
    include:
      - main

pool:
  vmImage: ubuntu-latest

variables:
  appName: app-track-api
  resourceGroup: rg-track-prod
  stagingUrl: https://app-track-api-staging.azurewebsites.net

stages:
  - stage: Build
    jobs:
      - job: build
        steps:
          - task: NodeTool@0
            inputs:
              versionSpec: "22.x"
          - script: |
              npm ci
              npm test
              npm run build
            displayName: Install, test and build
          - task: ArchiveFiles@2
            inputs:
              rootFolderOrFile: "$(System.DefaultWorkingDirectory)"
              includeRootFolder: false
              archiveFile: "$(Build.ArtifactStagingDirectory)/app.zip"
          - publish: "$(Build.ArtifactStagingDirectory)/app.zip"
            artifact: app

  - stage: Staging
    dependsOn: Build
    jobs:
      - deployment: deploy_staging
        environment: track-staging
        strategy:
          runOnce:
            deploy:
              steps:
                - task: AzureWebApp@1
                  inputs:
                    azureSubscription: sc-track-prod
                    appType: webAppLinux
                    appName: $(appName)
                    deployToSlotOrASE: true
                    resourceGroupName: $(resourceGroup)
                    slotName: staging
                    package: $(Pipeline.Workspace)/app/app.zip
                - script: curl --fail --retry 5 --retry-delay 10 $(stagingUrl)/healthz
                  displayName: Smoke test the staging slot

  - stage: Production
    dependsOn: Staging
    jobs:
      - deployment: swap_production
        environment: track-prod
        strategy:
          runOnce:
            deploy:
              steps:
                - task: AzureAppServiceManage@0
                  inputs:
                    azureSubscription: sc-track-prod
                    Action: Swap Slots
                    WebAppName: $(appName)
                    ResourceGroupName: $(resourceGroup)
                    SourceSlot: staging
```

*Build once, deploy to the staging slot, smoke test, wait for approval, then swap.*

- **deployment jobs:** record every release against an environment, so you can see which commit is live and who approved it.
- **sc-track-prod:** a service connection using workload identity federation, so no client secret is stored in the pipeline.
- **curl --fail:** makes the step fail on an HTTP error, which stops the pipeline before production.

---

## 5. Deploy With Confidence: Health Checks and Fast Rollback

The health check path tells App Service which URL proves an instance is healthy. Instances that keep failing it are taken out of the load balancer rotation. The `/healthz` endpoint checks the database connection, not just that the process is alive.

When an alert fires after a release, the first move is not debugging. It is putting the old version back. Because the previous version is still sitting in the staging slot after a swap, rollback is one command.

```bash
az webapp deployment slot swap -g rg-track-prod -n app-track-api \
  --slot staging --target-slot production
```

*Swap again to restore the previous version. Debug afterwards, with users safe.*

> **Note**
> 
> Slot settings that must not travel with a swap, such as a staging database connection, should be marked as deployment slot settings. Otherwise a swap can point production at the staging database.

For riskier changes, the team hides new code behind feature flags in Azure App Configuration, so a feature can be turned off without any deployment at all.

---

## 6. Observe, Respond and Learn

The Diwali outage lasted 50 minutes before anyone noticed. Samar connected the app to Application Insights and created an alert that pages the on call engineer on server errors.

```bash
az monitor action-group create -g rg-track-prod -n ag-track-oncall \
  --short-name trackoncall \
  --action email oncall oncall@trackship.example

APP_ID=$(az webapp show -g rg-track-prod -n app-track-api --query id -o tsv)
AG_ID=$(az monitor action-group show -g rg-track-prod -n ag-track-oncall --query id -o tsv)

az monitor metrics alert create -g rg-track-prod -n alert-track-5xx \
  --scopes "$APP_ID" \
  --condition "total Http5xx > 50" \
  --window-size 5m --evaluation-frequency 1m \
  --severity 1 \
  --action "$AG_ID" \
  --description "More than 50 server errors in 5 minutes"
```

*An action group for the on call engineer, then a metric alert on HTTP 5xx errors checked every minute.*

During an incident, the team runs this KQL query in the Application Insights Logs blade to see failure rate and latency in 5 minute buckets.

```plaintext
requests
| where timestamp > ago(30m)
| summarize total = count(), failed = countif(success == false), p95 = percentile(duration, 95) by bin(timestamp, 5m)
| order by timestamp asc
```

*KQL query for Application Insights. Duration is in milliseconds.*

```plaintext
timestamp             total   failed   p95
2026-11-14 18:30:00   9120    14       212
2026-11-14 18:35:00   9348    11       198
2026-11-14 18:40:00   9201    1876     1840
2026-11-14 18:45:00   9410    2204     2310
```

*Example result during a bad release; your numbers will differ. Failures jump at 18:40, right after a swap.*

![Incident learning loop in two rows. Top row: alert fires when 5xx errors cross the threshold, highlighted in yellow. Then the runbook, swap back and check logs. Then the postmortem, blameless with a timeline. Bottom row: a backlog item to fix the root cause, highlighted in yellow. Then a pipeline or code guardrail is added, in black.](../images/azure-operational-excellence/1796033884715-373051846.png)

*Every incident should leave the system a little harder to break.*

> 💡 **Blameless does not mean careless**
> 
> A blameless postmortem asks what in the process allowed the mistake, not who made it. The output is concrete work: a new test, a policy, a pipeline check. If an action item never ships, the same incident will come back with a different person on call.

---

## 7. Samar's Releases, Done Properly

1. **Month 1:** imported the App Service and slot into Terraform, and set up the nightly drift check.
2. **Month 1:** added a `/healthz` endpoint that checks the database, and set it as the health check path.
3. **Month 2:** built the YAML pipeline with staging slot, smoke test, approval and swap.
4. **Month 2:** added the 5xx alert, an on call rotation and a one page rollback runbook.
5. **Month 3:** removed Contributor access in the portal for most engineers, so changes go through Git.
6. **Every incident:** a blameless postmortem within 48 hours, with action items tracked in Azure Boards.

Three months later the team released 31 times, on weekdays, during working hours. Downtime per release went from 45 minutes to zero. One bad release did reach production; the alert fired in 3 minutes and the swap back took 2. Customers never noticed. The Friday night zip upload was retired.

---

## 8. Common Myths

**✅ Pros**

- Reality: small, frequent releases through a pipeline are safer than big, rare ones.
- Reality: tools help, but shared ownership and blameless reviews matter as much.
- Reality: alert on what users feel, like errors and latency, not every CPU spike.
- Reality: a portal change that is not in code will be undone or forgotten.

**❌ Cons**

- Myth: releasing less often means fewer outages.
- Myth: buying a DevOps tool gives you operational excellence.
- Myth: more alerts always mean better monitoring.
- Myth: a quick portal fix in production is fine if it works.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding the app for each environment | Production runs code that was never tested | Build one artifact and promote it |
| Hotfixing settings in the portal | Drift, and the next deploy overwrites or breaks it | Change Terraform and run the pipeline |
| Health check that only returns 200 | Broken database access still looks healthy | Check real dependencies in /healthz |
| Not marking slot specific settings | A swap points production at staging resources | Use deployment slot settings for environment values |
| Postmortems that blame a person | People hide mistakes and nothing improves | Focus on process and ship the action items |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does Operational Excellence cover? | IaC, safe deployment, observability, automation and learning from incidents |
| How do you get zero downtime on App Service? | Staging slot, warm up, health check, swap, swap back to roll back |
| How do you detect drift? | Scheduled terraform plan with -detailed-exitcode, exit code 2 means drift |
| What makes a good alert? | Tied to user impact, actionable, routed to on call with a runbook |
| A release broke production. What do you do first? | Roll back first, then investigate, then a blameless postmortem |

#### A weak answer and a strong one

> Operational excellence means we use CI/CD and monitoring tools so that operations run smoothly.

> For me it is making change safe and boring. Infrastructure lives in Terraform with a nightly drift check. Every release builds one artifact, deploys to a staging slot, passes a health check, waits for approval and swaps, so rollback is a single swap. We alert on 5xx and latency, and every incident gets a blameless postmortem with tracked fixes. That took our team from 45 minutes of downtime per release to none.

The strong answer describes a real flow, explains why each piece exists and ends with a result.

---

## 11. Try This Today

All of this works on a free Azure account and a free Azure DevOps organisation in about an hour.

- **Create an app with a slot:** slots need the Standard tier or higher, so create an S1 plan, add a staging slot, and delete everything when you finish to keep the cost to a few rupees.
- **Deploy and swap:** deploy a hello world app to staging, then run the swap command above and watch production change.
- **Roll back:** run the swap again and confirm the old version is back.
- **Add an alert:** create an action group with your email and a 5xx metric alert, then hit a URL that returns an error a few times.
- **Clean up:** delete the resource group so nothing keeps billing.

---

## 12. Key Takeaways

- Operational Excellence is about how a team builds, releases and runs a workload, not just whether it stays up.
- Keep infrastructure and settings in code, and run a scheduled drift check.
- Build one artifact, deploy to a staging slot, check health, approve and swap.
- Rollback should be one fast command; investigate after users are safe.
- Alert on user impact, follow a runbook and turn every postmortem into shipped fixes.
- Next up is **Performance Efficiency**, which covers how to make Azure workloads scale and stay fast as load grows.
