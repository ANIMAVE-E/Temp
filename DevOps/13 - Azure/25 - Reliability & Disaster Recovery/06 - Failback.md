# Failback

*Azure › Reliability & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-failback

Charvi was the SRE lead at a bus ticket booking company in Jaipur that sold about 60,000 seats a day. Production ran in Azure Central India: six VMs behind Azure Front Door and an Azure SQL database in a failover group. Azure Site Recovery replicated the VMs to South India, and the team had rehearsed failover twice. When a networking incident hit their Central India subnets one evening, Charvi ran the recovery plan and bookings were flowing from South India in 26 minutes.

The trouble started after the celebration. Central India was healthy again within seven hours, but the team stayed in South India for nine days because nobody had ever practised coming back. Reserved instances bought for Central India sat unused, which wasted about ₹11,000 a day. On day four a teammate deleted the stopped Central India VMs to tidy up, and that one click turned a quick reprotect into a 16 hour full copy of 2.4 TB. Getting home turned out to be harder than leaving. This lesson is about doing it properly.

![Map of this topic. A black header node labelled Failback points to a dashed box with six parts. What failback is, going home after DR, in yellow. The lifecycle, commit, reprotect, return, in yellow. Reprotect and disks, delta sync or full copy. Running it, with PowerShell and az CLI. Data and traffic, the SQL failover group and Front Door. And interview questions, what they really ask, in grey.](../images/azure-failback/1796034055343-952788936.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Failback Means

> 💡 **In one line**
> 
> Failback is the planned move of a workload from the disaster recovery region back to its original primary region after that region is healthy, done without losing data and followed by protection in the original direction again.

Failover is the emergency move from primary to secondary. Failback is the return trip. In Azure Site Recovery language you will see three words again and again: **failover** (start the machines on the other side), **commit** (accept that failover and drop the other recovery points) and **reprotect** (start replicating in the opposite direction). Failback is really a second failover, run in reverse, once reprotect has finished.

The key difference is timing. Failover happens under pressure at a time you did not choose. Failback is planned, so you pick a quiet window, shut things down cleanly and aim for zero data loss.

---

## 2. Failover and Failback Are Not Mirror Images

Many teams assume the way back is the same button pressed again. It is not.

|  | Failover | Failback |
|---|---|---|
| When it happens | During an outage, unplanned | After recovery, in a planned window |
| Main goal | Lowest RTO, get running fast | Zero data loss and a clean switch |
| Source side | Often unreachable | Healthy, can be shut down cleanly first |
| Recovery point | Whatever is latest and available | Latest, after the source is stopped |
| Prerequisite | Replication was healthy | Reprotect finished and shows Protected |
| Data tier | Forced failover may lose recent writes | Planned failover, full sync first |
| Traffic | Moves when health probes fail | Move it on purpose after smoke tests |

Notice the prerequisite row. You cannot fail back a VM that is not replicating towards the primary region. Reprotect is what makes failback possible, and it takes real time, so it must start well before your planned window.

---

## 3. The Five Stage Lifecycle

![Failback lifecycle in two rows. Top row: Protected, replicating primary to DR. Then Failover and commit, running in DR. Then Reprotect, DR to primary, in yellow. Bottom row: Failback and commit, back in primary, in yellow. Then Reprotect again, DR restored, in black.](../images/azure-failback/1796034056537-185747064.png)

*Failback is the second half of a full DR cycle. It ends only when protection runs in the original direction again.*

- **Protected:** Site Recovery replicates the VMs from the primary to the DR region.
- **Failover and commit:** VMs start in the DR region. Commit locks in the chosen recovery point. For Azure to Azure, reprotect is offered only after commit.
- **Reprotect:** replication reverses so the DR region becomes the source. Changes made while running in DR flow back to the primary region.
- **Failback and commit:** a planned failover in the reverse direction, then commit.
- **Reprotect again:** replication goes back to primary to DR. Until this finishes you have no DR at all, which is easy to forget once the app is back home.

#### How failback differs by scenario

| Scenario | How you fail back | Watch out for |
|---|---|---|
| Azure VM to Azure VM | Commit, reprotect, failover, commit, reprotect | Keep the old VMs so reprotect can sync only changes |
| Hyper-V to Azure | Planned failover from Azure, commit, reverse replicate | Choose delta sync before failover to cut downtime |
| VMware or physical to Azure | Reprotect to on premises, then planned failover | Physical servers fail back only as VMware VMs |
| Azure SQL failover group | Set the original server as primary again | A planned switch waits for full sync, so no data loss |

---

## 4. What Reprotect Does to Your Disks

This is where Charvi lost 16 hours. When you reprotect an Azure VM and the original VM still exists in the primary region, Site Recovery uses its old disks as the starting point. It works out which blocks differ between the running copy in DR and the old copy at home and transfers only those.

If the old VM and its disks are gone, there is nothing to compare against. Site Recovery falls back to full initial replication, copying every used byte across regions again. For 2.4 TB that took Charvi's team most of a day.

![Decision flow for reprotect. A black node, reprotect starts from South India to Central India, leads to a question: are the old VM and disks still in Central India? If yes, a yellow node: differential sync, only changed blocks move, leading to a black node: protected sooner, the window opens early. If no, a grey node: full initial replication, every byte copied again, leading to protected much later, hours of extra waiting.](../images/azure-failback/1796034057749-898461369.png)

*Deleting the stopped VMs in the region you left is the most expensive cleanup you can do during a DR event.*

> **Note**
> 
> During reprotect of an Azure VM, the VM in the region you are returning to is turned off and its disks are prepared as replication targets. That is expected. Do not start it by hand while reprotect runs.

---

## 5. Running the App Tier Failback With PowerShell

Charvi's six VMs sit in one recovery plan called `rp-booking`, so the whole app fails back in the right boot order with one command. The Az.RecoveryServices module provides the cmdlets. First, check that every item is protected in the reverse direction and healthy.

```powershell
$vault = Get-AzRecoveryServicesVault -Name "rsv-booking-dr" -ResourceGroupName "rg-booking-dr"
Set-AzRecoveryServicesAsrVaultContext -Vault $vault | Out-Null

Get-AzRecoveryServicesAsrFabric | ForEach-Object {
  Get-AzRecoveryServicesAsrProtectionContainer -Fabric $_ | ForEach-Object {
    Get-AzRecoveryServicesAsrReplicationProtectedItem -ProtectionContainer $_
  }
} | Select-Object FriendlyName, ProtectionStateDescription, ReplicationHealth | Format-Table
```

*Point the session at the vault, then list every replicated item with its state and health.*

```plaintext
FriendlyName  ProtectionStateDescription ReplicationHealth
------------  -------------------------- -----------------
vm-web-01     Protected                  Normal
vm-web-02     Protected                  Normal
vm-api-01     Protected                  Normal
vm-api-02     Protected                  Normal
vm-worker-01  Protected                  Normal
vm-worker-02  Protected                  Normal
```

That is roughly what you see once reprotect has finished; the column widths will differ. Anything still syncing or showing Warning means the window is not ready. Next comes the failback itself.

```powershell
function Wait-AsrJob($job) {
  while ($job.State -in "NotStarted", "InProgress") {
    Start-Sleep -Seconds 30
    $job = Get-AzRecoveryServicesAsrJob -Job $job
  }
  return $job
}

$plan = Get-AzRecoveryServicesAsrRecoveryPlan -Name "rp-booking"

$job = Start-AzRecoveryServicesAsrUnplannedFailoverJob -RecoveryPlan $plan -Direction RecoveryToPrimary -PerformSourceSideAction
$job = Wait-AsrJob $job
"Failback failover: $($job.State)"

$job = Start-AzRecoveryServicesAsrCommitFailoverJob -RecoveryPlan $plan
$job = Wait-AsrJob $job
"Commit: $($job.State)"

$job = Update-AzRecoveryServicesAsrProtectionDirection -RecoveryPlan $plan -Direction PrimaryToRecovery
"Reprotect started: $($job.State)"
```

*Fail back the whole plan, commit it, then start protection in the original direction again.*

- **-Direction RecoveryToPrimary:** a recovery plan keeps its original primary and recovery regions, so the way home is always recovery to primary.
- **-PerformSourceSideAction:** asks Site Recovery to shut down the VMs in South India before failover. With nothing writing on that side, the latest recovery point holds every change.
- **Commit:** only after smoke tests pass. Before commit you can still choose a different recovery point.
- **Update-AzRecoveryServicesAsrProtectionDirection:** is the PowerShell name for reprotect.

```plaintext
Failback failover: Succeeded
Commit: Succeeded
Reprotect started: InProgress
```

---

## 6. The Data and Traffic Tiers

Site Recovery moves VMs. The database and the front door each fail back on their own, and the order matters. Charvi switches the database first with a planned failover, which waits until the secondary is fully in sync, so no committed transaction is lost. During the outage Charvi had disabled the Central India origin in Front Door so a half healthy region could not pull traffic back. It is enabled again only at the very end.

```bash
#!/usr/bin/env bash
set -euo pipefail

RG_CI="rg-booking-ci"
FG="fg-booking"
SQL_CI="sql-booking-ci"

az sql failover-group show --name "$FG" --resource-group "$RG_CI" --server "$SQL_CI" \
  --query "{role:replicationRole, state:replicationState}" --output json

az sql failover-group set-primary --name "$FG" --resource-group "$RG_CI" --server "$SQL_CI"

az sql failover-group show --name "$FG" --resource-group "$RG_CI" --server "$SQL_CI" \
  --query "replicationRole" --output tsv
```

*Check the Central India server's role, make it primary with a planned switch, then confirm.*

```plaintext
{
  "role": "Secondary",
  "state": "CATCH_UP"
}
Primary
```

CATCH_UP means the secondary is receiving changes normally. Leave out `--allow-data-loss` here; that flag is for emergencies when the primary is unreachable. The app keeps using the failover group's read write listener, so connection strings do not change. After the VMs are back and smoke tests pass, traffic returns:

```bash
az afd origin update --resource-group rg-booking-edge --profile-name fd-booking \
  --origin-group-name og-api --origin-name api-centralindia --enabled-state Enabled
```

*Front Door starts health probing the Central India origin and sends traffic to it once it is healthy.*

---

## 7. Charvi's Failback, Done Properly

After the nine day lesson, Charvi wrote a failback runbook and the team rehearsed it during the next quarterly drill. The real run after the next incident looked like this.

1. **Wait for stability:** confirm in Azure Service Health that the primary region incident is resolved, then wait a full day.
2. **Reprotect early:** start reprotect from South India to Central India the same day. Leave the stopped Central India VMs alone.
3. **Rehearse:** run a test failover towards Central India into an isolated VNet, check the app boots, then clean it up.
4. **Announce a window:** 1:30 AM on a Tuesday, booking page in maintenance mode.
5. **Switch the database:** `az sql failover-group set-primary` on the Central India server.
6. **Fail back the VMs:** recovery plan, direction RecoveryToPrimary, shut down source machines first.
7. **Smoke test, then commit:** book a test seat, cancel it, check the payment callback.
8. **Return traffic:** enable the Central India origin in Front Door.
9. **Reprotect again:** Central India to South India, and watch it reach Protected.

Reprotect took about three hours because only changed blocks moved. The booking page was in maintenance mode for 11 minutes, no booking was lost, and the reserved instances were earning their keep again by morning.

> 💡 **What changed**
> 
> The same tools Charvi used during the incident. The difference was treating failback as its own planned change with a runbook, a rehearsal and an order of operations, instead of an afterthought once the panic was over.

---

## 8. Common Myths

**✅ Pros**

- Reality: failback needs reprotect first, and reprotect can take hours.
- Reality: a planned failback can be done with zero data loss.
- Reality: you are unprotected until the final reprotect completes.
- Reality: the database and traffic layers need their own failback steps.

**❌ Cons**

- Myth: failback is just pressing failover again in the other direction.
- Myth: failback always loses a few minutes of data like failover.
- Myth: once the app is back home, DR is automatically back too.
- Myth: Site Recovery fails back everything, including the database.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting old VMs in the primary region | Reprotect does a full copy instead of a delta | Keep them until failback and reprotect finish |
| Failing back the moment the region recovers | A shaky region fails again mid move | Wait for stability, then plan a window |
| Forgetting the final reprotect | Weeks with no DR without anyone noticing | Make it a runbook step with an alert |
| Forcing the SQL failover with allow data loss | Recent writes can be lost for no reason | Use a planned set-primary during failback |
| Letting Front Door move traffic early | Users hit servers that are still booting | Enable the origin only after smoke tests |
| Never rehearsing failback | The first attempt is during a real event | Use test failover in the reverse direction |

---

## 10. Interview Questions on This Topic

Failback questions separate people who have read about DR from people who have run it.

| Question | What a strong answer includes |
|---|---|
| What is failback? | Planned return to the primary after a failover, with reprotect before and after |
| Why can't you fail back right after failover? | Replication must run in reverse first; that is reprotect |
| How do you avoid data loss on failback? | Shut down the DR side, use the latest point, planned SQL switch |
| Why keep the old VMs? | Reprotect syncs only differences against existing disks |
| What is often forgotten after failback? | Reprotecting again, plus the data and traffic layers |

#### A weak answer and a strong one

> Failback is when you fail over back to the primary region after the disaster is over.

> Failback is a planned failover back to the primary once it is stable. In Site Recovery you commit the original failover, reprotect so DR replicates back home, rehearse with a test failover, then fail back in a quiet window with the DR VMs shut down first so the latest point has every write. The database goes first with a planned failover group switch, traffic last, and then you reprotect again. I once watched a team turn a three hour reprotect into sixteen hours by deleting the old VMs.

The strong answer covers the order, how data loss is avoided and the step people forget.

---

## 11. Try This Today

You can practise a full cycle with one small VM in about two hours. Site Recovery charges nothing for the first 31 days of each protected instance; you pay only small storage and compute costs, so delete everything the same day.

- **Create:** an Ubuntu B1s VM in Central India and write a file such as `/home/azureuser/marker.txt`.
- **Protect:** enable replication to South India from the VM's Disaster recovery blade and wait for Protected.
- **Fail over:** to South India, commit, then add a second line to the marker file on the DR copy.
- **Reprotect and fail back:** reprotect towards Central India, fail back with shut down enabled, commit, and check that both lines are in the file.
- **Finish:** reprotect again, note how long each stage took, then disable replication and delete both resource groups.

---

## 12. Key Takeaways

- Failback is a planned failover back to the primary region, and it needs reprotect first.
- Keep the old VMs in the primary region so reprotect syncs only changes.
- Shut down the DR side and use the latest recovery point for zero data loss.
- Fail back the database with a planned switch first and return traffic last.
- The job is not done until you reprotect again in the original direction.
- Next up is **RPO**, which explains how much data you can afford to lose and how replication settings decide it.
