# Security

*Azure › Enterprise Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-security

Esha was the only platform engineer at a health insurance startup in Pune. The product was a claims app on Azure: an App Service API, an Azure SQL database and a storage account holding scanned hospital bills. It worked, the team shipped every week, and nobody thought much about security. Then a large hospital chain wanted to sign a contract worth ₹1.2 crore a year, and its security team sent an auditor first.

The audit report arrived on a Monday. The storage account with 2.4 lakh claim PDFs allowed anonymous blob access. The SQL password sat in plain text in the App Service settings and in a GitHub repo. Four developers had permanent Owner rights on the production subscription. Defender for Cloud showed a secure score of 38%. The hospital gave the team 30 days to fix everything or walk away.

Esha had no security team and no big budget, only a framework: the Security pillar of the Azure Well-Architected Framework. This lesson follows it the way Esha did, one layer at a time.

![Map of this topic. A black header node reads Security Pillar and points to six parts in a dashed box. Design principles, five ideas built on the CIA triad. Secure score, measure and enforce. Identity first, no stored passwords. Security at work, Esha's audit fix. Network and data, private and encrypted. And interview questions, what they really ask.](../images/azure-security/1796033517197-104466685.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Security Pillar Actually Is

> 💡 **In one line**
> 
> The Security pillar is the part of the Azure Well-Architected Framework that tells you how to protect a workload's confidentiality, integrity and availability, using layered controls on identity, network, application and data, and measuring the result continuously.

The Well-Architected Framework has five pillars: Reliability, Security, Cost Optimization, Operational Excellence and Performance Efficiency. Microsoft publishes it as design principles, a checklist and a free online Well-Architected Review.

Everything in the pillar rests on the CIA triad. **Confidentiality** means only the right people and services can read data. **Integrity** means data and code are not changed without permission. **Availability** means attackers cannot knock the system offline.

| Design principle | What it means in practice | Azure services you will use |
|---|---|---|
| Plan your security readiness | Know your data, set a baseline, agree who owns security | Microsoft cloud security benchmark, Well-Architected Review |
| Design to protect confidentiality | Least privilege, private networking, encryption | Entra ID, RBAC, Private Link, Key Vault |
| Design to protect integrity | Signed code, trusted pipelines, tamper proof backups | Azure Policy, immutable storage, Defender for Cloud DevOps security |
| Design to protect availability | Withstand attacks like DDoS and ransomware | Azure DDoS Protection, WAF, Azure Backup |
| Sustain and evolve your security posture | Measure, patch, test and improve continuously | Defender for Cloud secure score, Microsoft Sentinel |

---

## 2. Defense in Depth: Layers, Not One Wall

The pillar never relies on a single control. If one layer fails, the next one still stops the attacker.

![Defense in depth from top to bottom. Identity, with Entra ID, MFA and PIM, highlighted in yellow. Then network, with WAF, NSG and private endpoints. Then application, with managed identity and patched images. Then data, with encryption and Key Vault secrets, highlighted in yellow. At the bottom, in black, detect and respond with Defender for Cloud and Sentinel.](../images/azure-security/1796033519217-120533123.png)

*Each layer assumes the one above it might already be broken.*

- **Identity:** every request, human or machine, proves who it is through Microsoft Entra ID.
- **Network:** resources sit on private IPs. Only the front door, protected by a Web Application Firewall, faces the internet.
- **Application:** code runs with a managed identity, not a stored password, on images that are patched and scanned.
- **Data:** everything is encrypted at rest by default, TLS 1.2 or later protects data in transit, and secrets live only in Key Vault.
- **Detect and respond:** Defender for Cloud finds weaknesses and threats, and Microsoft Sentinel turns signals into incidents a human can act on.

---

## 3. Identity First: Remove Passwords and Standing Access

Two of Esha's audit findings were identity problems: a database password copied into settings and a repo, and four permanent Owners. The fix for the first is a **managed identity**. Azure creates an identity for the App Service, and the app uses it to read secrets from Key Vault. No password is stored anywhere a human can copy it.

```bash
az webapp identity assign -g rg-claims-prod -n app-claims-api

PRINCIPAL_ID=$(az webapp identity show -g rg-claims-prod -n app-claims-api --query principalId -o tsv)
KV_ID=$(az keyvault show -n kv-claims-prod --query id -o tsv)

az role assignment create \
  --assignee-object-id "$PRINCIPAL_ID" \
  --assignee-principal-type ServicePrincipal \
  --role "Key Vault Secrets User" \
  --scope "$KV_ID"

az webapp config appsettings set -g rg-claims-prod -n app-claims-api \
  --settings "DB_PASSWORD=@Microsoft.KeyVault(VaultName=kv-claims-prod;SecretName=db-password)"
```

*Give the app an identity, let it read secrets from one vault only, and replace the plain text setting with a Key Vault reference.*

The first command returns the new identity. This is the shape of the output; your IDs will differ.

```plaintext
{
  "principalId": "3f9c2a71-5b8e-4d0a-9c61-0e2b7f4d8a15",
  "tenantId": "b1d7e9a0-2c4f-4e6b-8a3d-5f1c0e9b7a24",
  "type": "SystemAssigned",
  "userAssignedIdentities": null
}
```

Notice the role is *Key Vault Secrets User*, scoped to one vault. It can read secret values and nothing else.

For humans, Esha removed the permanent Owner assignments and used **Privileged Identity Management** (PIM) in Entra ID. Developers are now *eligible* for Owner, activate it for up to 4 hours with a reason, and the activation is logged. A **Conditional Access** policy requires MFA for Azure management sign ins. PIM needs Microsoft Entra ID P2 or Entra ID Governance licences.

---

## 4. Network: Keep Data Off the Public Internet

The storage account was the worst finding. Esha first listed every storage account in the resource group with a short script.

```bash
#!/usr/bin/env bash
set -euo pipefail
RG="rg-claims-prod"
az storage account list -g "$RG" --query "[].name" -o tsv | while read -r sa; do
  public=$(az storage account show -g "$RG" -n "$sa" --query allowBlobPublicAccess -o tsv)
  network=$(az storage account show -g "$RG" -n "$sa" --query publicNetworkAccess -o tsv)
  echo "$sa blobPublic=$public network=$network"
done
```

*Print whether anonymous blob access and public network access are on for each account.*

```plaintext
stclaimsdocsprod blobPublic=true network=Enabled
stclaimslogsprod blobPublic=false network=Enabled
```

Then Esha closed it down and gave the account a private endpoint inside the app's virtual network, so the API reaches blobs on a private IP.

```bash
az storage account update -g rg-claims-prod -n stclaimsdocsprod \
  --allow-blob-public-access false \
  --allow-shared-key-access false \
  --public-network-access Disabled \
  --min-tls-version TLS1_2

SA_ID=$(az storage account show -g rg-claims-prod -n stclaimsdocsprod --query id -o tsv)
az network private-endpoint create -g rg-claims-prod -n pe-stclaimsdocs-blob \
  --vnet-name vnet-claims-prod --subnet snet-private-endpoints \
  --private-connection-resource-id "$SA_ID" \
  --group-id blob --connection-name stclaimsdocs-blob
```

*No anonymous reads, no account keys, no public network path, and a private IP for the blob service.*

- **--allow-blob-public-access false:** no container can ever be made anonymous, even by mistake.
- **--allow-shared-key-access false:** the account keys stop working, so apps must sign in with Entra ID. Check every app first or it will break.
- **--public-network-access Disabled:** the public endpoint refuses traffic; only private endpoints work.
- **--group-id blob:** the private endpoint covers the blob service. Files, queues and tables each need their own.

> **Note**
> 
> A private endpoint also needs DNS. Link the privatelink.blob.core.windows.net private DNS zone to the virtual network, or the app will still resolve the public IP and fail to connect.

Traffic to the API now enters through Azure Front Door with a WAF policy, and Network Security Groups allow only the subnets that must talk.

---

## 5. Data and Secrets: Encrypt Everything, Store Secrets Once

Azure Storage and Azure SQL encrypt data at rest by default with Microsoft managed keys. Regulated customers may ask for **customer managed keys** in Key Vault. Esha defined a locked down vault in Terraform.

```hcl
data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "claims" {
  name                          = "kv-claims-prod"
  location                      = "centralindia"
  resource_group_name           = "rg-claims-prod"
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = false

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }

  tags = {
    env   = "prod"
    owner = "platform"
  }
}
```

*Validated with terraform validate on the azurerm 4.x provider.*

- **rbac_authorization_enabled:** access is controlled by Azure RBAC roles, the same model used everywhere else, instead of the older vault access policies.
- **purge_protection_enabled:** a deleted vault or secret cannot be permanently purged during the retention window.
- **public_network_access_enabled = false:** the vault is reachable only over private endpoints and trusted Azure services.

Esha also rotated the SQL password the moment it moved into Key Vault. A secret that has been in Git is burned, even after you delete the commit, because clones and forks keep the history.

---

## 6. Measure and Enforce: Secure Score and Azure Policy

Fixing things once is not enough. The pillar's last principle, sustain and evolve, means you measure posture all the time. Microsoft Defender for Cloud checks every resource against the Microsoft cloud security benchmark and turns the result into a **secure score**. The foundational CSPM features, including the score, are free.

```bash
az security secure-scores list \
  --query "[].{Name:displayName, Current:score.current, Max:score.max, Percent:score.percentage}" -o table

az security assessment list \
  --query "[?status.code=='Unhealthy'].displayName" -o tsv | head -5
```

*Read the score, then list the top unhealthy recommendations.*

On Esha's subscription before the fixes, the output looked like this; your score and recommendations will differ.

```plaintext
Name       Current    Max    Percent
---------  ---------  -----  ---------
ASC score  22.42      58     0.3866

Storage account public access should be disallowed
Accounts with owner permissions on Azure resources should be MFA enabled
Key vaults should have deletion protection enabled
Storage accounts should restrict network access using virtual network rules
System updates should be installed on your machines
```

A score tells you what is wrong today. **Azure Policy** stops the same mistake from coming back tomorrow. This assignment denies any new storage account that allows anonymous blob access, across the whole subscription.

```bash
SUB_ID=$(az account show --query id -o tsv)
DEF=$(az policy definition list \
  --query "[?displayName=='Storage account public access should be disallowed'].name" -o tsv)

az policy assignment create \
  --name deny-public-blob \
  --display-name "Deny public blob access" \
  --policy "$DEF" \
  --scope "/subscriptions/$SUB_ID" \
  --params '{"effect": {"value": "Deny"}}'
```

*Look up the built in definition by display name, then assign it with the Deny effect.*

![Security posture loop in two rows. Top row: assess, Defender scans all resources. Then score, biggest gaps first, highlighted in yellow. Then fix, with CLI and Terraform. Bottom row: prevent, Azure Policy denies repeats, highlighted in yellow. Then monitor, alerts and Sentinel, in black.](../images/azure-security/1796033520020-957114212.png)

*Assess, fix, prevent, monitor. The loop never really ends.*

> 💡 **Detect, not just prevent**
> 
> Prevention fails sometimes. Paid Defender plans such as Defender for Servers and Defender for Storage add threat detection, for example malware uploads or unusual access from a new country, and Microsoft Sentinel collects those alerts with sign in logs so someone actually looks at them.

---

## 7. Esha's 30 Days, Done Properly

With the pillar as a guide, the deadline became a plan.

1. **Week 1, baseline:** exported Defender for Cloud recommendations and sorted them by risk. Score: 38%.
2. **Week 1, identity:** removed the four permanent Owners, set up PIM eligible roles and a Conditional Access policy requiring MFA.
3. **Week 2, secrets:** created the Terraform Key Vault, moved and rotated the SQL password, switched the app to a managed identity and Key Vault reference.
4. **Week 2, network:** disabled public blob and network access, added private endpoints and private DNS for storage, SQL and Key Vault.
5. **Week 3, prevent:** assigned Deny policies and added secret scanning to the pipeline.
6. **Week 4, detect:** turned on Defender for Storage and connected Entra ID sign in logs and Defender alerts to Sentinel.

On day 27 the secure score read 81%. The auditor found no anonymous blobs and no secrets in code, and the hospital signed. A week later a developer tried to create a public storage account for a demo, and Azure Policy refused it.

---

## 8. Common Myths

**✅ Pros**

- Reality: Azure secures the physical data centre and platform, but your identities, network rules and data settings are your job.
- Reality: encryption at rest does nothing against a user or app that already has read access.
- Reality: the basic secure score is free, and many top fixes are configuration changes, not purchases.
- Reality: a private endpoint without the private DNS zone still sends traffic to the public address.

**❌ Cons**

- Myth: Azure is secure by default, so the cloud provider handles security.
- Myth: data is encrypted, so it is safe even if storage is public.
- Myth: good security on Azure needs expensive premium tools from day one.
- Myth: adding a private endpoint is enough to make a service private.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Storing passwords in app settings or Git | Anyone with read access or the repo history has production access | Use managed identities and Key Vault references, then rotate |
| Giving apps Contributor on the subscription | One compromised app can delete or read everything | Grant a narrow data role on one resource |
| Permanent Owner for every developer | A phished laptop becomes a full subscription takeover | PIM eligible roles with MFA and time limits |
| Disabling shared keys without checking apps | Older apps using connection strings fail in production | Move apps to Entra ID auth first, then disable keys |
| Treating secure score as a one time project | New resources quietly drag the score back down | Use Azure Policy to deny repeats and review the score weekly |

---

## 10. Interview Questions on This Topic

Azure DevOps interviews often ask about this pillar, especially for fintech and health projects.

| Question | What a strong answer includes |
|---|---|
| What does the Security pillar cover? | CIA triad, five design principles, defense in depth, measuring posture |
| How do you remove secrets from an app? | Managed identity, Key Vault Secrets User role, Key Vault references, rotate old secrets |
| Private endpoint vs service endpoint? | Private endpoint gives the service a private IP in your VNet; service endpoint keeps the public IP but trusts your subnet |
| How do you stop teams creating insecure resources? | Azure Policy with Deny or Modify effects at subscription or management group scope |
| Your secure score dropped 15 points overnight. What do you do? | Check new unhealthy recommendations, find the new resources, fix, then add a policy so it cannot repeat |

#### A weak answer and a strong one

> For security on Azure I would use firewalls and enable encryption, and Azure takes care of the rest.

> I follow the Well-Architected Security pillar as layers. Identity first: Entra ID with MFA, PIM for admin roles and managed identities for apps so there are no stored passwords. Then private endpoints and a WAF at the edge, Key Vault with purge protection for secrets and keys, and Defender for Cloud to measure posture. On my last project we moved a secure score from 38% to 81% in a month and used Azure Policy to deny public storage so it stayed fixed.

The strong answer names real controls in a sensible order and ends with a measured result plus a way to keep it.

---

## 11. Try This Today

All of this works on a free Azure account in about 45 minutes.

- **Check your score:** open Microsoft Defender for Cloud in the portal, or run `az security secure-scores list -o table`, and note the number.
- **Find public storage:** run the storage audit script above against your own resource group.
- **Create a locked vault:** create a Key Vault with RBAC authorization and purge protection, store one secret, and read it with `az keyvault secret show`.
- **Try a managed identity:** deploy a free tier App Service, assign an identity, give it Key Vault Secrets User and use a Key Vault reference in an app setting.
- **Clean up:** delete the resource group when you finish. Purge protection keeps the vault name reserved, so use a throwaway name.

---

## 12. Key Takeaways

- The Security pillar protects confidentiality, integrity and availability through five design principles.
- Defense in depth means identity, network, application, data and detection layers that each assume the others can fail.
- Managed identities and Key Vault remove stored passwords; PIM and MFA remove standing admin access.
- Private endpoints, disabled public access and private DNS keep data off the internet.
- Defender for Cloud measures posture with secure score, and Azure Policy stops the same mistakes from coming back.
- Next up is **Cost Optimization**, which shows how to cut an Azure bill without hurting reliability or security.
