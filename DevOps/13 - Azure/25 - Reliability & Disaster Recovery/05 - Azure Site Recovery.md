# Azure Site Recovery

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-azure-site-recovery

Kartik ran infrastructure at a warehouse management SaaS company in Hyderabad. About 140 warehouses across India scanned every inward and outward parcel through their ERP, which ran on eight Azure VMs in Central India: three web servers, four app servers and one SQL Server VM. The disaster recovery plan was a nightly Azure Backup copied to a paired region. Kartik once timed a full restore of all eight machines in a test subscription. It took 9 hours, and the newest data was up to 24 hours old.

Then a large FMCG client sent a new contract worth ₹1.8 crore a year. One clause said the platform must recover from a regional outage within 2 hours and lose no more than 15 minutes of data. Kartik's numbers were 9 hours and 24 hours. Restoring backups faster was never going to close that gap. Kartik needed the machines already copied to another region, minutes behind production, ready to start in a known order. That is exactly what Azure Site Recovery does, and this lesson follows how Kartik set it up.

![Map of this topic. A black header node labelled Azure Site Recovery points to a dashed box with six parts. What it is, replicate and orchestrate, in yellow. How replication works, cache, replica disks and recovery points, in yellow. Building it, Terraform for the vault. Recovery plans, boot order and runbooks. Drills, test failover safely. And interview questions, what they really ask, in grey.](../images/azure-azure-site-recovery/1796034276943-30546243.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Azure Site Recovery Is

> 💡 **In one line**
> 
> Azure Site Recovery is Azure's disaster recovery service: it continuously replicates machines to a second location and orchestrates failover, testing and failback so a whole application can be started there in a controlled order.

Site Recovery does two jobs. The first is **replication**: every write on the protected machine's disks is copied to managed disks in the target region, and recovery points are created along the way. The second is **orchestration**: recovery plans, test failover, commit, reprotect and failback, so recovery is a rehearsed procedure rather than a scramble.

It lives inside a **Recovery Services vault**, the same kind of vault Azure Backup uses. For Azure VMs the vault must not be in the source region; most teams put it in the target region.

---

## 2. What It Protects, and How It Differs From Backup

| Scenario | Source | Target |
|---|---|---|
| Azure to Azure | Azure VMs in one region | Another Azure region |
| Zone to zone | Azure VMs in one availability zone | Another zone in the same region |
| VMware and physical | On premises VMware VMs or physical servers | Azure |
| Hyper-V | On premises Hyper-V VMs | Azure |

Kartik's first instinct was that the backups already did this. They solve a different problem, and you need both.

|  | Azure Site Recovery | Azure Backup |
|---|---|---|
| Protects against | Region or datacenter outage | Deletion, corruption, ransomware |
| Typical RPO | Minutes | Hours to a day |
| Typical RTO | Minutes to about an hour | Hours for a full estate |
| History kept | Up to 15 days of recovery points | Days to years |
| Bad change on the source | Replicated within minutes | Older points stay clean |

---

## 3. How Replication Works for Azure VMs

![Azure to Azure replication in two rows. Top row: the source VM in Central India, then cache storage in the source region where writes land first, in yellow, then replica disks in South India, in yellow. Bottom row: failover, where a VM is built from a recovery point, then the app running in the target VNet, in black.](../images/azure-azure-site-recovery/1796034277649-93263119.png)

*Data flows continuously. VMs in the target region exist only after failover.*

- **Mobility service extension:** Site Recovery installs it on each protected VM. It captures disk writes.
- **Cache storage account:** a standard storage account in the source region. Writes land here first, so replication does not slow the VM.
- **Replica managed disks:** in the target region. Site Recovery processes the cache and applies changes to them.
- **Recovery points:** crash consistent points every 5 minutes, plus app consistent points on the schedule you set. App consistent points flush application data first, which matters for databases.
- **Network mapping:** says which target VNet each source VNet fails over into.

> **Note**
> 
> Protected VMs need outbound access to Site Recovery and storage endpoints. If an NSG or firewall blocks outbound traffic, allow the AzureSiteRecovery service tag and the Storage tag for the source region, or replication never becomes healthy.

---

## 4. Building It With Terraform

Kartik clicked through the portal once to learn the moving parts, then wrote it as code so the drill environment and production looked the same. The azurerm provider models each piece. Variables hold the VNet, VM, disk and NIC IDs.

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
}

