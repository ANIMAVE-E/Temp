# Zero Trust Architecture

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-zero-trust-architecture

Advik was the lead cloud engineer at a health insurance technology company in Pune with about 1,800 employees and 400 virtual machines on Azure. The company had a VPN, a firewall and a strong password policy, and everyone felt safe. Then the board hired an outside red team for a two day exercise. They phished one contractor, got a password, and logged in to the VPN from a hotel in another country. Nobody was asked for a second factor.

From there it took the red team 3 hours and 10 minutes to reach the claims storage account holding 3.2 lakh scanned claim PDFs. The VPN dropped them into a flat network. A storage account key sat in an app setting that a developer group could read. Eleven people held permanent Owner rights on the production subscription, and one of them reused the same password everywhere. The final report had a single line in bold: *the network trusted anyone who was already inside*. Advik was asked to fix it in one quarter.

![Map of this topic. A black header node reads Zero Trust Architecture and points to six parts. Three principles: verify explicitly, least privilege and assume breach. Conditional Access, identity comes first. No standing access, using PIM and managed identities. No public paths, using private endpoints and Azure Policy. Assume breach, using sign in logs and Microsoft Sentinel. Interview questions, what they really ask.](../images/azure-zero-trust-architecture/1796033388093-142191511.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Zero Trust Actually Means

> 💡 **In one line**
> 
> Zero Trust is a security model where no user, device or network location is trusted by default, so every request is checked on identity, device health and context, gets only the access it needs, and is logged as if an attacker were already inside.

The old model was a castle with a moat: once past the VPN, you were trusted. Zero Trust removes the trusted inside. A request from the office Wi Fi gets the same checks as one from a cafe in Goa.

Microsoft describes Zero Trust with three principles, and every Azure control in this lesson maps to one of them.

- **Verify explicitly:** decide on every available signal: who the user is, which device, where from, what sign in risk, which app.
- **Use least privilege access:** give the smallest role, for the shortest time, at the narrowest scope. Just in time and just enough.
- **Assume breach:** segment everything, encrypt everything, log everything, so one stolen password cannot reach everything.

> Zero Trust is not a product you buy. It is a set of decisions you make again for every request.

---

## 2. The Pillars and the Azure Services Behind Them

Microsoft splits Zero Trust into six areas, often called pillars. In Azure each one has a concrete service you configure.

| Pillar | Azure or Microsoft service | What it enforces |
|---|---|---|
| Identities | Microsoft Entra ID, Conditional Access, MFA, Entra ID Protection | Strong sign in and risk based decisions |
| Endpoints | Microsoft Intune device compliance | Only healthy, managed devices get tokens |
| Applications | Entra app registrations, managed identities | Apps authenticate without stored secrets |
| Data | Azure RBAC data roles, Key Vault, Microsoft Purview | Access to data is per role, not per key |
| Infrastructure | Privileged Identity Management, Azure Policy, Defender for Cloud | No permanent admins, guardrails on every deployment |
| Network | Private endpoints, NSGs, Azure Firewall Premium, Azure Bastion | No public paths, segmented traffic, inspected egress |

Two licence facts matter in planning. Conditional Access needs Microsoft Entra ID P1. Privileged Identity Management and risk based policies need Entra ID P2 or Entra ID Governance. Tenants without P1 can still turn on the free security defaults.

---

## 3. Verify Explicitly: Conditional Access

Conditional Access is the policy engine inside Microsoft Entra ID. After the password or passkey is checked, it looks at the signals and decides: block, allow, or allow only if extra controls are met.

![Conditional Access flow from top to bottom. A sign in request carries the user, app, device and location. Microsoft Entra ID checks the credential. Conditional Access, highlighted in yellow, evaluates every signal. If the risk is high or the device is unknown, the request goes to Block, denied and logged. If the risk is normal, it goes to Grant with controls, requiring MFA plus a compliant device. That leads to the final black node, token issued, short lived and scoped to one app.](../images/azure-zero-trust-architecture/1796033389533-312900552.png)

*Every sign in passes through Conditional Access before any token exists.*

Advik started with a policy that requires MFA for all users on all cloud apps. Keeping policies as JSON in Git makes them reviewable. This is the body Microsoft Graph accepts.

```json
{
  "displayName": "CA001 Require MFA for all users",
  "state": "enabledForReportingButNotEnforced",
  "conditions": {
    "users": {
      "includeUsers": ["All"],
      "excludeUsers": ["00000000-0000-0000-0000-000000000001"]
    },
    "applications": {
      "includeApplications": ["All"]
    },
    "clientAppTypes": ["all"]
  },
  "grantControls": {
    "operator": "OR",
    "builtInControls": ["mfa"]
  }
}
```

*ca001-require-mfa.json. The excluded ID stands for the emergency access account.*

- **state:** `enabledForReportingButNotEnforced` is report only mode. The policy is evaluated and logged but nobody is blocked yet.
- **excludeUsers:** always exclude one or two emergency access accounts, often called break glass accounts, so a bad policy cannot lock every admin out.
- **builtInControls:** `mfa` here. A second policy can add `compliantDevice` for access to sensitive apps.

```bash
az rest --method POST \
  --url https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies \
  --body @ca001-require-mfa.json \
  --query "{name:displayName, state:state}"
```

*Run it as an identity holding the Policy.ReadWrite.ConditionalAccess Graph permission, such as a pipeline app registration. Terraform or Microsoft Graph PowerShell can do the same job.*

```plaintext
{
  "name": "CA001 Require MFA for all users",
  "state": "enabledForReportingButNotEnforced"
}
```

After a week in report only mode, the sign in logs show exactly who would have been blocked. Only then does the state change to `enabled`.

---

## 4. Least Privilege: PIM, RBAC and Managed Identities

#### Find the standing admins

The first number Advik measured was how many people held Owner right now on production.

```bash
az role assignment list \
  --role Owner \
  --scope "/subscriptions/$SUB_ID" \
  --query "[].principalName" -o tsv
```

*Lists every principal with a direct Owner assignment on the subscription.*

```plaintext
rahul.k@insureco.in
meera.s@insureco.in
Ops Admins
ankit.d@insureco.in
... 7 more lines
```

With **Privileged Identity Management** those permanent assignments become *eligible* ones. An engineer activates Owner for two hours with a reason, MFA and sometimes an approver. Then the role disappears on its own, and every activation is audited.

#### Replace keys with managed identities

The red team found a storage key in an app setting. A managed identity removes the secret completely: Azure gives the app an identity in Entra ID and handles its tokens.

```bash
az webapp identity assign --name app-claims-api --resource-group rg-claims-prod

PRINCIPAL_ID=$(az webapp identity show --name app-claims-api --resource-group rg-claims-prod --query principalId -o tsv)
SA_ID=$(az storage account show --name stclaimsprod --resource-group rg-claims-prod --query id -o tsv)

az role assignment create \
  --assignee-object-id "$PRINCIPAL_ID" \
  --assignee-principal-type ServicePrincipal \
  --role "Storage Blob Data Reader" \
  --scope "$SA_ID"
```

*Turn on a system assigned identity, then grant it read access to blobs in one storage account only.*

```bash
az role assignment list --assignee "$PRINCIPAL_ID" --all \
  --query "[].{role:roleDefinitionName, scope:scope}" -o table
```

```plaintext
Role                      Scope
------------------------  ----------------------------------------------------------------------------------------------------------------
Storage Blob Data Reader  /subscriptions/6f1c2b7e-0000-0000-0000-000000000000/resourceGroups/rg-claims-prod/providers/Microsoft.Storage/storageAccounts/stclaimsprod
```

*Reader* or *Contributor* would be wrong here: they act on the management plane. Data roles like `Storage Blob Data Reader` control the blobs themselves.

---

## 5. No Public Paths: Private Endpoints, Bastion and Policy

Identity is the main perimeter, but the network still matters. Assume breach means a stolen token should not also come with a public URL to the data.

![Workload path in two rows. First row from left to right: App Service with VNet integration, then a private endpoint reachable only at 10.20.4.5, highlighted in yellow, then the storage account with public access off. The storage account leads down to the second row: an RBAC check on the managed identity token, highlighted in yellow, then read allowed with the Blob Data Reader role, shown in black, then Log Analytics, where the read is recorded.](../images/azure-zero-trust-architecture/1796033390971-820497232.png)

*The network path and the identity check are separate layers. An attacker needs to beat both.*

```bash
az network private-endpoint create \
  --name pe-stclaims-blob \
  --resource-group rg-claims-prod \
  --vnet-name vnet-claims-prod \
  --subnet snet-private-endpoints \
  --private-connection-resource-id "$SA_ID" \
  --group-id blob \
  --connection-name stclaims-blob

az network private-endpoint dns-zone-group create \
  --resource-group rg-claims-prod \
  --endpoint-name pe-stclaims-blob \
  --name default \
  --private-dns-zone privatelink.blob.core.windows.net \
  --zone-name blob

az storage account update \
  --name stclaimsprod \
  --resource-group rg-claims-prod \
  --public-network-access Disabled \
  --allow-shared-key-access false
```

*Give the storage account a private IP in the VNet, link the private DNS zone, then close the public endpoint and turn off account keys.*

The private DNS zone `privatelink.blob.core.windows.net` must already exist and be linked to the VNet. From a VM inside the VNet, the normal name now resolves to a private address. The output below is from an Ubuntu VM in the same VNet.

```bash
nslookup stclaimsprod.blob.core.windows.net
```

```plaintext
Non-authoritative answer:
stclaimsprod.blob.core.windows.net	canonical name = stclaimsprod.privatelink.blob.core.windows.net.
Name:	stclaimsprod.privatelink.blob.core.windows.net
Address: 10.20.4.5
```

From a laptop on the internet, the same request now fails with `403 AuthorizationFailure`, even with a valid token. For admin access to VMs, Advik removed every public IP and used **Azure Bastion** with Entra ID sign in, so SSH happens over the Azure portal or CLI and never over an open port 22.

```bash
az network bastion ssh \
  --name bas-hub \
  --resource-group rg-hub-network \
  --target-resource-id "$VM_ID" \
  --auth-type AAD
```

*Native client SSH through Bastion needs the Standard or Premium SKU and the Azure CLI ssh extension.*

#### Guardrails so nobody undoes it

One engineer could create a new public storage account tomorrow. An Azure Policy with the deny effect stops that at deployment time.

```json
{
  "if": {
    "allOf": [
      { "field": "type", "equals": "Microsoft.Storage/storageAccounts" },
      { "field": "Microsoft.Storage/storageAccounts/publicNetworkAccess", "notEquals": "Disabled" }
    ]
  },
  "then": { "effect": "deny" }
}
```

*policy-rule.json. Any storage account that leaves the public endpoint open is rejected.*

```bash
az policy definition create \
  --name deny-storage-public-access \
  --display-name "Deny storage accounts with public network access" \
  --mode Indexed \
  --rules policy-rule.json

az policy assignment create \
  --name deny-storage-public \
  --policy deny-storage-public-access \
  --scope "/subscriptions/$SUB_ID"
```

When a developer later tried to create a test account with default settings, the CLI returned this, trimmed for space.

```plaintext
(RequestDisallowedByPolicy) Resource 'sttestpublic01' was disallowed by policy.
Policy identifiers: '[{"policyAssignment":{"name":"deny-storage-public", ...},"policyDefinition":{"name":"deny-storage-public-access", ...}}]'.
Code: RequestDisallowedByPolicy
```

---

## 6. Assume Breach: Watching Every Sign In

Assume breach means you plan for the day a control fails. Advik sent the Entra ID sign in and audit logs to a Log Analytics workspace through diagnostic settings, and turned on Microsoft Sentinel on top of it.

```bash
az monitor log-analytics query \
  --workspace "$WORKSPACE_ID" \
  --analytics-query "SigninLogs | where TimeGenerated > ago(1d) | summarize SignIns = count() by ConditionalAccessStatus" \
  -o table
```

*Counts the last day of sign ins by Conditional Access result. WORKSPACE_ID is the workspace customer ID, a GUID.*

```plaintext
ConditionalAccessStatus    SignIns    TableName
-------------------------  ---------  -------------
success                    14382      PrimaryResult
notApplied                 611        PrimaryResult
failure                    37         PrimaryResult
```

The `notApplied` row is the one to chase. Those sign ins matched no policy at all, usually service accounts or legacy apps that slipped past the rules. The 37 failures were mostly sign ins from unmanaged devices, which is the policy doing its job.

---

## 7. Advik's Red Team Test, Replayed Properly

Three months later the same red team came back with the same playbook. This is the order in which Advik had rolled things out.

1. **Protect the admins first:** two emergency access accounts, then MFA for every admin role.
2. **MFA for everyone:** CA001 in report only mode for a week, then enabled.
3. **Healthy devices only:** a second policy requiring an Intune compliant device for the claims portal and the Azure portal.
4. **No standing Owners:** 11 permanent Owner assignments moved to PIM eligible roles with a 2 hour limit.
5. **No secrets in apps:** managed identities and data roles, shared key access turned off on storage.
6. **No public paths:** private endpoints, Bastion instead of public IPs, and a deny policy to keep it that way.
7. **Watch it:** sign in logs in Sentinel with an alert on any successful sign in where Conditional Access was not applied.

The phished password still worked as a password, but the sign in from an unknown laptop failed the compliant device check and stopped. The old storage key was rejected because key based access was off. Their report this time said the attack path was *not achieved*, and Sentinel had raised an alert within four minutes of the first attempt.

> 💡 **What changed**
> 
> Advik did not add a bigger wall. The company stopped treating the network as proof of trust. Every request now had to prove who it was, from which device, for which narrow role, and every attempt left a log line someone would read.

---

## 8. Common Myths

**✅ Pros**

- Reality: Zero Trust is a model you roll out in steps, and MFA plus Conditional Access is a strong first step.
- Reality: private networking still matters; identity checks and network controls are layers that back each other up.
- Reality: done well, users see fewer prompts because healthy devices and normal locations get smooth access.
- Reality: it applies to apps and pipelines too, through managed identities and workload identity federation.

**❌ Cons**

- Myth: Zero Trust is a product you can buy and switch on in a day.
- Myth: with Zero Trust you no longer need any network security.
- Myth: Zero Trust means users get blocked and nagged all day.
- Myth: Zero Trust is only about human users signing in.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Enabling a Conditional Access policy straight away | Admins and service accounts get locked out | Run it in report only mode first and check the logs |
| No emergency access account | One bad policy blocks every admin | Keep two excluded break glass accounts and monitor their use |
| Giving Contributor to read blobs | Wide management rights and still no data role | Grant the specific data role at the narrowest scope |
| Private endpoint without private DNS | Apps still resolve the public IP and fail | Link the privatelink zone to every VNet that needs it |
| Turning off shared keys without testing | Old tools that only use keys break | Find key users in logs first, then switch them to Entra auth |

---

## 10. Interview Questions on This Topic

Zero Trust questions are common in senior cloud and platform interviews.

| Question | What a strong answer includes |
|---|---|
| What is Zero Trust? | Verify explicitly, least privilege, assume breach; no trusted network location |
| How do you implement it on Azure? | Entra ID with Conditional Access, Intune compliance, PIM, managed identities, private endpoints, Azure Policy, Sentinel |
| What is Conditional Access? | Signal based policy engine in Entra ID, grant controls like MFA and compliant device, report only mode |
| Why use PIM? | No standing admin access, time bound activation with MFA, approval and audit |
| How would you stop a leaked storage key being useful? | Disable shared key access, use managed identity with a data role, close the public endpoint |

#### A weak answer and a strong one

> Zero Trust means we do not trust anyone, so we put everything behind a firewall and a VPN.

> Zero Trust means no request is trusted because of where it comes from. On Azure I start with identity: Conditional Access requiring MFA and compliant devices, tested in report only mode, with break glass accounts excluded. Then least privilege with PIM and managed identities, private endpoints with public access disabled, an Azure Policy deny to keep it that way, and sign in logs in Sentinel. At my last company that took standing Owners on production from 11 to zero.

The weak answer describes the castle model Zero Trust replaces. The strong one gives principles, services in order and a measured result.

---

## 11. Try This Today

You can practise most of this on a free Azure account in about an hour. Conditional Access itself needs P1, but a Microsoft Entra ID P2 trial covers it for 30 days.

- **Check your own sign ins:** open the Entra admin center, go to Sign in logs, and look at the Conditional Access column for your last five sign ins.
- **Build the network part:** create a storage account and a small VNet, add a private endpoint for blob, then set `--public-network-access Disabled` and run `nslookup` from a VM in the VNet.
- **Add a guardrail:** assign the built in policy *Storage accounts should disable public network access* to a resource group and try to create a public account there.
- **Clean up:** delete the resource group with `az group delete --name rg-zt-lab --yes` so nothing keeps billing.

---

## 12. Key Takeaways

- Zero Trust rests on three principles: verify explicitly, use least privilege access and assume breach.
- On Azure, identity is the main perimeter: Entra ID with Conditional Access, MFA and compliant devices.
- PIM removes standing admin rights, and managed identities remove stored secrets from apps.
- Private endpoints, Bastion and an Azure Policy deny effect close public paths and keep them closed.
- Sign in logs in Log Analytics and Sentinel turn assume breach into alerts someone actually reads.
- This completes the **Azure** course. You can now design, secure and run enterprise workloads on Azure from the first subscription to a Zero Trust architecture.
