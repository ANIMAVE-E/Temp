# Enterprise-Scale Architecture

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-enterprise-scale-architecture

Charvi was the cloud architect at a retail group in Mumbai with three business units: stores, e commerce and a consumer finance arm. The group had a first landing zone, but it had been built for 15 subscriptions and six teams. Eighteen months later there were 140 subscriptions, 42 application teams and a platform team of six people drowning in 160 open tickets.

The worst queue was private endpoints. Every time a team created one for a storage account or Key Vault, someone on the platform team had to add a DNS record by hand in the central private DNS zone. Each request waited about two days, and twice a missing record had broken a production release at night. Charvi's leadership wanted the platform to support 300 subscriptions by next year without hiring 20 more people. The landing zone had to become enterprise-scale, not just bigger.

![Map of this topic. A black header node, Enterprise-Scale Architecture, points to six parts. What it means, landing zones at scale. DeployIfNotExists, policy that fixes things. Five design principles, the rules behind it. Platform as code, plan, review and apply. Connectivity at scale, hub, Virtual WAN and DNS. And interview questions, what they really ask.](../images/azure-enterprise-scale-architecture/1796033801283-945316953.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Enterprise-Scale Architecture Means

> 💡 **In one line**
> 
> Enterprise-scale architecture is the Microsoft reference design for Azure landing zones that lets one small platform team govern hundreds or thousands of subscriptions, by putting identity, networking, logging and policy in a shared platform and automating everything else.

"Enterprise-Scale" was the original name of the Azure landing zone reference implementation, and you will still see it in the `Azure/Enterprise-Scale` repository on GitHub. Today Microsoft calls the whole design the Azure landing zone architecture. The ideas are the same: a management group tree, platform subscriptions, application landing zones, and policy that does the repetitive work.

The difference from a small landing zone is not the number of boxes in the diagram. It is that the platform team stops doing tasks by hand. At 15 subscriptions you can add DNS records manually. At 300 you cannot, so every repeated task becomes policy or a pipeline.

---

## 2. The Five Design Principles

The reference architecture rests on five design principles from the Cloud Adoption Framework. They explain why it looks the way it does.

| Principle | What it means | What Charvi changed |
|---|---|---|
| Subscription democratization | Subscriptions are units of management and scale, given to teams freely | One subscription per app and environment, via vending |
| Policy-driven governance | Azure Policy provides guardrails and deploys required settings | DeployIfNotExists for DNS, diagnostics and Defender |
| Single control and management plane | Use Azure native tools, no separate custom portal | Teams use the portal, CLI and Terraform directly |
| Application-centric service model | Design around applications, not around servers | Landing zones named and owned per application |
| Align with Azure-native design and roadmaps | Prefer platform features as they evolve | Azure Monitor Agent, Azure Firewall, AVM modules |

> Give teams freedom inside the subscription, and let policy hold the edges.

---

## 3. The Reference Architecture

![Enterprise-scale reference architecture from top to bottom. A black node, the Microsoft Entra tenant, one identity plane, leads to management groups where policy and RBAC are inherited, highlighted yellow. Management groups contain three platform subscriptions: Management with central Log Analytics, Connectivity with the hub, firewall and private DNS, and Identity with domain services. Connectivity leads to the application landing zones, one subscription per app, highlighted yellow, and a dotted arrow labelled logs goes from Management to them. These lead to the black outcome: hundreds of teams with the same rules everywhere.](../images/azure-enterprise-scale-architecture/1796033802761-200960395.png)

*Shared services live in three platform subscriptions. Every application landing zone connects to them and inherits the same rules.*

Clear ownership is what makes this work with a small platform team:

| Area | Platform team owns | Application team owns |
|---|---|---|
| Management groups and policy | The tree, all assignments, exemptions process | Requesting exemptions with a reason |
| Networking | Hub, firewall rules, private DNS zones, IP plan | Subnets and NSGs inside their spoke |
| Logging | Central workspace, retention, data collection rules | App level logs and dashboards |
| Subscriptions | Vending pipeline and budgets | Everything deployed inside them |

---

## 4. Connectivity at Scale

The reference offers two network topologies for the Connectivity subscription. Both put shared inspection and on premises connectivity in one place.

|  | Hub and spoke | Azure Virtual WAN |
|---|---|---|
| What you build | Your own hub VNet with Azure Firewall and gateways | Microsoft managed virtual hubs |
| Routing | User defined routes you maintain | Managed routing between hubs and spokes |
| Best for | One or two regions, full control | Many regions, many branches, SD WAN |
| Spoke to spoke traffic | Through the hub firewall via UDRs | Through the virtual hub, optionally secured |

Private DNS is where scale usually hurts first. Private endpoints need records in zones such as `privatelink.blob.core.windows.net` and `privatelink.vaultcore.azure.net`. In enterprise-scale design, these zones live once in the Connectivity subscription and are linked to the hub VNet. Spokes never create their own copies, otherwise names resolve differently in different networks.

> **Note**
> 
> If one team creates its own privatelink zone in a spoke, resources in that spoke can stop resolving private endpoints that live in other spokes. A Deny policy on creating privatelink zones outside Connectivity prevents this.

---

## 5. Policy That Fixes Things: DeployIfNotExists

A Deny policy stops bad changes. A **DeployIfNotExists** (DINE) policy goes further: when a resource is created without a required companion setting, Azure Policy deploys it using a managed identity. That is how Charvi removed the DNS queue.

![DeployIfNotExists flow in two rows. Top row: a team deploys a private endpoint, then the policy evaluates whether the DNS record is missing, highlighted yellow, then a managed identity runs the deployment. Second row: a DNS zone group creates the record in the central zone, ending at compliant, shown in black, where the name resolves privately.](../images/azure-enterprise-scale-architecture/1796033804184-454165781.png)

*The team only creates the private endpoint. Policy adds the DNS zone group that writes the record in the central zone.*

A DINE assignment needs an identity with rights to deploy the fix. The policy ID below comes from the landing zone policy library your team deployed; it is set in a variable to keep the command readable.

```bash
MG_SCOPE="/providers/Microsoft.Management/managementGroups/mg-landingzones"
DNS_ZONE_RG="/subscriptions/${CONNECTIVITY_SUB}/resourceGroups/rg-private-dns"

az policy assignment create \
  --name deploy-pe-dns-blob \
  --display-name "Private endpoint DNS for Blob" \
  --policy "$PE_DNS_POLICY_ID" \
  --scope "$MG_SCOPE" \
  --mi-system-assigned --location centralindia \
  --role "Private DNS Zone Contributor" \
  --identity-scope "$DNS_ZONE_RG" \
  --params @pe-dns-blob.params.json
```

*Assign the policy at Landing Zones with a system assigned identity that may write only to the central DNS resource group.*

```json
{
  "privateDnsZoneId": {
    "value": "/subscriptions/1b2c3d4e-0000-4a5b-8c9d-123456789abc/resourceGroups/rg-private-dns/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net"
  }
}
```

*pe-dns-blob.params.json: the central zone the policy should use. Your subscription ID will differ.*

New resources are fixed automatically. Existing ones need a remediation task, which runs the same deployment for everything already non compliant.

```bash
az policy remediation create \
  --name remediate-pe-dns-blob \
  --management-group mg-landingzones \
  --policy-assignment "${MG_SCOPE}/providers/Microsoft.Authorization/policyAssignments/deploy-pe-dns-blob"

az policy remediation show \
  --name remediate-pe-dns-blob \
  --management-group mg-landingzones \
  --query deploymentStatus
```

*Create a remediation task for existing private endpoints, then check how it went.*

When Charvi ran it across all landing zones, the status showed every missing record fixed; your counts will differ.

```plaintext
{
  "failedDeployments": 0,
  "successfulDeployments": 214,
  "totalDeployments": 214
}
```

---

## 6. Platform as Code

At enterprise scale the platform itself changes every week: new policies, firewall rules, DNS zones. Every change goes through Git, a plan, a review and an approved apply. A typical GitHub Actions pipeline for the Terraform platform repository looks like this:

```yaml
name: platform
on:
  pull_request:
    paths: ["platform/**"]
  push:
    branches: [main]
    paths: ["platform/**"]
permissions:
  id-token: write
  contents: read
env:
  ARM_USE_OIDC: "true"
  ARM_CLIENT_ID: ${{ secrets.AZURE_CLIENT_ID }}
  ARM_TENANT_ID: ${{ secrets.AZURE_TENANT_ID }}
  ARM_SUBSCRIPTION_ID: ${{ secrets.AZURE_MGMT_SUBSCRIPTION_ID }}
jobs:
  plan:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: platform
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init -input=false
      - run: terraform plan -input=false -out=tfplan
      - uses: actions/upload-artifact@v4
        with:
          name: tfplan
          path: platform/tfplan
  apply:
    if: github.ref == 'refs/heads/main'
    needs: plan
    runs-on: ubuntu-latest
    environment: platform-prod
    defaults:
      run:
        working-directory: platform
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init -input=false
      - uses: actions/download-artifact@v4
        with:
          name: tfplan
          path: platform
      - run: terraform apply -input=false tfplan
```

*Plan on every pull request, apply only from main after a reviewer approves the platform-prod environment.*

- **ARM_USE_OIDC:** the azurerm provider signs in with a federated credential, so no client secret is stored anywhere.
- **environment: platform-prod:** a protected environment, so a second platform engineer must approve before the apply runs.
- **upload and download artifact:** the exact plan that was reviewed is the one that gets applied.

---

## 7. Charvi's Platform, Replayed Properly

1. **Split the big subscription:** one subscription per application and environment through vending, 140 grew to 210 without extra effort.
2. **Centralise DNS:** all privatelink zones in Connectivity, with a Deny policy on zones anywhere else.
3. **Add DINE policies:** DNS records for private endpoints, diagnostics to the central workspace, Defender plans on every subscription.
4. **Remediate the backlog:** remediation tasks fixed 214 existing private endpoints in one afternoon.
5. **Move the platform to code:** every change as a pull request with plan, review and approved apply.
6. **Publish ownership:** a one page table of what the platform team and app teams each own.

> 💡 **What changed**
> 
> Three months later the ticket queue was down from 160 to 11. Private endpoint DNS needed no ticket at all, and no release has broken on a missing record since. The same six people now support 42 teams, because the platform does the repeated work.

---

## 8. Common Myths

**✅ Pros**

- Reality: the same design scales down; start with a few subscriptions and grow into it.
- Reality: DINE policies remove tickets, so teams move faster.
- Reality: many subscriptions are normal; they are units of scale and isolation.
- Reality: it is a reference to adapt, not a product you must copy exactly.

**❌ Cons**

- Myth: enterprise-scale is only for companies with thousands of subscriptions.
- Myth: more policy always means slower developers.
- Myth: fewer subscriptions are always easier to manage.
- Myth: you must deploy every part of the reference exactly as published.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Private DNS zones in every spoke | Private endpoints resolve differently by network | One set of privatelink zones in Connectivity |
| DINE identity with Owner on the tenant | A policy bug can change anything anywhere | Narrow role on the narrowest scope that works |
| Forgetting remediation tasks | Only new resources become compliant | Run remediation after every new DINE assignment |
| Platform changes made by hand | Drift and surprise outages | Plan, review and apply from a pipeline |
| Huge shared subscriptions | Limits, noisy RBAC and unclear costs | Subscription per app and environment via vending |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is enterprise-scale architecture? | Original name of the ALZ reference, platform plus landing zones, built to scale with automation |
| Name its design principles. | Subscription democratization, policy-driven governance, single control plane, application-centric, Azure native |
| What is a DeployIfNotExists policy? | Deploys a missing setting with a managed identity; remediation tasks for existing resources |
| Hub and spoke or Virtual WAN? | Control and few regions versus managed routing for many regions and branches |
| Where do private DNS zones live and why? | Centrally in Connectivity, linked to the hub, so every spoke resolves the same way |

#### A weak answer and a strong one

> Enterprise-scale means a big Azure setup with many subscriptions and a hub network.

> Enterprise-scale is the reference design behind Azure landing zones. Platform subscriptions hold logging, connectivity and identity, and application landing zones sit under management groups. It scales because of policy-driven governance: for example, a DeployIfNotExists policy writes private endpoint DNS records into central zones, so the platform team does not handle tickets. In my last role that took our queue from 160 tickets to 11.

---

## 11. Try This Today

Practise the DINE pattern for free, because Azure Policy, management groups and tag changes have no charge.

- **Read the reference:** open the `Azure/Enterprise-Scale` repository on GitHub and find the management group and policy layout.
- **Assign a fixing policy:** in a test subscription, assign the built in policy *Add a tag to resource groups* with tag `costCentre`, a system assigned identity and the location Central India.
- **Create a resource group:** without the tag, then check that the tag appears after policy evaluation.
- **Remediate:** create a remediation task with `az policy remediation create` for older groups and read its `deploymentStatus`.

---

## 12. Key Takeaways

- Enterprise-scale is the reference design for Azure landing zones that lets a small team govern hundreds of subscriptions.
- Five design principles explain it, with subscription democratization and policy-driven governance at the centre.
- Private DNS zones, logging and connectivity live once in platform subscriptions.
- DeployIfNotExists policies plus remediation tasks replace repeated manual tickets.
- The platform itself is code, changed only through plan, review and approved apply.
- Next up is **Multi-Subscription Architecture**, which explains how to split workloads across subscriptions, and the limits and trade offs that drive those choices.
