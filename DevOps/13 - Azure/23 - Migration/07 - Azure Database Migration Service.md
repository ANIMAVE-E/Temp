# Azure Database Migration Service

*Azure › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-azure-database-migration-service

Advik ran infrastructure for a hospital chain in Hyderabad with eleven hospitals. Every admission, lab report and pharmacy bill went through one SQL Server 2017 database of 520 GB, and it grew by about 3 GB a week. The data centre contract was ending, and the plan was to move the database to Azure SQL Managed Instance. The medical director allowed exactly one thing: fifteen minutes of downtime, at 2 AM on a Sunday.

A plain backup and restore was out. Copying 520 GB over the 200 Mbps link alone would take about six hours. So Advik tried Azure Database Migration Service in a rehearsal on a staging copy. The data part worked well and the cutover itself took six minutes. Then the hospital app could not log in for 40 minutes, because the SQL logins had never been created on the new instance, and the nightly pharmacy stock sync job was simply missing. On the real night that would have meant no billing at any hospital. Advik went back to understand exactly what the service does and what it leaves to you.

![Map of this topic. A black header node reads Azure Database Migration Service and points to six parts. What DMS does and what it skips, in yellow. Start with the CLI, az datamigration, in yellow. Supported scenarios, SQL Server and MySQL. Monitor and cut over, Advik's 11 minutes. How it moves data, runtime, backups and restore. And interview questions, what they really ask, in grey.](../images/azure-azure-database-migration-service/1796034367382-248950978.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Azure Database Migration Service Is

> 💡 **In one line**
> 
> Azure Database Migration Service (DMS) is a managed Azure service that moves databases into Azure, either offline or online, by restoring backups or copying data and then keeping the target in sync until you trigger the cutover.

DMS is an orchestrator. It does not invent a new way of copying data. For SQL Server targets it uses the engine's own backups: it restores your full backup on the target, then keeps applying each transaction log backup as it appears. You watch the progress and press cutover when you are ready.

An older version of the service, now called Database Migration Service (classic), is being retired. New SQL Server migrations use the current service, which you drive from the Azure portal, the Azure CLI `datamigration` extension or the Az.DataMigration PowerShell module. Everything in this lesson uses the current service.

Just as important is what DMS does not do. It migrates databases. Server level objects such as SQL logins, SQL Agent jobs, linked servers and server settings are your job, and that is exactly the gap Advik fell into.

---

## 2. Supported Scenarios

| Source | Target | Modes | How data moves |
|---|---|---|---|
| SQL Server | Azure SQL Managed Instance | Online and offline | Full and log backups from an SMB share or Azure Blob Storage |
| SQL Server | SQL Server on Azure Virtual Machines | Online and offline | Full and log backups, the same as Managed Instance |
| SQL Server | Azure SQL Database | Offline | Data copied table by table through the self hosted runtime |
| MySQL | Azure Database for MySQL flexible server | Online and offline | Initial load, then binlog based replication for online |

PostgreSQL is the odd one out. For PostgreSQL to Azure Database for PostgreSQL flexible server, Microsoft points you to the migration service built into flexible server itself, which also supports offline and online modes. MongoDB and Oracle have their own tools and are not covered here.

> **Note**
> 
> Always check the current support matrix on Microsoft Learn for your exact source version. Supported versions and preview features change over time.

---

## 3. How DMS Moves a SQL Server Database

For an on premises SQL Server going to Managed Instance, four pieces work together.

![Architecture as a top to bottom chain. The source SQL Server writes full and log backups to an SMB backup share with one folder per database. The self hosted integration runtime, in yellow, reads and uploads the backups to a storage account blob container. SQL Managed Instance, in black, restores the full backup and then the logs. Beside it a yellow node, Database Migration Service, tracks progress and runs the cutover, with a dotted line to Managed Instance.](../images/azure-azure-database-migration-service/1796034368771-93205831.png)

*Your backups do the heavy lifting. DMS coordinates the restore.*

- **Backups:** you keep taking normal full and transaction log backups, with CHECKSUM, into a share. Each database gets its own folder.
- **Self hosted integration runtime:** a small Windows service installed on a machine in your network. It reads the backup share, connects to the source for checks and uploads backup files to Azure. If your backups already go straight to Azure Blob Storage, a Managed Instance migration does not need it.
- **Storage account:** a blob container in Azure that holds the uploaded backups.
- **DMS resource:** the Azure resource of type `Microsoft.DataMigration/sqlMigrationServices`. It pairs with the runtime, starts the restore on the target and exposes status and cutover.

---

## 4. The Life of an Online Migration

![Six steps across two rows. Top row from left to right: Full backup restored, still restoring. Log backups applied, every 10 minutes, in yellow. Stop app writes, maintenance mode. An arrow drops to the second row: Final log backup uploaded. Pending logs zero, target caught up, in yellow. Cut over, database comes online, in black.](../images/azure-azure-database-migration-service/1796034370158-62178630.png)

*Downtime starts at stop app writes and ends at cut over.*

While logs are being applied, the target database stays in a restoring state, so nobody can use it yet. That is normal. The source keeps serving users. Your downtime is only the last three steps: stop writes, take one final log backup, wait for it to be restored, then cut over. If log backups run every 10 minutes, the gap at cutover is small and the final restore takes a minute or two.

---

## 5. Starting a Migration With the Azure CLI

#### Create the service and register the runtime

```bash
az extension add --name datamigration

az datamigration sql-service create \
  --resource-group rg-hms-migration \
  --sql-migration-service-name dms-hms \
  --location centralindia

az datamigration sql-service list-auth-key \
  --resource-group rg-hms-migration \
  --sql-migration-service-name dms-hms
```

*The auth key links your self hosted runtime to this DMS resource.*

The last command prints two keys; either one works. This is the shape of the output, with the keys shortened.

```plaintext
{
  "authKey1": "IR@8f1c2e9a...",
  "authKey2": "IR@b7d04c61..."
}
```

On the Windows machine that will run the runtime, install the integration runtime and register it with one key. The CLI can do both in one step.

```powershell
az datamigration register-integration-runtime `
  --auth-key "IR@8f1c2e9a..." `
  --ir-path "C:\Installers\IntegrationRuntime.msi"
```

*Run this in an elevated PowerShell on the runtime machine. The runtime needs to reach the backup share, the source SQL Server and Azure over HTTPS.*

#### Start the database migration

The source location is a small JSON file. Keeping it in a file avoids painful shell escaping of the Windows path.

```json
{
  "fileShare": {
    "path": "\\\\hms-sql01\\backups\\HMS",
    "username": "CORP\\svc-dms",
    "password": "<fetched from Key Vault>"
  }
}
```

*source-location.json. In JSON every backslash is doubled, so this path is \\hms-sql01\backups\HMS.*

```bash
SUB="/subscriptions/$SUBSCRIPTION_ID/resourceGroups/rg-hms-migration/providers"

az datamigration sql-managed-instance create \
  --resource-group rg-hms-migration \
  --managed-instance-name sqlmi-hms-prod \
  --target-db-name HMS \
  --source-database-name HMS \
  --source-location @source-location.json \
  --target-location account-key="$STORAGE_KEY" storage-account-resource-id="$SUB/Microsoft.Storage/storageAccounts/sthmsbackups" \
  --migration-service "$SUB/Microsoft.DataMigration/sqlMigrationServices/dms-hms" \
  --scope "$SUB/Microsoft.Sql/managedInstances/sqlmi-hms-prod" \
  --source-sql-connection authentication=SqlAuthentication data-source=hms-sql01 user-name=dms_reader password="$SRC_PASSWORD"
```

*Without an offline configuration this runs as an online migration and keeps applying new log backups until you cut over.*

For an offline migration you add `--offline-configuration offline=true last-backup-name=HMS_log_0145.trn`. DMS then restores up to that file and brings the database online by itself, with no separate cutover step.

---

## 6. Monitoring and Cutting Over

Check progress with `show` and the status details. A JMESPath query keeps the output short.

```bash
az datamigration sql-managed-instance show \
  --resource-group rg-hms-migration \
  --managed-instance-name sqlmi-hms-prod \
  --target-db-name HMS \
  --expand MigrationStatusDetails \
  --query "{status:properties.migrationStatus, fullRestored:properties.migrationStatusDetails.isFullBackupRestored, lastRestored:properties.migrationStatusDetails.lastRestoredFilename, pending:properties.migrationStatusDetails.pendingLogBackupsCount, opId:properties.migrationOperationId}"
```

Two days into Advik's real migration, the output looked like this; your file names and IDs will differ.

```plaintext
{
  "fullRestored": true,
  "lastRestored": "HMS_log_20261129_0150.trn",
  "opId": "5c1f0d8e-2b7a-4c39-9f42-7e8a1d6b3c20",
  "pending": 0,
  "status": "InProgress"
}
```

`InProgress` with the full backup restored and zero pending logs means the target is caught up. When the final log backup has been restored, cut over with the operation ID from the same output.

```bash
az datamigration sql-managed-instance cutover \
  --resource-group rg-hms-migration \
  --managed-instance-name sqlmi-hms-prod \
  --target-db-name HMS \
  --migration-operation-id 5c1f0d8e-2b7a-4c39-9f42-7e8a1d6b3c20
```

*Cutover restores any remaining log and brings the HMS database online on Managed Instance.*

---

## 7. Advik's Real Night

After the rehearsal, Advik split the work into what DMS does and what the runbook does. Logins were scripted from the source with Microsoft's `sp_help_revlogin` procedure, which keeps the original SIDs so database users are not orphaned. The 14 SQL Agent jobs were scripted from SSMS and created on Managed Instance a week early, disabled. Log backups were moved to every 10 minutes.

1. **Friday:** online migration started. The full backup took about 9 hours to upload and restore, while all eleven hospitals kept working.
2. **Saturday:** logs applied every 10 minutes; pending log count stayed at 0 or 1.
3. **Sunday 2:00 AM:** hospital app switched to maintenance mode.
4. **2:02 AM:** final log backup taken on the source and picked up by the runtime.
5. **2:05 AM:** status showed pending 0 with the final file as last restored. Cutover started.
6. **2:08 AM:** HMS online on Managed Instance. Logins tested, jobs enabled.
7. **2:11 AM:** connection string switched, smoke tests passed, maintenance mode off.

> 💡 **What changed**
> 
> DMS behaved exactly as it did in the rehearsal. The difference was knowing its boundary: DMS moves the database, and the runbook moves logins, jobs and connection strings. Total downtime was 11 minutes, inside the 15 the director allowed.

---

## 8. Common Myths

**✅ Pros**

- Reality: DMS moves databases; logins, Agent jobs and linked servers need their own steps.
- Reality: an online migration keeps the source fully live until you choose to cut over.
- Reality: for SQL Server targets DMS restores your own full and log backups, so backup quality matters.
- Reality: the target stays in restoring state during an online migration; that is expected, not a fault.

**❌ Cons**

- Myth: DMS copies the whole SQL Server, logins and jobs included.
- Myth: an online migration still locks users out while the data copies.
- Myth: DMS has its own magic copy method, so backups do not matter.
- Myth: a database stuck in restoring means the migration has failed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Assuming logins move with the database | App cannot log in after cutover | Script logins with original SIDs and create them before cutover |
| Backups of several databases in one folder | Restore picks up the wrong files or stalls | Give each database its own folder or container |
| Log backups only once a night | Huge final log and a long cutover | Back up logs every 10 to 15 minutes during the migration |
| Runtime machine cannot reach the share | Migration sits with nothing uploaded | Test share access with the runtime's service account first |
| Cutting over with logs still pending | Recent transactions missing on the target | Take the final log backup and wait for pending to reach zero |
| Skipping a rehearsal | Surprises happen on the real night | Rehearse on a copy and time every step |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does DMS do an online SQL Server migration? | Restores the full backup, keeps applying log backups, you cut over after the final log |
| What is the self hosted integration runtime for? | Reads backups from an on premises share, connects to the source and uploads to Azure |
| What does DMS not migrate? | Server level objects: logins, SQL Agent jobs, linked servers, server configuration |
| How do you keep cutover short? | Frequent log backups, stop writes, final log, wait for zero pending, then cut over |
| Online vs offline in DMS? | Offline restores up to a named last backup and finishes alone; online waits for your cutover |

#### A weak answer and a strong one

> DMS is an Azure tool that copies the database to Azure automatically, so you just start it and wait.

> DMS orchestrates backup based migration. For a 520 GB database to Managed Instance, I ran it online: the runtime uploaded full and log backups from our share, Managed Instance restored them continuously, and at 2 AM we stopped writes, took a final log backup, waited for zero pending logs and cut over. DMS does not move logins or Agent jobs, so we scripted those beforehand. Downtime was 11 minutes.

The strong answer explains the mechanism, names the boundary of the service and gives a measurable result.

---

## 11. Try This Today

Run a small offline migration with your Azure free account in about an hour.

- **Target:** create an Azure SQL Database using the free offer, and deploy an empty schema of a small sample database with SqlPackage.
- **Source:** install SQL Server Express or Developer edition on a Windows machine you already have, or on a free tier Windows VM, and restore a small sample database such as AdventureWorksLT.
- **Service:** run the `az datamigration sql-service create` and `list-auth-key` commands from section 5, then register the runtime on the Windows machine.
- **Migrate:** in the portal, open your DMS resource, start a new migration to Azure SQL Database, pick the sample database and the tables, and watch it run.
- **Clean up:** delete the resource group when you are done and uninstall the runtime.

---

## 12. Key Takeaways

- DMS orchestrates migrations into Azure; for SQL Server targets it restores your own full and log backups.
- Online mode keeps the source live and limits downtime to stopping writes, a final log backup and cutover.
- The self hosted integration runtime reads on premises backup shares and uploads them to Azure.
- Logins, SQL Agent jobs and other server level objects are not migrated; put them in your runbook.
- Frequent log backups and a rehearsal turned Advik's migration into an 11 minute cutover.
- Next up is **VM Migration**, which moves whole servers to Azure with replication, test migrations and a planned cutover.
