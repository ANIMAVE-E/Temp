# Azure Backup

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-azure-backup

Vanya was the only DevOps engineer at an online exam company in Chennai. Colleges uploaded scanned answer sheets, and examiners graded them on screen. Everything lived on one Ubuntu VM in Azure Central India with a 1.2 TB data disk. The backup was a nightly cron job that ran `azcopy` to a blob container. It had worked for a year, so nobody looked at it any more.

In the middle of the November evaluation, a migration script with a wrong path deleted `/data/answersheets/2026-odd`, about 410 GB covering 38,000 students. Vanya opened the blob container and found the newest copy was 23 days old. The SAS token in the cron job had expired and every run since had failed quietly. Eleven colleges had to rescan papers, which cost the company about ₹6 lakh and a lot of trust. The lesson was clear: a backup nobody monitors is a wish, not a backup. This topic shows what Vanya set up instead.

![Map of this topic. A black header node labelled Azure Backup points to a dashed box with six parts. What it is, a managed backup service, in yellow. How VM backup works, snapshot then vault, in yellow. Policies as code, Standard and Enhanced. Running it, az backup commands. Restoring, a VM, disks or files. And interview questions, what they really ask, in grey.](../images/azure-azure-backup/1796034475026-981296565.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Azure Backup Is

> 💡 **In one line**
> 
> Azure Backup is Azure's managed backup service: you attach a policy to a resource, and Azure takes scheduled backups, stores them in a vault with the retention you chose, alerts on failures and lets you restore a whole machine, a disk or single files.

There is no backup server to run and no storage account to manage. You do not write cron jobs or rotate tokens. The vault, schedules, retention, monitoring and restore flows are all part of the service. You pay a monthly fee per protected instance, based on its size, plus the backup storage it uses.

---

## 2. Two Vaults and What Each Protects

Azure Backup uses two kinds of vault. Which one you need depends on the workload.

| Vault | Typical workloads | Notes |
|---|---|---|
| Recovery Services vault | Azure VMs, SQL Server and SAP HANA in VMs, Azure Files, on premises servers with the MARS agent | Also hosts Azure Site Recovery |
| Backup vault | Azure Disks, Azure Blobs, Azure Database for PostgreSQL flexible server, AKS | Newer data sources use this vault |

Each vault has a **storage redundancy** setting: locally redundant (LRS), zone redundant (ZRS) or geo redundant (GRS). Choose it before you protect the first item, because it cannot be changed after items are protected. With GRS you can also turn on **Cross Region Restore**, which lets you restore in the paired region, for example South India for a Central India vault.

---

## 3. How a VM Backup Works

![Azure VM backup flow in two rows. Top row: the schedule fires at the policy time, then the snapshot tier for fast instant restore, in yellow, then the vault tier for long retention, in yellow. Bottom row: a GRS copy in the paired region, then restore, as a VM, disks or files, in black.](../images/azure-azure-backup/1796034475880-350393332.png)

*Recent points restore fast from snapshots; older points come from the vault.*

- **Snapshot phase:** the backup extension on the VM coordinates a snapshot of every disk. Windows VMs get app consistent points through VSS. Linux VMs get file system consistent points unless you add pre and post scripts for an app consistent one.
- **Instant restore tier:** snapshots stay in your subscription for a few days, so recent restores take minutes instead of hours.
- **Vault tier:** data is moved into the vault and kept for the retention in your policy, up to years.
- **Incremental:** after the first full backup, only changed blocks are transferred, which keeps storage and time down.

> **Note**
> 
> Backup runs outside the guest operating system for the snapshot, so you do not stop the app. For databases, a database aware backup (such as SQL Server in Azure VM backup) gives log backups and point in time restore, which a VM snapshot cannot.

---

## 4. Policies as Code: Standard and Enhanced

A policy says when backups run and how long each one is kept. VMs support two policy types. A **Standard** policy backs up once a day and keeps instant restore snapshots for 1 to 5 days. An **Enhanced** policy can back up every few hours, keeps snapshots for up to 30 days and is required for Trusted Launch VMs. Vanya wrote both in Terraform with the azurerm 4.x provider.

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

resource "azurerm_recovery_services_vault" "exams" {
  name                         = "rsv-exams-ci"
  location                     = "centralindia"
  resource_group_name          = "rg-exams-ci"
  sku                          = "Standard"
  storage_mode_type            = "GeoRedundant"
  cross_region_restore_enabled = true
  immutability                 = "Unlocked"
}

resource "azurerm_backup_policy_vm" "daily" {
  name                           = "daily-30d"
  resource_group_name            = azurerm_recovery_services_vault.exams.resource_group_name
  recovery_vault_name            = azurerm_recovery_services_vault.exams.name
  timezone                       = "India Standard Time"
  instant_restore_retention_days = 5

  backup {
    frequency = "Daily"
    time      = "02:00"
  }

  retention_daily {
    count = 30
  }

  retention_weekly {
    count    = 12
    weekdays = ["Sunday"]
  }

  retention_monthly {
    count    = 12
    weekdays = ["Sunday"]
    weeks    = ["First"]
  }
}

resource "azurerm_backup_policy_vm" "exam_hours" {
  name                           = "every-4h-enhanced"
  resource_group_name            = azurerm_recovery_services_vault.exams.resource_group_name
  recovery_vault_name            = azurerm_recovery_services_vault.exams.name
  policy_type                    = "V2"
  timezone                       = "India Standard Time"
  instant_restore_retention_days = 7

  backup {
    frequency     = "Hourly"
    time          = "08:00"
    hour_interval = 4
    hour_duration = 16
  }

  retention_daily {
    count = 30
  }
}

data "azurerm_virtual_machine" "exams" {
  name                = "vm-exams-01"
  resource_group_name = "rg-exams-ci"
}

resource "azurerm_backup_protected_vm" "exams" {
  resource_group_name = azurerm_recovery_services_vault.exams.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.exams.name
  source_vm_id        = data.azurerm_virtual_machine.exams.id
  backup_policy_id    = azurerm_backup_policy_vm.exam_hours.id
}
```

*A geo redundant vault with Cross Region Restore, a daily Standard policy, a four hourly Enhanced policy for exam season, and the exam VM protected by it.*

- **storage_mode_type = "GeoRedundant":** copies vault data to the paired region. Set it before protecting anything.
- **immutability = "Unlocked":** blocks operations that would shorten retention or delete recovery points early. Locking it later makes that permanent.
- **policy_type = "V2":** is the Enhanced policy. Backups run every 4 hours for 16 hours from 08:00, so at 08:00, 12:00, 16:00 and 20:00 IST.
- **retention_weekly and retention_monthly:** keep one point per week for 12 weeks and the first Sunday of each month for a year.

`terraform validate` on this file prints `Success! The configuration is valid.` On exam days the answer sheet VM now loses at most four hours of uploads, instead of a day.

---

## 5. Running Backups and Checking Jobs

Day to day work happens with the `az backup` commands. Before risky changes, Vanya takes an on demand backup with its own retention date.

```bash
#!/usr/bin/env bash
set -euo pipefail

RG="rg-exams-ci"
VAULT="rsv-exams-ci"
VM="vm-exams-01"

az backup protection backup-now --resource-group "$RG" --vault-name "$VAULT" \
  --container-name "$VM" --item-name "$VM" --backup-management-type AzureIaasVM \
  --retain-until 31-12-2026

az backup job list --resource-group "$RG" --vault-name "$VAULT" --output table

az backup recoverypoint list --resource-group "$RG" --vault-name "$VAULT" \
  --container-name "$VM" --item-name "$VM" --backup-management-type AzureIaasVM \
  --output table
```

*Take an on demand backup kept until 31 December, then list recent jobs and the recovery points for the VM.*

```plaintext
Name                                  Operation    Status      Item Name    Backup Management Type    Start Time UTC                    Duration
------------------------------------  -----------  ----------  -----------  ------------------------  --------------------------------  --------------
5d0c7c1e-3b8a-4f61-9d2e-1a7f0b6c2e94  Backup       InProgress  vm-exams-01  AzureIaasVM               2026-11-30T05:12:41.118922+00:00  0:01:12.441021
8a41f2d9-6e07-4c3b-b5a1-93d2c8e47f10  Backup       Completed   vm-exams-01  AzureIaasVM               2026-11-30T02:30:07.552310+00:00  0:28:44.912003

Name                 Time                       Consistency
-------------------  -------------------------  --------------------
6719240313848551842  2026-11-30T02:30:11+00:00  FileSystemConsistent
6719173905542210978  2026-11-29T14:30:09+00:00  FileSystemConsistent
```

That is roughly how the two tables look for this Linux VM; IDs and times will differ. 02:30 UTC is the 08:00 IST run. The point is file system consistent because no pre and post scripts are configured. Vanya also turned on built in Azure Monitor alerts for failed backup jobs, so a silent failure like the expired SAS token cannot happen again.

---

## 6. Restoring: Whole VM, Disks or Single Files

Pick the smallest restore that fixes the problem. Restoring a whole VM to recover one folder wastes an hour.

![Restore decision. A black node asks what went wrong, with three branches. Some files lost while the VM is still fine leads to file recovery, mount the point and copy, in yellow. VM broken by a bad update or corruption leads to replace disks or restore disks, in yellow. VM gone or region down leads to create new VM or Cross Region Restore, in yellow.](../images/azure-azure-backup/1796034477348-150319757.png)

*Match the restore type to the failure.*

#### Getting back a deleted folder

```bash
az backup restore files mount-rp --resource-group rg-exams-ci --vault-name rsv-exams-ci \
  --container-name vm-exams-01 --item-name vm-exams-01 --rp-name 6719240313848551842
```

*Mount a recovery point. The command downloads a script that you run on a Linux machine to attach the point's volumes.*

Run the downloaded script with `sudo` on the VM, copy the folder back with `cp -a`, then unmount. The mount is only meant to stay up for a limited time, about 12 hours, so copy and release it.

```bash
az backup restore files unmount-rp --resource-group rg-exams-ci --vault-name rsv-exams-ci \
  --container-name vm-exams-01 --item-name vm-exams-01 --rp-name 6719240313848551842
```

*Detach the recovery point when the copy is done.*

#### Getting back whole disks

```bash
az backup restore restore-disks --resource-group rg-exams-ci --vault-name rsv-exams-ci \
  --container-name vm-exams-01 --item-name vm-exams-01 --rp-name 6719240313848551842 \
  --storage-account stexamsrestore --target-resource-group rg-exams-restore
```

*Restore the VM's disks from one recovery point into a separate resource group, staging through a storage account.*

From there you can attach a disk to a VM to inspect it, or create a VM from the disks. The portal also offers *Create new* and *Replace existing* for whole VMs.

---

## 7. Protecting the Backups Themselves

Ransomware gangs and angry insiders go after backups first. Azure Backup has several layers for that.

| Feature | What it stops | How it works |
|---|---|---|
| Soft delete | Deleting backup data by mistake or on purpose | Deleted backups are kept for at least 14 days and can be undeleted |
| Immutable vault | Shortening retention or removing points early | Unlocked can be turned off; Locked is permanent |
| Multi user authorization | One admin disabling protection alone | Critical actions need approval through a Resource Guard |
| GRS with Cross Region Restore | Losing the primary region | Restore in the paired region |
| Azure RBAC | Too many people with delete rights | Backup Operator can back up and restore but not delete |

#### Vanya's rollout, step by step

1. **Create the vault** with GRS and Cross Region Restore before protecting anything.
2. **Write two policies:** daily for most VMs, Enhanced every 4 hours for the answer sheet VM.
3. **Protect the VMs** and take a first on demand backup.
4. **Turn on alerts** for failed jobs to the team channel.
5. **Set immutability** to Unlocked and add multi user authorization.
6. **Drill a file restore** every month and write down the time.

Four months later, a cleanup cron job deleted a 9 GB folder of graded scripts. Vanya mounted the 12:00 recovery point, copied the folder back and had examiners working again in 22 minutes. Nobody outside the team noticed.

> 💡 **What changed**
> 
> Vanya did not write a better cron job. The schedule, retention, alerts and restore paths moved into a service built for them, and a monthly drill proved the restore worked before it was needed.

---

## 8. Common Myths

**✅ Pros**

- Reality: replication copies a bad delete within minutes; backups keep clean older points.
- Reality: a backup is only proven by a test restore.
- Reality: soft delete and immutability exist because attackers target backups.
- Reality: VM snapshots do not give point in time database restore.

**❌ Cons**

- Myth: Site Recovery or GRS storage already counts as a backup.
- Myth: if the job says Completed, recovery will work.
- Myth: backups inside Azure are safe from ransomware by default.
- Myth: a VM backup is enough for a busy database.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Picking LRS and protecting items first | Redundancy can no longer be changed | Decide LRS, ZRS or GRS before protecting |
| No alerts on failed jobs | Backups fail silently for weeks | Use Azure Monitor alerts for Backup |
| Restoring a whole VM for one folder | Hours lost and an extra VM to clean up | Use file recovery |
| Expecting app consistent Linux points | Database files restore mid write | Add pre and post scripts or database backup |
| Giving everyone Contributor on the vault | One account can disable protection | Use Backup Operator and multi user authorization |
| Never testing restores | You learn the gaps during an incident | Run a monthly restore drill |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Recovery Services vault or Backup vault? | Which workloads each hosts, with examples |
| How does an Azure VM backup work? | Snapshot, instant restore tier, transfer to vault, incremental after the first |
| Standard vs Enhanced policy? | Once a day vs every few hours, snapshot retention, Trusted Launch |
| How do you protect backups from ransomware? | Soft delete, immutable vault, multi user authorization, RBAC |
| Backup or Site Recovery? | Mistakes and corruption vs region outage; you usually need both |

#### A weak answer and a strong one

> Azure Backup takes backups of VMs and stores them in a vault so we can restore them later.

> Azure Backup takes a snapshot of the VM's disks, keeps it a few days for fast restores, then moves the data into a Recovery Services vault on our retention policy. We use a daily Standard policy for most VMs and an Enhanced four hourly policy where data changes fast. The vault is GRS with Cross Region Restore, soft delete and an immutable setting, and failed jobs alert the team. Last month a monthly drill restored a deleted folder in 22 minutes with file recovery.

The strong answer covers mechanism, policy choice, protection of the backups and a measured restore.

---

## 11. Try This Today

This takes about an hour and costs a few rupees if you delete everything the same day.

- **Create:** an Ubuntu B1s VM and a file such as `/home/azureuser/notes.txt`.
- **Protect:** open the VM's Backup blade, create a vault and the default policy, then run Backup now.
- **Delete and recover:** delete the file, mount the recovery point with File Recovery, run the script on the VM and copy the file back.
- **Clean up:** unmount, stop backup and delete the backup data, then delete the resource groups. Soft delete keeps the data for 14 days before the vault can be removed, which is the feature doing its job.

---

## 12. Key Takeaways

- Azure Backup is a managed service: policy, vault, alerts and restores, no cron jobs.
- Recovery Services vaults hold VM, SQL in VM and Azure Files backups; Backup vaults hold newer sources like disks and blobs.
- VM backups snapshot first for fast restores, then move to the vault for long retention.
- Choose storage redundancy before protecting items, and use the smallest restore that fixes the problem.
- Soft delete, immutability and multi user authorization protect the backups themselves.
- Next up is **Azure Site Recovery**, which replicates whole machines to another region for outages that backups are too slow to cover.