resource "azurerm_resource_group" "dr" {
  name     = "rg-erp-dr"
  location = "southindia"
}

resource "azurerm_recovery_services_vault" "dr" {
  name                = "rsv-erp-dr"
  location            = azurerm_resource_group.dr.location
  resource_group_name = azurerm_resource_group.dr.name
  sku                 = "Standard"
}

resource "azurerm_site_recovery_fabric" "primary" {
  name                = "fabric-centralindia"
  resource_group_name = azurerm_resource_group.dr.name
  recovery_vault_name = azurerm_recovery_services_vault.dr.name
  location            = "centralindia"
}

resource "azurerm_site_recovery_fabric" "secondary" {
  name                = "fabric-southindia"
  resource_group_name = azurerm_resource_group.dr.name
  recovery_vault_name = azurerm_recovery_services_vault.dr.name
  location            = "southindia"
}

resource "azurerm_site_recovery_protection_container" "primary" {
  name                 = "pc-centralindia"
  resource_group_name  = azurerm_resource_group.dr.name
  recovery_vault_name  = azurerm_recovery_services_vault.dr.name
  recovery_fabric_name = azurerm_site_recovery_fabric.primary.name
}

resource "azurerm_site_recovery_protection_container" "secondary" {
  name                 = "pc-southindia"
  resource_group_name  = azurerm_resource_group.dr.name
  recovery_vault_name  = azurerm_recovery_services_vault.dr.name
  recovery_fabric_name = azurerm_site_recovery_fabric.secondary.name
}

resource "azurerm_site_recovery_replication_policy" "erp" {
  name                                                 = "policy-erp"
  resource_group_name                                  = azurerm_resource_group.dr.name
  recovery_vault_name                                  = azurerm_recovery_services_vault.dr.name
  recovery_point_retention_in_minutes                  = 1440
  application_consistent_snapshot_frequency_in_minutes = 240
}

resource "azurerm_site_recovery_protection_container_mapping" "ci_to_si" {
  name                                      = "map-ci-to-si"
  resource_group_name                       = azurerm_resource_group.dr.name
  recovery_vault_name                       = azurerm_recovery_services_vault.dr.name
  recovery_fabric_name                      = azurerm_site_recovery_fabric.primary.name
  recovery_source_protection_container_name = azurerm_site_recovery_protection_container.primary.name
  recovery_target_protection_container_id   = azurerm_site_recovery_protection_container.secondary.id
  recovery_replication_policy_id            = azurerm_site_recovery_replication_policy.erp.id
}

resource "azurerm_site_recovery_network_mapping" "erp" {
  name                        = "netmap-erp"
  resource_group_name         = azurerm_resource_group.dr.name
  recovery_vault_name         = azurerm_recovery_services_vault.dr.name
  source_recovery_fabric_name = azurerm_site_recovery_fabric.primary.name
  target_recovery_fabric_name = azurerm_site_recovery_fabric.secondary.name
  source_network_id           = var.source_vnet_id
  target_network_id           = var.target_vnet_id
}
```

*main.tf: vault in South India, a fabric and protection container per region, a replication policy, the container mapping and the network mapping.*

- **Fabric:** represents a region inside the vault. Each fabric holds a protection container.
- **Replication policy:** 1440 minutes keeps a day of recovery points; 240 minutes takes an app consistent point every 4 hours.
- **Container mapping:** links the Central India container to the South India one using that policy.

Then each VM is protected, and a recovery plan ties the eight machines together.

```hcl
resource "azurerm_storage_account" "cache" {
  name                     = "sterpasrcacheci"
  resource_group_name      = "rg-erp-ci"
  location                 = "centralindia"
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_site_recovery_replicated_vm" "sql" {
  name                                      = "vm-erp-sql-01"
  resource_group_name                       = azurerm_resource_group.dr.name
  recovery_vault_name                       = azurerm_recovery_services_vault.dr.name
  source_vm_id                              = var.sql_vm_id
  source_recovery_fabric_name               = azurerm_site_recovery_fabric.primary.name
  source_recovery_protection_container_name = azurerm_site_recovery_protection_container.primary.name
  recovery_replication_policy_id            = azurerm_site_recovery_replication_policy.erp.id
  target_resource_group_id                  = azurerm_resource_group.dr.id
  target_recovery_fabric_id                 = azurerm_site_recovery_fabric.secondary.id
  target_recovery_protection_container_id   = azurerm_site_recovery_protection_container.secondary.id
  target_network_id                         = var.target_vnet_id

  managed_disk {
    disk_id                    = var.sql_os_disk_id
    staging_storage_account_id = azurerm_storage_account.cache.id
    target_resource_group_id   = azurerm_resource_group.dr.id
    target_disk_type           = "Premium_LRS"
    target_replica_disk_type   = "Premium_LRS"
  }

  network_interface {
    source_network_interface_id = var.sql_nic_id
    target_subnet_name          = "snet-data"
  }

  depends_on = [
    azurerm_site_recovery_protection_container_mapping.ci_to_si,
    azurerm_site_recovery_network_mapping.erp,
  ]
}

