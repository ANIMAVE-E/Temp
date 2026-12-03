# Backup

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-backup

Samar was the only DevOps engineer at a logistics software company in Pune that generated GST invoices for about 900 transport businesses. The invoice PDFs, around 4.2 lakh files and 380 GB, sat in an Azure Storage container with geo redundant storage. Samar often told the team, with some pride, that every file existed in two Indian regions at once.

On a Tuesday at 6:15 PM, a developer ran a cleanup script meant for the test account. The connection string pointed at production. In 11 minutes the whole `invoices` container was gone, and within seconds the deletion was copied to the paired region as well, exactly as GRS is designed to do. There was no soft delete and no separate backup. Rebuilding the PDFs from the database took the team three days, customers could not download invoices before their GST filing deadline, and the overtime, credits and one lost client came to roughly ₹6 lakh. Samar learned the hard way that a copy is not a backup. This lesson follows what Samar built next.

![Map of this topic. A black header node labelled Backup points to a dashed box with six parts. Backup versus replica, why copies are not enough, in yellow. The 3-2-1 rule, copies, media and offsite, in yellow. Types and retention, full, incremental and GFS. Azure safety nets, PITR, soft delete and locks. Restore tests, prove it actually works. And interview questions, what they really ask, in grey.](../images/azure-backup/1796034427440-775599109.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Backup Really Is

> 💡 **In one line**
> 
> A backup is a separate, point in time copy of your data, kept out of reach of the systems and people that can damage the original, so you can restore it to how it was before something went wrong.

The important words are **separate** and **point in time**. Fault tolerance and multi-region design protect you from hardware and regional failures. They do nothing against the most common causes of data loss: a wrong `DELETE`, a buggy migration, a compromised admin account or ransomware that encrypts everything. Replicas copy those mistakes faithfully. Only a backup lets you go back in time.

---

## 2. Backup, Replica, Snapshot and Soft Delete

These four words get mixed up in meetings. Each protects against different things.

| Mechanism | What it is | Survives a bad delete? | Survives losing the account? |
|---|---|---|---|
| Replica (ZRS, GRS, failover group) | Live copy that follows every change | No, the delete is copied | Partly, same subscription |
| Snapshot | Point in time copy of a disk or share | Yes, if kept | No, it lives next to the source |
| Soft delete and versioning | Deleted or overwritten data kept for N days | Yes, within the window | No, same account |
| Backup in a separate vault | Scheduled copy with retention, managed apart | Yes | Yes, if the vault is isolated and immutable |

![What happens after a bad delete. A bad cleanup script deletes the invoices container. The primary storage in Central India loses the data. From there, one arrow goes to the GRS replica, in grey, where the delete is copied too. Another arrow goes to backup or soft delete, in yellow, where an older copy is untouched. That leads to restore, in black, with the invoices back.](../images/azure-backup/1796034428576-805344168.png)

*Replication protects against hardware failure. Only a point in time copy protects against people and scripts.*

---

## 3. The 3-2-1 Rule and Its Modern Version

The classic rule still holds, with two additions for the ransomware era.

- **3 copies:** the original plus two backups.
- **2 different media or services:** for example the live storage account and a backup vault.
- **1 offsite:** a copy in another region.
- **1 immutable or offline:** a copy that nobody, including an attacker with admin rights, can delete before its retention ends.
- **0 errors:** every backup is verified by actually restoring it.

This is often written as **3-2-1-1-0**. Samar's old setup failed almost every part: one logical copy, one service, the offsite copy was a live replica and nothing was immutable or tested.

---

## 4. Backup Types, RPO and Retention

| Type | What it copies | Restore needs | Trade off |
|---|---|---|---|
| Full | Everything, every time | Just that one backup | Simple restore, most storage and time |
| Incremental | Changes since the last backup of any type | Last full plus every incremental since | Smallest and fastest, longer restore chain |
| Differential | Changes since the last full | Last full plus the latest differential | Middle ground |
| Log or continuous | Every transaction or change | Base backup plus logs up to a moment | Point in time restore to the second |

How often you back up sets your **RPO**: daily backups mean you can lose up to a day. How long you keep them is **retention**. Most teams use a **GFS** (grandfather, father, son) scheme: keep dailies for 14 to 30 days, weeklies for a few months, monthlies for a year and yearlies for as long as law or contracts require. In India, GST rules expect tax records to be available for several years, so invoice data usually needs long retention.

---

## 5. Built In Safety Nets for Azure SQL

Azure SQL Database takes backups automatically: full backups weekly, differential backups every 12 or 24 hours and transaction log backups roughly every 5 to 10 minutes. You set how far back you can restore, between 1 and 35 days (7 by default), and add long term retention for up to 10 years.

```bash
az sql db str-policy set \
  --resource-group rg-invoicing-prod \
  --server sql-invoicing-prod \
  --name invoicedb \
  --retention-days 14 \
  --diffbackup-hours 12

az sql db ltr-policy set \
  --resource-group rg-invoicing-prod \
  --server sql-invoicing-prod \
  --name invoicedb \
  --weekly-retention P4W \
  --monthly-retention P12M \
  --yearly-retention P8Y \
  --week-of-year 14
```

*Short term retention of 14 days for point in time restore, plus a GFS style long term policy: 4 weekly, 12 monthly and 8 yearly backups. Week 14 falls in early April, after the financial year closes.*

A point in time restore always creates a **new** database. You never overwrite production blindly; you restore beside it, check the data, then copy back what you need or switch over.

```bash
az sql db restore \
  --resource-group rg-invoicing-prod \
  --server sql-invoicing-prod \
  --name invoicedb \
  --dest-name invoicedb-before-1815 \
  --time "2026-11-24T12:40:00Z"
```

*Restores the database as it was at 12:40 UTC, which is 6:10 PM IST, five minutes before the bad script ran.*

---

## 6. Built In Safety Nets for Storage and Secrets

Blob Storage has several layers that Samar turned on the next morning. The first command needs nothing more than the account name and resource group.

```bash
az storage account blob-service-properties update \
  --account-name stinvoicesprod \
  --resource-group rg-invoicing-prod \
  --enable-delete-retention true \
  --delete-retention-days 30 \
  --enable-container-delete-retention true \
  --container-delete-retention-days 30 \
  --enable-versioning true \
  --enable-change-feed true

az lock create \
  --name no-delete-invoices \
  --resource-group rg-invoicing-prod \
  --lock-type CanNotDelete \
  --resource stinvoicesprod \
  --resource-type Microsoft.Storage/storageAccounts
```

*Blob soft delete, container soft delete and versioning for 30 days, plus a delete lock on the storage account itself.*

- **Blob soft delete:** a deleted blob stays recoverable for 30 days.
- **Container soft delete:** a deleted container, the exact thing that hit Samar, can be restored whole.
- **Versioning and change feed:** every overwrite keeps the old version, and together with soft delete they enable point in time restore for block blobs.
- **CanNotDelete lock:** stops anyone deleting the storage account itself until the lock is removed.
- **Key Vault:** soft delete is on by default; also run `az keyvault update --name kv-invoicing --enable-purge-protection true` so deleted keys cannot be purged early.

> **Note**
> 
> Soft delete lives inside the same storage account. It saves you from mistakes, but not from someone who deletes the whole account or turns soft delete off first. That is why the 3-2-1-1-0 rule still asks for a separate, immutable backup, which the next topic builds with the Azure Backup service.

---

## 7. A Backup Nobody Restored Is a Guess

Samar added a weekly pipeline job on an Ubuntu runner that restores the database to a test copy, counts rows and deletes it again.

```bash
#!/usr/bin/env bash
set -euo pipefail

RG="rg-invoicing-prod"
SERVER="sql-invoicing-prod"
DB="invoicedb"
TEST_DB="invoicedb-restoretest-$(date +%Y%m%d)"
POINT=$(date -u -d '2 hours ago' +%Y-%m-%dT%H:%M:%SZ)

az sql db restore \
  --resource-group "$RG" \
  --server "$SERVER" \
  --name "$DB" \
  --dest-name "$TEST_DB" \
  --time "$POINT" \
  --service-objective S0

ROWS=$(sqlcmd -S "$SERVER.database.windows.net" -d "$TEST_DB" \
  --authentication-method ActiveDirectoryDefault \
  -h -1 -W -Q "SET NOCOUNT ON; SELECT COUNT(*) FROM dbo.invoices")

echo "Restored $TEST_DB at $POINT with $ROWS invoice rows"

az sql db delete --resource-group "$RG" --server "$SERVER" --name "$TEST_DB" --yes
```

*restore-test.sh: restores the database to two hours ago on a small S0 tier, checks it with go-sqlcmd and cleans up. It uses GNU date, so it runs on Linux runners.*

In the pipeline log, a passing run prints one line; the count will differ for your data:

```plaintext
Restored invoicedb-restoretest-20261130 at 2026-11-30T07:02:11Z with 418236 invoice rows
```

The job also records how long the restore took. That number is your real RTO, not the one in a slide deck. Samar's first run took 26 minutes for a 60 GB database, which became the figure written in the incident runbook.

> 💡 **The shift in thinking**
> 
> Samar stopped asking whether backups were running and started asking when the last successful restore was and how long it took. A green backup job tells you a copy was written. Only a restore tells you it can be read.

---

## 8. Samar's Next Bad Delete, Replayed Properly

Five months later, a release with a wrong path variable deleted the `invoices` container again, on a Friday afternoon.

![Backup lifecycle in two rows. Top row: schedule, daily before peak. Copy out, to a separate vault or account. Retain, daily, weekly and monthly, in yellow. Bottom row: lock, immutable and soft delete. Test restore, every week and automated, in yellow. Bad day, restore in minutes, in black.](../images/azure-backup/1796034429765-753923867.png)

*Every step exists so the last box takes minutes instead of days.*

1. **Notice:** an alert on a sudden drop in blob count fired within 5 minutes.
2. **Stop the damage:** Samar rolled back the release so nothing else was deleted.
3. **Find the deleted container:** list containers including deleted ones and copy the version id.
4. **Restore:** run `az storage container restore` with that version.
5. **Verify:** count blobs and open a few invoices from different months.
6. **Learn:** add a check in the release pipeline that refuses production paths in cleanup jobs.

```bash
az storage container list \
  --account-name stinvoicesprod \
  --auth-mode login \
  --include-deleted \
  --query "[?deleted].{Name:name, Version:version}" \
  --output table

az storage container restore \
  --account-name stinvoicesprod \
  --auth-mode login \
  --name invoices \
  --deleted-version 01DB4E2F9A8C3D70
```

*Find the soft deleted container and its version, then restore it under the same name.*

```plaintext
Name      Version
--------  ----------------
invoices  01DB4E2F9A8C3D70
```

All 4.2 lakh invoices were back in 14 minutes. No customer noticed, and the cost of the extra soft delete storage was about ₹3,000 a month.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: GRS and failover groups copy deletes and corruption too.
- Reality: a backup is proven only by a successful, timed restore.
- Reality: attackers target backups first, so at least one copy must be immutable.
- Reality: built in features help, but each has limits you must configure.

**❌ Cons**

- Myth: geo redundant storage means we already have backups.
- Myth: the backup job is green, so we are safe.
- Myth: backups in the same subscription are safe from ransomware.
- Myth: Azure backs everything up for us automatically.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Treating replicas as backups | Deletes and corruption are copied everywhere | Keep point in time copies separate from replicas |
| Never testing restores | Backups turn out empty or too slow | Automate a weekly restore test and time it |
| Same credentials for prod and backups | One stolen account deletes both | Separate access, MFA and immutability |
| Restoring over production | A wrong restore makes things worse | Restore beside it, verify, then switch |
| Keeping only 7 days | Corruption found on day 10 cannot be fixed | Add weekly, monthly and yearly retention |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Is GRS a backup? | No, it replicates deletes; you need point in time copies |
| Explain the 3-2-1 rule | Copies, media, offsite, plus immutable and tested restores |
| Full vs incremental vs differential? | What each copies and what a restore needs |
| How does Azure SQL point in time restore work? | Automatic full, differential and log backups, restore to a new database |
| How do you know backups work? | Scheduled restore tests, measured RTO, alerts on failures |

#### A weak answer and a strong one

> We use geo redundant storage and Azure SQL, so our data is backed up.

> Replication is not backup, because it copies deletes. For Azure SQL I set 14 days of point in time restore and a long term policy for GST records. For blobs I enable soft delete, container soft delete and versioning, plus an immutable vault backup in another region. Every week a pipeline restores the database to a test copy, counts rows and records the restore time, which is our real RTO.

The strong answer separates replication from backup, uses concrete settings and proves the backups with timed restores.

---

## 11. Try This Today

This exercise fits in an Azure free account and costs almost nothing.

- **Create:** a storage account and a container called `test`, then upload three small files.
- **Protect:** run the `blob-service-properties update` command above with 7 day retention.
- **Break:** delete the whole container with `az storage container delete`.
- **Restore:** list deleted containers and restore it with `az storage container restore`. Time how long it takes.
- **Clean up:** delete the resource group.

---

## 12. Key Takeaways

- A backup is a separate point in time copy; replicas copy your mistakes.
- Follow 3-2-1-1-0: three copies, two media, one offsite, one immutable, zero untested restores.
- Azure SQL gives point in time restore up to 35 days and long term retention up to 10 years.
- Blob soft delete, container soft delete, versioning and resource locks are cheap first lines of defence.
- Test restores on a schedule and use the measured time as your real RTO.
- Next up is **Azure Backup**, which shows how Recovery Services vaults, backup policies and immutable vaults give you that separate, protected copy for VMs, databases and files.
