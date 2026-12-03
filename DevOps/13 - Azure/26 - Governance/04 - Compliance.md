# Compliance

*Azure › Governance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-compliance

Samar ran DevOps for a health tech startup in Hyderabad that stored lab reports for about 2.4 lakh patients on Azure. The company had ISO 27001 certification, and a large hospital chain wanted to sign a contract worth ₹3.2 crore a year. Before signing, the hospital's security team sent a 180 question questionnaire and asked for proof, not answers: screenshots, reports and exports showing the cloud setup matched what the company claimed.

Samar opened Microsoft Defender for Cloud for the first time in months. The regulatory compliance view showed the Microsoft cloud security benchmark at 41%, with 312 unhealthy resources across six subscriptions. Storage accounts allowed public blob access, SQL servers had no auditing, and half the virtual machines sent no logs anywhere. The ISO surveillance audit was also three weeks away. Samar had 21 days to turn a red dashboard into evidence an auditor would accept.

![Map of this topic. A black header node, Compliance, points to six parts. What it means: proof, not promises. Shared responsibility between Microsoft and you. The Azure Policy engine with its effects and states. Defender for Cloud and its standards dashboard. Samar's audit, going from 41% to 88%. And interview questions, what they really ask.](../images/azure-compliance/1796034006027-394199203.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Compliance Means in Azure

> 💡 **In one line**
> 
> Compliance in Azure means continuously measuring your resources against a set of rules, such as a security benchmark or a standard like ISO 27001 or PCI DSS, fixing what fails, and keeping evidence that proves it to an auditor or customer.

The key word is **continuously**. An audit used to be a yearly event: collect screenshots, fill spreadsheets, pass, forget. In the cloud, a developer can create a public storage account at 4 PM on a Tuesday. So compliance becomes a running system: rules written as code, automatic checks, a dashboard and a record of every exception.

Two Azure services do most of the work. **Azure Policy** evaluates every resource against rules and records a compliance state. **Microsoft Defender for Cloud** groups those results by the controls of a standard, so you can say "we meet 88% of the benchmark, and here are the gaps".

> Auditors do not trust what you say. They trust what you can export.

---

## 2. Shared Responsibility: Microsoft's Part and Yours

Azure itself holds many certifications, including ISO 27001, SOC 1, 2 and 3, and PCI DSS for the platform. Microsoft publishes those audit reports on the **Service Trust Portal**. But those certificates cover Microsoft's datacentres and services, not how you configure them.

| Responsibility | IaaS (virtual machines) | PaaS (App Service, Azure SQL) | SaaS (Microsoft 365) |
|---|---|---|---|
| Physical datacentre, hosts, network | Microsoft | Microsoft | Microsoft |
| Operating system patching | You | Microsoft | Microsoft |
| Network rules, firewalls, private access | You | Mostly you | Microsoft |
| Identity, roles and access | You | You | You |
| Your data and its classification | You | You | You |

When the hospital asked "is your cloud ISO certified?", the honest answer had two parts. Azure's platform is certified, and Samar could download that report. Samar's own configuration had to be proven separately, and that is where Azure Policy comes in.

---

## 3. Azure Policy: the Compliance Engine

A policy definition is a JSON rule with an `if` condition and a `then` effect. Several definitions grouped together form an **initiative**, and regulatory standards are shipped as built in initiatives. You assign either at a management group, subscription or resource group.

| Effect | What it does | Typical use |
|---|---|---|
| Audit | Marks matching resources Non-compliant, blocks nothing | First rollout, to see the real gap |
| Deny | Blocks create or update requests that break the rule | After cleanup, to stop new violations |
| AuditIfNotExists | Flags a resource when a related resource is missing | VM without a monitoring extension |
| DeployIfNotExists | Deploys the missing related resource, using a managed identity | Turn on diagnostic settings automatically |
| Modify | Adds or changes properties or tags on the resource | Add a required tag, disable public access |
| Disabled | Turns the rule off without removing the assignment | Temporary switch off during testing |

Every evaluated resource gets a **compliance state**. The ones you will see most are Compliant, Non-compliant, Exempt, Conflicting, Not started and Unknown.

![How a compliance result is produced, from top to bottom. A trigger, which is a resource change, a new assignment or the 24 hour cycle. The policy engine, highlighted in yellow, checks rules against resource properties. A compliance state is recorded: Compliant, Non-compliant or Exempt. Defender for Cloud maps the results to the controls of a standard. Finally, report and fix, with evidence and remediation tasks, shown as the black outcome node.](../images/azure-compliance/1796034007225-446822759.png)

*Policy produces the raw results. Defender for Cloud turns them into a standard by standard view.*

Evaluation runs when a resource is created or changed, when a new assignment applies, and in a standard cycle every 24 hours. If you cannot wait, you can start an on demand scan.

#### A custom rule Samar wrote

```json
{
  "if": {
    "allOf": [
      { "field": "type", "equals": "Microsoft.Storage/storageAccounts" },
      { "field": "Microsoft.Storage/storageAccounts/allowBlobPublicAccess", "notEquals": false }
    ]
  },
  "then": { "effect": "[parameters('effect')]" }
}
```

*rule.json: flag any storage account where anonymous blob access is not switched off. The effect is a parameter so the same rule can move from Audit to Deny.*

```bash
az policy definition create \
  --name storage-no-public-blob \
  --display-name "Storage accounts must disable public blob access" \
  --mode Indexed \
  --rules rule.json \
  --params '{"effect":{"type":"String","allowedValues":["Audit","Deny","Disabled"],"defaultValue":"Audit"}}'
```

*Create the definition with Audit as the default effect.*

---

## 4. Measuring Compliance From the Command Line

The portal is fine for a look. For daily checks and evidence, Samar used the CLI and Azure Resource Graph, which reads policy results across all subscriptions in one query.

```bash
az graph query -q "policyresources
| where type == 'microsoft.policyinsights/policystates'
| where properties.complianceState == 'NonCompliant'
| summarize resources = dcount(tostring(properties.resourceId)) by policy = tostring(properties.policyDefinitionReferenceId)
| top 5 by resources" --query data -o table
```

*Top five failing rules by number of affected resources, across every subscription Samar can read.*

On Samar's tenant on day one the output looked like this; your rule names and counts will differ.

```plaintext
Policy                                      Resources
------------------------------------------  -----------
storageaccountsshouldrestrictnetworkaccess  64
sqlserverauditingshouldbeenabled            41
machinesshouldhavelogagentinstalled         38
keyvaultsshouldhavedeletionprotection       29
diagnosticlogsinkeyvaultshouldbeenabled     22
```

```bash
az policy state trigger-scan --resource-group rg-labreports-prod
az policy state summarize --resource-group rg-labreports-prod \
  --query "results.{noncompliantResources:nonCompliantResources, noncompliantPolicies:nonCompliantPolicies}" -o table
```

*After a fix, start an on demand scan and then summarise one resource group.*

---

## 5. Defender for Cloud and the Regulatory Compliance Dashboard

When Defender for Cloud is turned on for a subscription, the **Microsoft cloud security benchmark** is assigned by default. It is Microsoft's own set of controls, mapped to frameworks such as CIS, NIST SP 800-53 and PCI DSS. The **regulatory compliance** page shows each control, the assessments under it and the failing resources.

- **Add standards:** in Environment settings you can add built in standards such as ISO 27001 or PCI DSS v4. Beyond the default benchmark this needs a paid Defender plan, so check current pricing first.
- **Secure score:** a separate number for security posture. It is useful, but it is not the same as compliance with a standard.
- **Download report:** the dashboard can export a PDF summary or CSV of every assessment, which is exactly the evidence auditors ask for.
- **Manual controls:** some controls, such as staff training, cannot be checked by Azure. You attest them yourself and keep the proof.

> **Note**
> 
> A green dashboard does not mean you are certified. Certification comes from an external auditor. The dashboard gives both of you the same facts to work from.

---

## 6. Samar's 21 Days

![The compliance loop Samar followed. Top row from left to right: assign in Audit to see the real gap, then fix and remediate, with remediation tasks for old resources, highlighted in yellow, then exempt with a reason and an expiry date. The second row continues: switch to Deny to stop new violations, also yellow, then export evidence, reports for the auditor, as the black final node.](../images/azure-compliance/1796034008941-726246319.png)

*Audit first, clean up, then lock the door with Deny.*

1. **Assign in Audit** at the top management group so all six subscriptions report, without breaking any deployment.
2. **Fix by owner**: Samar exported the failing resources and gave each team its own list on day 2.
3. **Remediate old resources** with remediation tasks for DeployIfNotExists and Modify rules, such as diagnostic settings.
4. **Exempt honestly**: a legacy VM due for retirement got a Waiver exemption with an expiry date.
5. **Switch to Deny** for rules that are now clean, so new violations cannot appear.
6. **Export evidence** from the dashboard and keep it with the audit folder.

```bash
az policy remediation create \
  --name diag-keyvault-2611 \
  --policy-assignment "$ASSIGNMENT_ID" \
  --definition-reference-id diagnosticlogsinkeyvaultshouldbeenabled \
  --resource-discovery-mode ReEvaluateCompliance

az policy exemption create \
  --name legacy-vm-waiver \
  --policy-assignment "$ASSIGNMENT_ID" \
  --exemption-category Waiver \
  --expires-on 2027-03-31T00:00:00Z \
  --description "VM retires in March, risk accepted by CISO" \
  --scope "$LEGACY_VM_ID"
```

*A remediation task fixes existing resources. An exemption records an accepted risk with a reason and an end date.*

- **--resource-discovery-mode ReEvaluateCompliance:** re-checks resources before fixing them, instead of trusting the last scan result.
- **--exemption-category:** is Waiver for an accepted risk or Mitigated when another control covers it.
- **--expires-on:** makes the exception temporary, so it cannot quietly live forever.

> 💡 **What changed**
> 
> By day 19 the benchmark showed 88%. The remaining gaps each had an owner, a ticket or a dated exemption. Samar sent the hospital a PDF export, the Azure ISO report from the Service Trust Portal and the exemption list. The contract was signed, and the ISO audit closed with no major findings.

---

## 7. Common Myths

**✅ Pros**

- Reality: Azure's certificates cover the platform; your configuration is your job.
- Reality: Audit first, then Deny, avoids breaking every pipeline on day one.
- Reality: a dated, documented exemption is normal and auditors accept it.
- Reality: the dashboard gives evidence; an external auditor gives certification.

**❌ Cons**

- Myth: Azure is ISO certified, so my workload is automatically compliant.
- Myth: the safest start is Deny on every rule immediately.
- Myth: any exemption is a failure that auditors will reject.
- Myth: 100% on the dashboard means we are certified.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assigning Deny before measuring | Deployments fail across teams with no warning | Start in Audit, clean up, then switch to Deny |
| Assigning at each subscription | New subscriptions are missed entirely | Assign at a management group so everything inherits |
| Exemptions with no expiry | Temporary exceptions become permanent holes | Always set expires on and a clear description |
| Expecting results instantly | You think the fix failed and redo it | Trigger a scan and wait for evaluation to finish |
| Treating secure score as compliance | Gaps against the actual standard are missed | Track the standard on the regulatory compliance page |

---

## 9. Interview Questions on This Topic

Cloud security and platform roles ask these often, especially at banks, insurers and health tech companies.

| Question | What a strong answer includes |
|---|---|
| How do you enforce compliance in Azure? | Azure Policy initiatives at management groups, Audit then Deny, Defender for Cloud dashboard |
| Audit versus Deny? | Audit records Non-compliant and blocks nothing; Deny rejects the request at create or update |
| How do you fix existing resources? | Remediation tasks for DeployIfNotExists and Modify policies, using a managed identity |
| When is policy evaluated? | On resource change, on new assignment, every 24 hours, or with trigger-scan |
| What is shared responsibility? | Microsoft secures the platform; you secure configuration, identity and data |

#### A weak answer and a strong one

> We use Azure Policy to make sure everything is compliant.

> I assign regulatory initiatives at the top management group in Audit first, so every subscription reports without breaking deployments. I fix old resources with remediation tasks, record accepted risks as exemptions with expiry dates, then switch clean rules to Deny. Defender for Cloud maps the results to controls, and its export is our audit evidence. That process took us from 41% to 88% on the benchmark in three weeks.

The strong answer shows an order of operations, knows the tools by name and ends with a measured result.

---

## 10. Try This Today

This exercise costs nothing on a free Azure account and takes about 30 minutes.

- **Create:** the `storage-no-public-blob` definition above in Cloud Shell.
- **Assign:** it in Audit on a test resource group with `az policy assignment create`.
- **Break it:** create a storage account with `--allow-blob-public-access true`.
- **Measure:** run `az policy state trigger-scan`, then list Non-compliant resources.
- **Enforce:** reassign with effect Deny and watch a new public account get blocked. Delete the resource group when done.

---

## 11. Key Takeaways

- Compliance is continuous: rules as code, automatic checks and exported evidence.
- Microsoft certifies the platform; you prove your own configuration.
- Azure Policy produces compliance states; Defender for Cloud maps them to standards.
- Roll out in Audit, remediate, exempt with expiry, then switch to Deny.
- Assign at management groups so new subscriptions are covered automatically.
- Next up is **Regulatory Requirements**, which covers the laws and regulators Indian companies answer to and how to map them to Azure controls.