resource "azurerm_site_recovery_replication_recovery_plan" "erp" {
  name                      = "rp-erp"
  recovery_vault_id         = azurerm_recovery_services_vault.dr.id
  source_recovery_fabric_id = azurerm_site_recovery_fabric.primary.id
  target_recovery_fabric_id = azurerm_site_recovery_fabric.secondary.id

  shutdown_recovery_group {}

  failover_recovery_group {}

  boot_recovery_group {
    replicated_protected_items = [azurerm_site_recovery_replicated_vm.sql.id]
  }

  boot_recovery_group {
    replicated_protected_items = var.app_item_ids
  }

  boot_recovery_group {
    replicated_protected_items = var.web_item_ids

    post_action {
      name                 = "update-dns"
      type                 = "AutomationRunbookActionDetails"
      fail_over_directions = ["PrimaryToRecovery"]
      fail_over_types      = ["TestFailover", "UnplannedFailover"]
      fabric_location      = "Recovery"
      runbook_id           = var.dns_runbook_id
    }
  }
}
```

*vm.tf: cache storage in the source region, one replicated VM (the others follow the same shape) and the recovery plan.*

Running `terraform validate` on these files with azurerm 4.x prints `Success! The configuration is valid.` Disk types matter: the replica disk type is what you pay for while replicating, and the target disk type is what the VM gets after failover.

---

## 5. Recovery Plans: Starting the App in Order

Starting eight VMs at once does not recover an application. The app servers crash if SQL Server is not up yet, and web servers return errors if the app tier is missing. A **recovery plan** groups VMs and starts the groups in sequence.

![Kartik's recovery plan in two rows. Top row: Group 1, the SQL Server VM, then Group 2, four app VMs, then Group 3, three web VMs. Bottom row: a runbook that updates DNS records, in yellow, then a smoke test that creates a test shipment, then ERP live in South India, in black.](../images/azure-azure-site-recovery/1796034278363-907741662.png)

*Each group starts only after the previous group's VMs are up.*

- **Groups:** VMs in a group start in parallel; groups run one after another.
- **Pre and post actions:** Azure Automation runbooks that run before or after a group, such as updating DNS or attaching a public IP.
- **Manual actions:** pause the plan until someone confirms a step, useful for checks a script cannot do.
- **Multi VM consistency:** optional replication groups give several VMs a shared recovery point. It costs some performance, so use it only when machines must recover to the same moment.

---

## 6. Drills With Test Failover

A test failover creates VMs from a recovery point in an isolated VNet you choose, while production keeps running and replication continues. Kartik made a VNet called `vnet-erp-drill` with no peering to anything, so the test copies could never talk to production.

```powershell
$vault = Get-AzRecoveryServicesVault -Name "rsv-erp-dr" -ResourceGroupName "rg-erp-dr"
Set-AzRecoveryServicesAsrVaultContext -Vault $vault | Out-Null
$plan = Get-AzRecoveryServicesAsrRecoveryPlan -Name "rp-erp"
$drillNet = Get-AzVirtualNetwork -Name "vnet-erp-drill" -ResourceGroupName "rg-erp-dr"

