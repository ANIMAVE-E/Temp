# Storage Optimization

*Azure › Cost Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-storage-optimization

Charvi was the cloud engineer at a telehealth startup in Kochi that ran about 9,000 video consultations a day for clinics across Kerala and Tamil Nadu. Every consultation was recorded, and the compliance team's policy said recordings must be kept for three years. In October the Azure invoice crossed ₹12 lakh for the first time, and storage was ₹5.6 lakh of it, growing about 8% every month.

Charvi opened the storage accounts and the picture was simple and painful. All 180 TB of recordings sat in the Hot tier on geo redundant storage, even though doctors almost never opened a recording older than two weeks. There were 61 managed disks attached to nothing, left behind by VMs deleted months ago, most of them Premium SSD. A nightly job took full snapshots of every database disk and never deleted any. Nobody had done anything wrong on purpose. Nobody had looked.

![Map of this topic. A black header node reads Storage Optimization and points to six parts in a dashed box. Access tiers, Hot, Cool, Cold and Archive, in yellow. Redundancy, LRS, ZRS, GRS and GZRS, in yellow. Lifecycle policies, tiering and deletion on autopilot, in white. Disks and snapshots, orphans, SKUs and incremental snapshots, in white. Find the GB, by tier, disks and versions, in white. Interview questions, what they really ask, in grey.](../images/azure-storage-optimization/1796033883716-614173266.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Storage Optimization Means

> 💡 **In one line**
> 
> Storage optimization means keeping each piece of data on the cheapest tier, redundancy and disk type that still meets its access, durability and retention needs, and deleting what nobody needs anymore.

Storage looks cheap per GB, which is why it grows quietly until it is a large line on the bill. These are the meters that matter:

| Meter | What drives it | Typical waste |
|---|---|---|
| Blob capacity | GB stored, priced by access tier and redundancy | Old data sitting in Hot |
| Transactions | Reads, writes and lists; cooler tiers charge more per operation | Cool or Archive data that is read often |
| Redundancy | How many copies and where: LRS, ZRS, GRS, GZRS | GRS on data that can be rebuilt |
| Managed disks | Provisioned size and type, not used GB | Unattached disks and oversized Premium SSDs |
| Snapshots and versions | Every copy kept, every version written | Snapshots and versions that never expire |
| Data transfer | Data leaving the region or going to the internet | Cross region reads nobody planned for |

---

## 2. Find Where the GB Are

Before changing anything, find out what is stored and in which tier. For one container, the tier of every blob can be counted straight from the CLI:

```bash
az storage blob list --account-name stteleconsult --container-name recordings \
  --auth-mode login --num-results "*" \
  --query "[].properties.blobTier" -o tsv | sort | uniq -c
```

*Lists every blob in the container and counts blobs per tier. For accounts with millions of blobs, use a blob inventory report instead.*

On Charvi's account the output was one line; yours will differ:

```plaintext
3214577 Hot
```

Then find managed disks that are attached to nothing. They bill in full every month for their provisioned size:

```bash
az disk list \
  --query "[?diskState=='Unattached'].{Name:name, Rg:resourceGroup, SizeGb:diskSizeGB, Sku:sku.name}" \
  -o table
```

```plaintext
Name                       Rg               SizeGb    Sku
-------------------------  ---------------  --------  ---------------
vm-api-old-01_OsDisk_1     rg-tele-legacy   128       Premium_LRS
vm-api-old-01_DataDisk_0   rg-tele-legacy   1024      Premium_LRS
vm-ml-test_OsDisk_1        rg-tele-ml       256       Premium_LRS
qa-db-data-02              rg-tele-qa       512       StandardSSD_LRS
```

For a full view across accounts, turn on **blob inventory**, which writes a daily or weekly CSV or Parquet report of every blob with its tier and size, and use Cost analysis grouped by meter to see which storage meters cost the most.

---

## 3. Blob Access Tiers

Azure Blob Storage has four access tiers. Cooler tiers store data for less but charge more to read it, and each has a minimum stay. Move a blob out early and you pay an early deletion charge for the remaining days.

| Tier | Use it for | Minimum stay | Reading the data |
|---|---|---|---|
| Hot | Data read or written often | None | Cheapest reads |
| Cool | Data read rarely, kept at least a month | 30 days | Online, higher read cost |
| Cold | Data read very rarely, kept at least a quarter | 90 days | Online, higher read cost again |
| Archive | Data kept for compliance and almost never read | 180 days | Offline; must be rehydrated first, which can take up to 15 hours at standard priority |

You can move a single blob by hand, which is useful for testing:

```bash
az storage blob set-tier --account-name stteleconsult --container-name recordings \
  --name 2026/02/14/consult-88231.mp4 --tier Cool --auth-mode login
```

Doing that for three million blobs is not a plan. That is what lifecycle management is for.

> **Note**
> 
> Archive is not available with every redundancy option, and a rehydrated blob is not readable until rehydration finishes. Check both before promising anyone a recording in five minutes.

---

## 4. Lifecycle Management Policies

A lifecycle management policy is a JSON rule set on the storage account. Azure runs it about once a day and moves or deletes blobs that match. Charvi's policy followed the recording's real life:

![Life of one consultation recording in two rows. Top row: day 0, upload to Hot. Day 30, move to Cool. Day 90, move to Cold, in yellow. Bottom row: day 180, move to Archive, in yellow. Day 1095, delete once the three year policy is met, in black.](../images/azure-storage-optimization/1796033884715-313600353.png)

*One rule set moves every recording through the tiers without a single script.*

```json
{
  "rules": [
    {
      "enabled": true,
      "name": "recordings-tiering",
      "type": "Lifecycle",
      "definition": {
        "filters": {
          "blobTypes": ["blockBlob"],
          "prefixMatch": ["recordings/"]
        },
        "actions": {
          "baseBlob": {
            "tierToCool": { "daysAfterModificationGreaterThan": 30 },
            "tierToCold": { "daysAfterModificationGreaterThan": 90 },
            "tierToArchive": { "daysAfterModificationGreaterThan": 180 },
            "delete": { "daysAfterModificationGreaterThan": 1095 }
          },
          "snapshot": {
            "delete": { "daysAfterCreationGreaterThan": 90 }
          },
          "version": {
            "delete": { "daysAfterCreationGreaterThan": 30 }
          }
        }
      }
    }
  ]
}
```

*policy.json. `prefixMatch` starts with the container name. Old snapshots and versions are cleaned up too.*

```bash
az storage account management-policy create \
  --account-name stteleconsult -g rg-tele-prod --policy @policy.json
```

*Applies the policy. It can take up to a day before the first run moves anything.*

For data where age is a poor guide, turn on last access time tracking and write rules on `daysAfterLastAccessTimeGreaterThan` instead, so a file that people still open stays Hot:

```bash
az storage account blob-service-properties update \
  --account-name stteleconsult -g rg-tele-prod --enable-last-access-tracking true
```

---

## 5. Redundancy: Pay Only for the Copies You Need

| Option | Copies and where | When it is worth it |
|---|---|---|
| LRS | 3 copies in one datacenter | Data you can rebuild, dev and test, caches |
| ZRS | 3 copies across availability zones in one region | Production data that must survive a zone failure |
| GRS / RA-GRS | LRS in the primary region plus 3 copies in the paired region | Data that must survive a regional disaster |
| GZRS / RA-GZRS | ZRS in the primary region plus 3 copies in a secondary region | The highest durability and availability needs |

Geo redundant options roughly double the copies you pay for. Charvi kept recordings on GRS because the compliance team wanted a second region, but moved the 40 TB of transcoding scratch data, which could be regenerated, to LRS:

```bash
az storage account update -n sttranscodescratch -g rg-tele-media --sku Standard_LRS
```

*Moving from GRS to LRS is a direct change. Moving the other way or into zone redundancy can need a conversion or migration.*

---

## 6. Managed Disks and Snapshots

Managed disks bill for their provisioned size and type, whether the VM uses 5% of the disk or 95%, and whether a VM exists at all. Every disk goes through the same quick decision:

![Decision for each managed disk, starting from a black node, managed disk found in the disk list. First question, attached to a VM? If no, ask needed again later? If yes, take an incremental snapshot then delete the disk, in yellow. If no, delete the disk after the owner signs off, in yellow. If the disk is attached, ask low IOPS on Premium? If yes, move it to Standard SSD while the VM is deallocated.](../images/azure-storage-optimization/1796033885508-737724953.png)

*Orphaned disks are the easiest money in any storage review.*

```bash
DISK_ID=$(az disk show -g rg-tele-legacy -n vm-api-old-01_DataDisk_0 --query id -o tsv)
az snapshot create -g rg-tele-legacy -n api-old-data-final \
  --source "$DISK_ID" --incremental true --sku Standard_LRS
az disk delete -g rg-tele-legacy -n vm-api-old-01_DataDisk_0 --yes
```

*Keep one incremental snapshot as a safety net, then delete the disk. Incremental snapshots bill only for the changed data since the last snapshot of the disk.*

For attached disks that are mostly idle, a cheaper type is often enough. The VM must be deallocated, and disks cannot be shrunk, only changed in type or grown:

```bash
az vm deallocate -g rg-tele-qa -n qa-db-01
az disk update -g rg-tele-qa -n qa-db-01_DataDisk_0 --sku StandardSSD_LRS
az vm start -g rg-tele-qa -n qa-db-01
```

Finally, switch nightly full snapshots to incremental ones and expire them. A simple rule is 14 daily snapshots and nothing older, or use Azure Backup, which manages retention for you.

---

## 7. Versions, Soft Delete and Reserved Capacity

- **Blob versioning:** keeps every overwritten version, and each version is billed. Expire old versions with the lifecycle `version` action, as in the policy above.
- **Soft delete:** protects against mistakes, but deleted data still bills during the retention window. 7 to 14 days is enough for most containers.
- **Reserved capacity:** for Blob Storage, commit to 100 TiB or 1 PiB blocks for 1 or 3 years. Buy it only after tiering, because the reservation is per tier and redundancy.

> 💡 **Why order matters**
> 
> If Charvi had reserved 180 TB of Hot GRS capacity first, the company would have paid a discounted price for data that belonged in Archive. Tier, clean and right size first. Commit to whatever is left.

---

## 8. Charvi's Cleanup, Step by Step

1. **Measure:** enabled blob inventory, counted blobs by tier, and listed every unattached disk and snapshot with its owner tag.
2. **Disks:** took incremental snapshots of 9 disks the owners wanted to keep and deleted all 61 orphaned disks.
3. **Snapshots:** switched the nightly job to incremental snapshots and kept only 14 days.
4. **Lifecycle:** applied the recordings policy, which moved about 150 TB out of Hot within the first week of runs.
5. **Redundancy:** moved scratch and log accounts that could be rebuilt from GRS to LRS.
6. **Guardrail:** added an Azure Policy that requires an owner tag on new disks so orphans can be traced in future.

The November storage line came to ₹2.1 lakh, down 62%, and doctors still opened recent recordings instantly from Hot.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: deleting a VM leaves its disks behind unless you chose to delete them, and they keep billing.
- Reality: Archive is cheapest to store but slow and costly to read, so it suits only data that is rarely needed.
- Reality: storage grows every month, so a small per GB saving compounds quickly.

**❌ Cons**

- Myth: deleting a VM deletes everything it used.
- Myth: everything old should go straight to Archive.
- Myth: storage is too cheap to be worth optimizing.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Moving data to Cool or Archive that is read daily | Read and rehydration charges exceed the savings | Use last access tracking or check read patterns first |
| Tiering data that is deleted soon after | Early deletion charges for the minimum stay | Delete directly or keep short lived data in Hot |
| Keeping full snapshots forever | Snapshot cost grows every night | Use incremental snapshots with a retention limit |
| GRS on rebuildable data | Paying for copies in another region you never need | Use LRS or ZRS for scratch, cache and test data |
| Versioning without a version rule | Every overwrite keeps a billed copy | Add a lifecycle rule that deletes old versions |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Compare Hot, Cool, Cold and Archive. | Storage vs access cost, minimum stay of 30, 90 and 180 days, Archive is offline and needs rehydration |
| How do you automate tiering? | Lifecycle management policy with filters and actions, last access time tracking |
| How do you find storage waste? | Blob inventory, unattached disks, old snapshots, versions, cost analysis by meter |
| LRS vs ZRS vs GRS? | Number and location of copies, what failure each survives, cost |
| Can you shrink a managed disk? | No; change its type or move data to a new smaller disk |

#### A weak answer and a strong one

> I would move all the old data to the Archive tier because it is the cheapest.

> I would first measure access patterns and find orphans: blob inventory by tier, unattached disks, old snapshots and versions. Then I write a lifecycle policy that follows how the data is really used, Hot to Cool to Cold to Archive, and deletes it when retention ends, keeping early deletion charges and rehydration time in mind. I match redundancy to how rebuildable the data is. In my last project that took storage from ₹5.6 lakh to ₹2.1 lakh a month.

The strong answer weighs access cost and minimum stays, not just the price per GB.

---

## 11. Try This Today

This fits in an Azure free account and costs almost nothing if you clean up the same day.

- **Create:** a storage account with `az storage account create -n <unique-name> -g rg-lab --sku Standard_LRS` and upload a few test files to a container called `logs`.
- **Tier by hand:** run `az storage blob set-tier` to move one blob to Cool and check its tier in the portal.
- **Write a policy:** adapt the JSON above with `prefixMatch` set to `logs/` and apply it with `az storage account management-policy create`.
- **Hunt orphans:** run the unattached disk query from section 2 against your own subscription.
- **Clean up:** `az group delete -n rg-lab --yes --no-wait`.

---

## 12. Key Takeaways

- Hot, Cool, Cold and Archive trade storage price against read cost, with minimum stays of 0, 30, 90 and 180 days.
- Lifecycle management policies move and delete blobs automatically, including snapshots and old versions.
- Match redundancy to how rebuildable the data is; geo copies roughly double what you pay for.
- Managed disks bill on provisioned size even when unattached, and they cannot be shrunk.
- Use incremental snapshots with a retention limit, and commit to reserved capacity only after tiering.
- Next up is **Database Cost Optimization**, which applies the same measure, reshape, then commit approach to Azure SQL, PostgreSQL and Cosmos DB.
