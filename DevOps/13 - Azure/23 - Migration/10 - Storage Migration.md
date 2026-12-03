# Storage Migration

*Azure › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-storage-migration

Esha was a platform engineer at an edtech company in Hyderabad that sold recorded courses for engineering entrance exams. Every lecture video, about 48 TB across 1.28 million files, sat on a NAS in a rented rack in Gachibowli. Staff also used 3 TB of Windows file shares on the same box. In August the vendor said the NAS warranty would end in six weeks, and a replacement would cost ₹38 lakh. Management decided the data would move to Azure instead.

A junior engineer had already started. The plan was to upload folders from a laptop through a browser, one subject at a time. After nine days only 4 TB had moved. Twice the laptop went to sleep in the middle of the night and the upload was started again from the beginning. Nobody knew which files had made it, and the office internet slowed down every afternoon while classes were streaming. Esha took over with five weeks left and a clear rule: no guessing, every file counted.

![Map of this topic. A black header node reads Storage Migration and points to six parts in a dashed box. Plan the move, size, files and bandwidth, in yellow. Pick the tool, AzCopy, Storage Mover or Data Box, in yellow. Seed and sync, bulk copy then deltas, in white. Verify and cut over, counts, sizes and freeze, in white. Esha's NAS, 48 TB before the warranty ends, in white. Interview questions, what they really ask, in grey.](../images/azure-storage-migration/1796034362888-206691670.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Storage Migration Means

> 💡 **In one line**
> 
> Storage migration is moving files and objects from one storage system to another, such as a NAS, a file server or another cloud into Azure Blob Storage or Azure Files, with every file verified and a planned cutover so users never lose data.

It sounds like copying files, and the copy is the easy part. The hard parts are time, change and proof. Copying takes days, users keep changing files while you copy, and at the end you must prove that nothing is missing.

| Source | Usual Azure target | Main tool |
|---|---|---|
| NFS share on a NAS | Blob Storage or Azure Files NFS | AzCopy or Azure Storage Mover |
| Windows SMB file server | Azure Files | Robocopy, Storage Mover, or Azure File Sync |
| Amazon S3 bucket | Blob Storage | AzCopy, which reads S3 directly |
| Huge data on a slow link | Blob Storage or Azure Files | Azure Data Box, shipped offline |

Whatever the tool, every storage migration follows the same six stages.

![Six stages of a storage migration in two rows. Top row from left to right: assess the TB, file count and link speed; pick the tool and tier, online or offline; seed with a bulk copy capped during the day, in yellow. Second row: delta syncs that copy only changed files, in yellow; cutover with a freeze, final sync and switch; verify and retire, where counts match and the NAS is turned off, in black.](../images/azure-storage-migration/1796034364583-912573497.png)

*Seed once, sync many times, then freeze and switch.*

---

## 2. Do the Maths Before Anything Else

The first question is whether the data can cross the network in the time you have. Real throughput is usually 70 to 80 percent of the line speed, and you rarely get the full line during office hours.

| Data | 100 Mbps | 500 Mbps | 1 Gbps |
|---|---|---|---|
| 5 TB | About 5.8 days | About 1.2 days | About 14 hours |
| 48 TB | About 55 days | About 11 days | About 5.5 days |
| 200 TB | Not practical | About 46 days | About 23 days |

These numbers assume 80 percent use of the line, all day. Esha had a 500 Mbps line, and classes needed about 200 Mbps during the day. Capping the copy at 300 Mbps gave an estimate of about 18 days for 48 TB. That fitted in five weeks with room for retries, so an online copy was the right choice.

> **Note**
> 
> File count matters as much as size. A million small files move far slower than a few large ones, because every file costs a request. Always measure both before promising a date.

---

## 3. Picking the Right Tool

![Decision tree for choosing a storage migration tool. A black start node says data to move, size and link speed known. It asks whether the copy fits the window over the network. If no, use Azure Data Box and ship disks to Azure, in yellow. If yes, it asks whether this is an SMB or NFS share with many jobs to track. If yes, use Azure Storage Mover, a managed agent with jobs, in yellow. If no, use AzCopy for a scripted copy and sync, in yellow.](../images/azure-storage-migration/1796034366183-264214828.png)

*Network time decides online or offline. Scale and tracking decide between AzCopy and Storage Mover.*

- **AzCopy:** a free command line tool for Blob Storage and Azure Files. It runs many transfers in parallel, can resume failed jobs and can sync only changed files.
- **Azure Storage Mover:** a managed service. You deploy an agent VM near the source share, then define projects and jobs in Azure and watch progress in the portal. Good for many shares and teams.
- **Azure Data Box:** Microsoft ships you a rugged device, you copy data onto it locally, ship it back, and the data is uploaded inside the Azure data centre. Check that it is offered in your country before planning around it.
- **Azure File Sync:** keeps a Windows file server in place and syncs it to Azure Files, with cloud tiering for cold files. Useful when the server must stay for a while.

---

## 4. The Bulk Copy With AzCopy

Esha used a small Linux VM in the same rack as the NAS, with the NFS share mounted at `/mnt/nas`. Running the copy close to the data removes the laptop and Wi Fi from the picture. AzCopy can reuse an Azure CLI login, so no keys are stored on disk:

```bash
az login --use-device-code
export AZCOPY_AUTO_LOGIN_TYPE=AZCLI

azcopy copy "/mnt/nas/lectures/2024/*" \
  "https://stlecturesprod.blob.core.windows.net/lectures/2024" \
  --recursive --block-blob-tier Cool --put-md5 \
  --cap-mbps 300 --log-level WARNING
```

*Copy one year's folder into the Cool tier. `--put-md5` stores a hash of each file, and `--cap-mbps` leaves room for live classes.*

The identity running the copy needs the **Storage Blob Data Contributor** role on the account. Owner or Contributor alone is not enough for data access. At the end AzCopy prints a job summary; this one is from Esha's run, your numbers will differ:

```plaintext
Job 3f1c9a2e-7b4d-4c55-9e0a-81d2f6b3c7a4 summary
Elapsed Time (Minutes): 2412.7
Number of File Transfers: 141208
Number of Folder Property Transfers: 0
Total Number of Transfers: 141208
Number of File Transfers Completed: 141196
Number of File Transfers Failed: 12
Number of File Transfers Skipped: 0
Total Number of Bytes Transferred: 5391283471820
Final Job Status: CompletedWithErrors
```

Twelve files failed, which is normal with live data: a file was open, or a network blip hit. AzCopy remembers every job, so there is no need to start over:

```bash
azcopy jobs list | head -5
azcopy jobs show 3f1c9a2e-7b4d-4c55-9e0a-81d2f6b3c7a4 --with-status=Failed
azcopy jobs resume 3f1c9a2e-7b4d-4c55-9e0a-81d2f6b3c7a4
```

*List jobs, see exactly which files failed, then retry only those.*

---

## 5. Delta Syncs Until Cutover

While the bulk copy ran, teachers kept uploading new lectures. `azcopy sync` compares source and destination and copies only new or changed files. Esha ran it every night with a small script:

```bash
#!/usr/bin/env bash
set -euo pipefail

src="/mnt/nas/lectures"
dst="https://stlecturesprod.blob.core.windows.net/lectures"
log="/var/log/migration/sync-$(date +%F).log"

export AZCOPY_AUTO_LOGIN_TYPE=AZCLI

azcopy sync "$src" "$dst" --recursive --put-md5 \
  --delete-destination=false --log-level WARNING | tee "$log"

if ! grep -q "Final Job Status: Completed$" "$log"; then
  echo "Sync finished with errors, check $log" >&2
  exit 1
fi
```

*nightly-sync.sh, run from cron at 11 PM. `--delete-destination=false` means a file deleted on the NAS is never deleted in Azure by accident.*

By week four, the nightly sync moved only new files. A typical night's summary:

```plaintext
Files Scanned at Source: 1287440
Files Scanned at Destination: 1286911
Elapsed Time (Minutes): 41.2
Number of Copy Transfers for Files: 529
Total Number of Copy Transfers: 529
Number of Copy Transfers Completed: 529
Number of Copy Transfers Failed: 0
Number of Deletions at Destination: 0
Total Number of Bytes Transferred: 61847296128
Final Job Status: Completed
```

#### The Windows file shares

The 3 TB of staff shares went to Azure Files, which keeps NTFS permissions when the share uses identity based access. Robocopy, built into Windows, copies data, timestamps and ACLs:

```powershell
robocopy \\nas01\staff \\stlecturesprod.file.core.windows.net\staff `
  /MIR /COPY:DATSO /DCOPY:DAT /MT:32 /R:2 /W:5 /NP `
  /LOG:C:\migration\staff.log
```

*`/MIR` makes the target an exact mirror, including deletes, so point it at the right folder. `/MT:32` copies with 32 threads.*

---

## 6. Verify Before You Trust It

A migration is finished when the numbers match, not when a tool says Completed. Esha compared file counts and total sizes on both sides:

```bash
find /mnt/nas/lectures -type f | wc -l

azcopy list "https://stlecturesprod.blob.core.windows.net/lectures" \
  --running-tally | tail -2
```

```plaintext
1291876
File count: 1291876
Total file size: 48.07 TiB
```

For a sample of important files, Esha also compared MD5 hashes from the NAS with the `Content-MD5` stored on each blob, which `--put-md5` had set during upload.

> 💡 **Why counting matters**
> 
> The junior engineer's upload had no way to say which files were missing, so every restart began from zero. Counting and hashing turn a migration from hope into a checklist: if the numbers match, you are done, and if they do not, you know exactly which files to fix.

---

## 7. Esha's Cutover, Step by Step

1. **Measure:** about 48 TB, 1.28 million files, a 500 Mbps line with 200 Mbps needed for classes.
2. **Prepare the target:** a storage account in Central India, a `lectures` container, and the Storage Blob Data Contributor role for the copy identity.
3. **Seed:** one AzCopy job per year folder, capped at 300 Mbps, resuming failed jobs each morning.
4. **Sync nightly:** `azcopy sync` from cron until the delta was a few hundred files.
5. **Freeze:** on a Sunday at 10 PM, uploads to the NAS were switched off.
6. **Final sync and verify:** one last sync, then file counts and sizes matched exactly.
7. **Switch:** the video player config was changed to read from Blob Storage through Azure Front Door, and the NAS was set to read only for 30 days.

The whole move took 19 days instead of the feared six weeks, with zero missing files. The NAS was switched off a week before the warranty ended, and the ₹38 lakh replacement was never bought.

---

## 8. Common Myths

**✅ Pros**

- Reality: AzCopy resumes failed jobs and retries only the files that failed.
- Reality: sync with delete turned off is the safe default during a migration.
- Reality: file count and size checks are the real proof of a finished migration.
- Reality: Data Box is faster than the network when the data is large and the link is slow.

**❌ Cons**

- Myth: a failed copy has to start again from the first file.
- Myth: a mirror sync is always the safest way to keep two sides in step.
- Myth: if the tool printed Completed, every file must be there.
- Myth: shipping disks is an old idea that the cloud no longer needs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Uploading from a laptop | Sleep, Wi Fi drops and restarts from zero | Run AzCopy on a server next to the data |
| Only Owner role on the account | AzCopy gets 403 errors with Entra ID login | Grant Storage Blob Data Contributor |
| No bandwidth cap | Live services slow down during office hours | Use --cap-mbps or run heavy copies at night |
| Sync with deletes on | A wrong source path wipes data in Azure | Keep --delete-destination=false until cutover |
| Everything into the Hot tier | Paying Hot prices for rarely read files | Pick Cool or Cold for old data at upload |
| No final freeze | Files changed during cutover are lost | Freeze writes, final sync, then switch |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you move 50 TB to Azure? | Bandwidth maths first, then AzCopy or Storage Mover online, or Data Box offline |
| AzCopy copy vs sync? | Copy moves everything given; sync compares and moves only new or changed files |
| How do you handle files that change during the move? | Seed, nightly delta syncs, a write freeze and a final sync |
| How do you prove nothing is missing? | File counts, total sizes and MD5 checks on both sides |
| What permissions does AzCopy need? | A data plane role such as Storage Blob Data Contributor, not just Owner |

#### A weak answer and a strong one

> I would upload the files to Azure Storage using AzCopy and check that it worked.

> I would first measure size and file count against the link: 48 TB on 500 Mbps is about 11 days at full speed, so online works. I seed with AzCopy from a VM next to the NAS, capped during office hours, run nightly azcopy sync with deletes off, then freeze writes, do a final sync and match file counts and sizes before switching the app. If the maths did not fit, I would order Data Box.

The strong answer starts with numbers and ends with proof, which is exactly how a real migration is judged.

---

## 11. Try This Today

Practise the full flow with a free Azure account and a few GB of your own files.

- **Create a target:** a storage account and a container named `practice`, and give yourself Storage Blob Data Contributor on it.
- **Seed:** make a folder with a few hundred files, then run `azcopy copy` with `--recursive` and `--put-md5`.
- **Change things:** edit five files and add ten new ones, then run `azcopy sync` and check it moved exactly 15.
- **Verify:** compare `find . -type f | wc -l` with the count from `azcopy list --running-tally`.
- **Clean up:** delete the storage account so nothing keeps billing.

---

## 12. Key Takeaways

- Do the bandwidth and file count maths before choosing a tool or promising a date.
- AzCopy and Storage Mover move data online; Data Box ships it when the network is too slow.
- Seed in bulk, sync deltas nightly with deletes off, then freeze, final sync and switch.
- A migration is done when counts, sizes and hashes match, not when a tool says Completed.
- Data plane roles like Storage Blob Data Contributor are needed for AzCopy with Microsoft Entra ID login.
- Next up is **Hybrid Cloud**, which shows how to connect your data centre and Azure so both sides work as one environment.