$job = Start-AzRecoveryServicesAsrTestFailoverJob -RecoveryPlan $plan -Direction PrimaryToRecovery -AzureVMNetworkId $drillNet.Id
while ($job.State -in "NotStarted", "InProgress") {
  Start-Sleep -Seconds 30
  $job = Get-AzRecoveryServicesAsrJob -Job $job
}
"{0} in {1:N0} minutes" -f $job.State, ($job.EndTime - $job.StartTime).TotalMinutes
```

*Start a test failover of the whole plan into the isolated VNet and report how long it took.*

```plaintext
Succeeded in 31 minutes
```

That is the line Kartik saw on the first drill; your time depends on VM count, sizes and runbooks. After checking the app, Kartik removed the test VMs:

```powershell
Start-AzRecoveryServicesAsrTestFailoverCleanupJob -RecoveryPlan $plan -Comment "Q4 drill passed, RTO 31 minutes"
```

*Cleanup deletes the test VMs and records a note against the drill.*

#### Kartik's rollout, step by step

1. **Check quotas:** enough vCPU quota in South India for all eight VMs, or failover fails at the worst moment.
2. **Open outbound access** for the Site Recovery and storage service tags.
3. **Apply the Terraform** and wait for every VM to show Protected with healthy replication.
4. **Build the recovery plan** with SQL Server first, app tier second, web tier third and the DNS runbook.
5. **Run a test failover** into the drill VNet and time it.
6. **Fix what broke,** clean up, and repeat every quarter.

The first drill exposed one problem: the app servers read a connection string from a Key Vault in Central India. Site Recovery protects VMs, not the services around them, so Kartik added a Key Vault in South India. The second drill took 31 minutes, and the portal showed RPO between 2 and 4 minutes. Both numbers went into the client's audit pack and the contract was signed.

> 💡 **Why this worked**
> 
> The backups were never replaced. Site Recovery handled the region outage case with minutes of RPO, while Azure Backup still covered deletion and ransomware with months of history. Each tool did the job it was built for.

---

## 7. Common Myths

**✅ Pros**

- Reality: replication copies a bad delete within minutes, so you still need backups.
- Reality: until failover you pay a fee per protected instance plus storage, not full compute.
- Reality: test failover runs in an isolated VNet and replication keeps going.
- Reality: only drills prove that a recovery plan works.

**❌ Cons**

- Myth: Site Recovery is a backup, so backups can be switched off.
- Myth: DR doubles your bill because every VM runs twice.
- Myth: a test failover disrupts production.
- Myth: if replication is green, failover will work.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Blocking outbound traffic | Replication never becomes healthy | Allow Site Recovery and Storage service tags |
| Ignoring target region quota | Failover fails for lack of vCPUs | Request quota in the target region early |
| Testing into the production VNet | IP and hostname clashes with live servers | Use an isolated drill VNet |
| Protecting only the VMs | App fails on Key Vault, DNS or storage | Plan DR for every dependency |
| One big group in the plan | Apps start before their database | Order groups by dependency |
| Never drilling | RTO is a guess in the audit | Test failover every quarter |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does Site Recovery do? | Continuous replication plus orchestrated failover, test failover and failback |
| How does Azure to Azure replication flow? | Mobility extension, cache storage in source, replica disks in target |
| Crash consistent vs app consistent? | Every 5 minutes vs on a schedule with application data flushed |
| Why recovery plans? | Boot order across tiers, runbooks and manual steps |
| Site Recovery or Backup? | Different threats; production usually needs both |

#### A weak answer and a strong one

> Site Recovery copies VMs to another region so you can fail over if there is a disaster.

> Site Recovery replicates VM disks continuously through a cache account into replica disks in the target region, with crash consistent points every 5 minutes and app consistent points on a schedule. A recovery plan starts SQL Server, then the app tier, then web, with a runbook for DNS. We drill with test failover in an isolated VNet each quarter; our last drill took 31 minutes against a 2 hour RTO. Backups stay on because replication copies mistakes too.

The strong answer explains the mechanism, shows the plan, gives a measured number and knows the limit of the tool.

---

## 10. Try This Today

Protect one small VM and run a drill in about an hour. Each protected instance is free for its first 31 days; you pay only for a little storage and the test VM while it runs.

- **Create:** an Ubuntu B1s VM in any region with boot diagnostics on.
- **Protect:** open the VM's Disaster recovery blade, choose a target region and enable replication. Watch it reach Protected.
- **Drill:** create an empty VNet in the target region, run Test failover into it, and check the test VM's serial console shows a login prompt.
- **Clean up:** run Cleanup test failover, disable replication, then delete both resource groups.

---

## 11. Key Takeaways

- Site Recovery replicates machines continuously and orchestrates failover, testing and failback.
- For Azure VMs, writes go through cache storage in the source region to replica disks in the target.
- Crash consistent points come every 5 minutes; app consistent points follow your policy.
- Recovery plans start tiers in order and run runbooks for DNS and similar steps.
- Test failover into an isolated VNet is how you prove RTO, and backups are still needed.
- Next up is **Failback**, which covers the planned return to the primary region after a real failover.
