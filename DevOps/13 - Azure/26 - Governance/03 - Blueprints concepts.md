# Blueprints concepts

*Azure › Governance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-blueprints-concepts

Harsh was the only platform engineer at a lending company in Pune that was growing fast. In one quarter, 14 new product teams asked for their own Azure subscriptions. Each new subscription needed the same baseline: four resource groups, nine role assignments for Entra ID groups, six Azure Policy assignments and a Log Analytics workspace for diagnostics. Harsh did it by hand in the portal, and each one took about six hours of careful clicking.

Two months later an internal audit picked three subscriptions at random. In two of them the monitoring resource group had been deleted by a developer cleaning up "unused" things, and one had an extra Owner assignment nobody could explain. The auditor wrote one line in the report: the baseline is not enforced and not repeatable. A senior architect told Harsh, "This is exactly what Azure Blueprints is for." Harsh opened the Microsoft docs and the first thing on the page was a deprecation notice.

![Map of this topic. A black header node, Blueprints concepts, points to six parts. Artifact types, the four building blocks. Define, publish, assign, versioned releases. Resource locking with deny assignments. Retired in 2026 and its replacement. Harsh's rollout across 14 subscriptions. And interview questions, what they really ask.](../images/azure-blueprints-concepts/1796033843532-538926622.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Azure Blueprints Was

> 💡 **In one line**
> 
> Azure Blueprints was a service that packaged resource groups, ARM templates, policy assignments and role assignments into one versioned definition, so a platform team could stamp the same governed baseline onto many subscriptions and keep a live link between the definition and every place it was used.

Instead of a runbook that says "create these groups, assign these roles, apply these policies", you write the baseline once as a **blueprint definition**, publish a version and **assign** it to subscriptions. Azure then remembers which subscription got which version.

Two facts matter before you learn the rest. Blueprints stayed in preview for its whole life and never became generally available. And Microsoft announced its deprecation for 11 July 2026, pointing customers to **Template Specs** and **Deployment Stacks**. So why learn it at all? Because the concepts are still asked in interviews, older enterprise tenants still have blueprint definitions to migrate, and the replacement tools copy its ideas almost one to one.

> Learn Blueprints for the ideas, then build with the tools that replaced it.

---

## 2. The Four Artifact Types

A blueprint definition is a container. What goes inside it are called **artifacts**, and there were exactly four kinds.

| Artifact | What it creates | Example in Harsh's baseline |
|---|---|---|
| Resource group | A placeholder group whose name and region are set at assignment | rg-network, rg-monitoring, rg-app, rg-data |
| ARM template | Any resources, at subscription or resource group level | A Log Analytics workspace in rg-monitoring |
| Policy assignment | A policy or initiative assigned with parameters | Allowed locations: Central India and South India |
| Role assignment | An Azure RBAC role for a user, group or identity | Reader for the auditors group on the subscription |

Artifacts could take values from **blueprint parameters**, which were filled in at assignment time. That let one definition serve many teams: the cost centre tag, the team's Entra ID group and the resource group names changed per subscription, while the rules stayed the same.

Deployment order was handled by **sequencing**. By default subscription level role assignments went first, then subscription level policy assignments, then subscription level templates, then each resource group with its own child artifacts. When a template needed something that came later, you added a `dependsOn` list to the artifact.

---

## 3. The Lifecycle: Define, Publish, Assign

Blueprints treated a baseline like software. You edit a draft, release a numbered version and deploy that version.

![Lifecycle of an Azure blueprint from top to bottom. A draft definition is saved at a management group. It is published as version 1.2, which is frozen for good and highlighted in yellow. An assignment targets one subscription and uses a managed identity. The artifacts are deployed in order: roles, policies, templates and resource groups. Finally the locks are applied, a deny assignment that protects the resources, shown as the black outcome node.](../images/azure-blueprints-concepts/1796033844293-95548642.png)

*A published version never changes. To change the baseline you publish a new version and update assignments.*

- **Definition location:** a management group or a subscription. A definition saved at a management group could be assigned to any subscription below it, which is why platform teams saved them high in the tree.
- **Publishing:** freezes the draft with a version string such as 1.2. Published versions cannot be edited.
- **Assignment:** applies one published version to a subscription. The service deployed with a managed identity that was given Owner on that subscription.
- **Upgrade:** update the assignment to point at a newer version. The old assignment record shows exactly which version each subscription runs.

This live link was the real difference from a plain ARM template deployment. A template deployment finishes and forgets. A blueprint assignment kept saying "this subscription follows version 1.2 of corp-baseline".

#### What a definition looked like

Definitions and artifacts were JSON sent to the `Microsoft.Blueprint` REST API. Here is a trimmed definition and one policy artifact from a baseline like Harsh's.

```json
{
  "properties": {
    "description": "Baseline for every product team subscription",
    "targetScope": "subscription",
    "parameters": {
      "costCenter": {
        "type": "string",
        "metadata": { "displayName": "Cost centre tag value" }
      }
    },
    "resourceGroups": {
      "monitoringRG": {
        "metadata": { "displayName": "Monitoring resource group" },
        "location": "centralindia"
      }
    }
  }
}
```

*The definition declares parameters and resource group placeholders. Names are filled in at assignment.*

```json
{
  "kind": "policyAssignment",
  "properties": {
    "displayName": "Allowed locations: India",
    "policyDefinitionId": "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c",
    "parameters": {
      "listOfAllowedLocations": { "value": ["centralindia", "southindia"] }
    }
  }
}
```

*A policy artifact. The GUID is the built in Allowed locations policy.*

---

## 4. Resource Locking

Blueprints could protect what it deployed, even from subscription Owners. You chose a locking mode on the assignment.

| Locking mode | API value | What people can still do | Closest replacement today |
|---|---|---|---|
| Don't Lock | None | Anything their RBAC role allows | Deny settings mode none |
| Do Not Delete | AllResourcesDoNotDelete | Change resources, but not delete them | Deny settings mode denyDelete |
| Read Only | AllResourcesReadOnly | Read only, no changes or deletes | Deny settings mode denyWriteAndDelete |

Under the hood these locks were **deny assignments** in Azure RBAC, not the resource locks from the earlier topic. A resource lock can be removed by anyone with the right permission. A blueprint deny assignment could only be lifted by changing the assignment's locking mode or removing the assignment. The assignment also took a short list of `excludedPrincipals`, usually the pipeline identity, so automation could still make changes.

> **Note**
> 
> Deny assignments win over role assignments. If a deny assignment blocks delete, being Owner on the subscription does not help. This is exactly what stops a developer from removing the monitoring group.

---

## 5. Why It Was Retired and What Replaced It

Blueprints mixed two jobs: describing infrastructure and governing it after deployment. Microsoft split those jobs into tools that already had wide adoption and full support.

| Blueprints idea | Replacement | Why it is better |
|---|---|---|
| Blueprint definition | ARM or Bicep template | Normal infrastructure as code, reviewed in Git |
| Published version | Template spec version | Versioned, shared with RBAC, stored in Azure |
| Assignment | Deployment stack | Tracks every managed resource and supports updates |
| Locking modes | Stack deny settings | Same deny assignment idea, with excluded principals |
| Policy artifacts | Azure Policy assignments | Policy assigned at management groups covers every subscription |

![The modern replacement flow. Top row from left to right: an ARM or Bicep template with resource groups, policy and roles, then a template spec version 1.0 stored and versioned inside Azure, then a deployment stack, one per subscription. The stack leads to two settings in the second row: deny settings such as denyDelete, like the old locks, and action on unmanage, which detaches or deletes leftover resources. Both settings lead to the final black node, a governed subscription with the same baseline every time.](../images/azure-blueprints-concepts/1796033845404-544144642.png)

*Template specs replace published versions. Deployment stacks replace assignments and locks.*

A **deployment stack** is an Azure resource that owns a set of managed resources. When you update the stack with a new template, it knows which resources disappeared from the template, and the `--action-on-unmanage` flag decides whether to detach or delete them. Its deny settings create deny assignments, just like blueprint locks did.

---

## 6. Harsh's Rollout, the Modern Way

Harsh kept the blueprint thinking and used today's tools. First, the baseline became one subscription scope ARM template, stored in Git and reviewed by pull request.

```json
{
  "$schema": "https://schema.management.azure.com/schemas/2018-05-01/subscriptionDeploymentTemplate.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "costCenter": { "type": "string" },
    "auditorsGroupId": { "type": "string" }
  },
  "resources": [
    {
      "type": "Microsoft.Resources/resourceGroups",
      "apiVersion": "2024-03-01",
      "name": "rg-monitoring",
      "location": "centralindia",
      "tags": { "costCenter": "[parameters('costCenter')]" }
    },
    {
      "type": "Microsoft.Authorization/policyAssignments",
      "apiVersion": "2024-04-01",
      "name": "allowed-locations-india",
      "properties": {
        "displayName": "Allowed locations: India",
        "policyDefinitionId": "[tenantResourceId('Microsoft.Authorization/policyDefinitions', 'e56962a6-4747-49cd-b67b-bf8b01975c4c')]",
        "parameters": {
          "listOfAllowedLocations": { "value": ["centralindia", "southindia"] }
        }
      }
    },
    {
      "type": "Microsoft.Authorization/roleAssignments",
      "apiVersion": "2022-04-01",
      "name": "[guid(subscription().id, parameters('auditorsGroupId'), 'reader')]",
      "properties": {
        "roleDefinitionId": "[subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'acdd72a7-3385-48ef-bd42-f606fba81ae7')]",
        "principalId": "[parameters('auditorsGroupId')]",
        "principalType": "Group"
      }
    }
  ]
}
```

*sub-baseline.json: a resource group, a policy assignment and a Reader role assignment, the same artifact types a blueprint held.*

Then the template was published as a versioned template spec and applied to each subscription as a deployment stack.

```bash
az ts create --name ts-sub-baseline --version 1.0 \
  --resource-group rg-platform-specs --location centralindia \
  --template-file sub-baseline.json

SPEC_ID=$(az ts show --name ts-sub-baseline --version 1.0 \
  --resource-group rg-platform-specs --query id -o tsv)

az stack sub create --name stack-sub-baseline \
  --location centralindia \
  --template-spec "$SPEC_ID" \
  --parameters costCenter=CC-4102 auditorsGroupId="$AUDITORS_GROUP_ID" \
  --deny-settings-mode denyDelete \
  --deny-settings-excluded-principals "$PIPELINE_SP_OBJECT_ID" \
  --action-on-unmanage detachAll
```

*Publish version 1.0, read its resource ID, then create a stack on the current subscription with delete protection.*

- **az ts create:** stores the template as a template spec version. Teams with Reader on it can deploy it but not change it.
- **--deny-settings-mode denyDelete:** creates a deny assignment so nobody can delete the managed resources, the Do Not Delete lock reborn.
- **--deny-settings-excluded-principals:** lets the pipeline identity keep full control, like excludedPrincipals in Blueprints.
- **--action-on-unmanage detachAll:** if a resource is later removed from the template, keep it in Azure but stop managing it. `deleteResources` and `deleteAll` delete instead.

A week later a developer tried the same "cleanup" again. The output below is from an Azure CLI session; IDs are shortened and yours will differ.

```bash
az group delete --name rg-monitoring --yes
```

```plaintext
(DenyAssignmentAuthorizationFailed) The client 'dev@example.com' with object id '5c1e...' has permission to perform action 'Microsoft.Resources/subscriptions/resourceGroups/delete' on scope '/subscriptions/8f2a.../resourcegroups/rg-monitoring'; however, the access is denied because of the deny assignment with name 'Deny assignment ...' and Id '9d47...' at scope '/subscriptions/8f2a...'.
Code: DenyAssignmentAuthorizationFailed
```

Harsh's full rollout, done once and then repeated per team:

1. **Write the baseline** as one subscription scope template and review it in Git.
2. **Publish** it with `az ts create` as version 1.0.
3. **Assign guardrails high**: tenant wide policies go on the management group, not into every stack.
4. **Create a stack** per subscription from the pipeline with denyDelete and the pipeline excluded.
5. **Upgrade** by publishing 1.1 and running `az stack sub create` again with the new spec ID.
6. **Report** with `az stack sub list` to show the auditor which version every subscription runs.

```plaintext
Name                Location      State      Deny
------------------  ------------  ---------  ----------
stack-sub-baseline  centralindia  succeeded  denyDelete
```

> 💡 **What changed**
> 
> The six hour manual setup became a 12 minute pipeline run, and the audit finding was closed with evidence: every subscription runs the same spec version, and deletes of baseline resources are blocked for everyone except the pipeline.

---

## 7. Common Myths

**✅ Pros**

- Reality: Blueprints was deprecated in 2026; new work uses template specs and deployment stacks.
- Reality: blueprint locks were deny assignments, which even subscription Owners could not override.
- Reality: policies were only one of four artifact types; Blueprints packaged them with templates and roles.
- Reality: the define, version and assign pattern is still how good platform teams work.

**❌ Cons**

- Myth: Blueprints is the recommended way to govern new Azure subscriptions.
- Myth: blueprint locks were normal resource locks that any Owner could delete.
- Myth: Blueprints and Azure Policy were the same thing.
- Myth: since it is retired, nothing about it is worth learning.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting a new design on Blueprints | You build on a deprecated service | Use template specs, deployment stacks and Azure Policy |
| Locking with no excluded principal | Even your pipeline cannot update protected resources | Exclude the pipeline identity in deny settings |
| Putting every policy inside each stack | Hundreds of duplicate assignments to maintain | Assign shared policies once at a management group |
| Editing deployed resources by hand | Drift from the published version | Change the template, publish a new version, redeploy |
| Using deleteAll on unmanage without thinking | Removing a line from the template deletes real data | Default to detachAll until the team is confident |

---

## 9. Interview Questions on This Topic

Governance rounds for Azure roles still ask about Blueprints, mostly to see if you know what replaced it.

| Question | What a strong answer includes |
|---|---|
| What was Azure Blueprints? | A versioned package of resource groups, ARM templates, policy and role assignments, assigned to subscriptions |
| How is it different from an ARM template? | The assignment keeps a live link to the definition version; a template deployment does not |
| How did blueprint locks work? | Deny assignments with three modes, lifted only through the assignment, with excluded principals |
| What replaces Blueprints now? | Template specs for versions, deployment stacks for assignment and deny settings, Azure Policy for rules |
| How would you migrate an old blueprint? | Export the artifacts, rebuild them as one template, publish a spec, create stacks, then remove old assignments |

#### A weak answer and a strong one

> Blueprints is an Azure service for compliance where you add policies and assign them.

> Blueprints packaged resource groups, ARM templates, policy and role assignments into a versioned definition, assigned to subscriptions with locks enforced as deny assignments. It stayed in preview and was deprecated in July 2026. Today I do the same with a template spec for versioning and a deployment stack with denyDelete per subscription, and I assign shared policies at the management group. That is how I cut our subscription setup from six hours to twelve minutes.

The strong answer names the artifact types, explains locking, knows the current status and shows the candidate has done the replacement in practice.

---

## 10. Try This Today

You can practise the replacement pattern on a free Azure account in about 30 minutes. Template specs and deployment stacks have no charge of their own.

- **Prepare:** open Azure Cloud Shell and create a resource group called `rg-platform-specs` in Central India.
- **Build:** save the `sub-baseline.json` template above, using your own Entra ID group object ID for auditors.
- **Publish and stack:** run `az ts create`, then `az stack sub create` with `--deny-settings-mode denyDelete`.
- **Test the lock:** try `az group delete --name rg-monitoring` and read the deny assignment error.
- **Clean up:** run `az stack sub delete --name stack-sub-baseline --action-on-unmanage deleteAll --yes`.

---

## 11. Key Takeaways

- Azure Blueprints packaged resource groups, ARM templates, policy assignments and role assignments into one versioned definition.
- Definitions were drafted, published as frozen versions and assigned to subscriptions, keeping a live link for audit.
- Blueprint locks were deny assignments with Don't Lock, Do Not Delete and Read Only modes.
- Blueprints stayed in preview and was deprecated in July 2026; template specs and deployment stacks replace it.
- Assign shared policies at management groups and keep per subscription baselines in deployment stacks.
- Next up is **Compliance**, which shows how Azure Policy and Defender for Cloud measure whether those guardrails actually hold.
