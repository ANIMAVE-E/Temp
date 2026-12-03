# VM Migration

*Azure › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/azure-vm-migration

Aadhya was the IT lead at an auto parts manufacturer in Oragadam, near Chennai. The plant ran on 42 virtual machines spread across three seven year old VMware ESXi hosts, and the hardware support contract ended in four months. Replacing the hosts would cost about ₹38 lakh. The management team chose Azure instead, and Aadhya had to move all 42 servers without stopping the production line for more than an hour at a time.

Aadhya started with the ERP application server, a RHEL 8 VM with a 200 GB disk. The plan looked simple: export the disk, convert it, upload it, boot it. The upload alone took nine hours over the 300 Mbps line. When the VM finally started in Azure, it dropped into an emergency shell because the storage driver Azure needs was not in the boot image. Fixing it took the rest of the weekend. One VM done, 41 to go, and the deadline had not moved. Aadhya needed a method that scaled.

![Map of this topic. A black header node reads VM Migration and points to six parts. Ways to move a VM, Azure Migrate, Site Recovery and VHD upload, in yellow. Test then migrate with Az.Migrate PowerShell, in yellow. Agentless replication, snapshots and changed blocks. Manual VHD upload, Aadhya's lost weekend. Prepare the VM, drivers, agent and DHCP. And interview questions, what they really ask, in grey.](../images/azure-vm-migration/1796034521997-181188872.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What VM Migration Means

> 💡 **In one line**
> 
> VM migration is moving a whole server, with its operating system, disks, apps and settings, from VMware, Hyper-V, physical hardware or another cloud into an Azure virtual machine, usually by replicating its disks to Azure and then switching over with a short planned downtime.

This is the lift and shift path. You do not rewrite the app or change the database. You move the server as it is, which makes it the fastest way to leave a data centre. The app still behaves the same, so testing is mostly about whether it boots, talks to the network and reaches its dependencies.

The hard parts are rarely the copy. They are drivers the old hypervisor did not need, hard coded IP addresses, dependencies between servers that nobody wrote down, and the order in which servers move.

---

## 2. Ways to Move a VM to Azure

| Method | Best for | How it works |
|---|---|---|
| Azure Migrate, agentless | VMware VMs managed by vCenter | An appliance uses VMware snapshots and changed block tracking; no agent inside the VM |
| Azure Migrate, Hyper-V | Hyper-V VMs | Providers on the Hyper-V hosts replicate the disks; nothing inside the guest |
| Azure Migrate, agent based | Physical servers, other clouds, VMware when agentless does not fit | A Mobility service agent in each server sends writes to a replication appliance |
| Azure Site Recovery | Azure VMs moving between regions, and disaster recovery | Continuous replication with failover to the other region |
| Manual VHD upload | One off servers or custom images | Convert the disk to a fixed VHD, upload it as a managed disk, attach to a new VM |

Azure Migrate is the hub for on premises moves. Its **Discovery and assessment** tool finds servers and recommends sizes, and its **Migration and modernization** tool replicates and migrates them. Replication for each server is free for the first 180 days in the Migration and modernization tool, though you still pay for the storage and compute it creates.

---

## 3. How Agentless Replication Works

![Flow from top to bottom. VMware VMs managed by vCenter feed the Azure Migrate appliance, in yellow, which uses snapshots and changed blocks. The appliance writes to replica managed disks in your target region. From the replica disks two paths branch: a test migration into an isolated virtual network, in yellow, and the migration to a production Azure VM, in black.](../images/azure-vm-migration/1796034523098-497641652.png)

*The source VM keeps running the whole time. Only the final migration stops it.*

- **The appliance:** a VM you deploy in your VMware environment from an OVA template. It connects to vCenter, discovers VMs and handles replication.
- **Initial replication:** the appliance takes a VMware snapshot and copies every used block of the disks to Azure.
- **Delta cycles:** after that, changed block tracking finds only the blocks that changed since the last cycle, and the appliance sends just those. Cycles repeat on a schedule, roughly hourly once the first copy is done.
- **Replica disks:** managed disks in your target subscription and region. Test migration and migration both create VMs from these.

This is the opposite of Aadhya's manual path. The 200 GB copy still takes hours, but it happens in the background while the plant works. On migration day only the last few minutes of changes have to move.

---

## 4. Prepare the VM Before It Moves

Azure runs VMs on Hyper-V, so a guest from VMware needs Hyper-V drivers to find its disk and network. For supported operating systems, Azure Migrate makes many of these changes for you during migration. Check them anyway on older or custom builds, and always for the manual path.

| Check | Linux | Windows |
|---|---|---|
| Boot and storage drivers | hv_vmbus, hv_storvsc and hv_netvsc in the initramfs | Built in on supported versions |
| Azure agent | Azure Linux Agent (waagent) installed | Azure VM Agent installed |
| Networking | DHCP on the primary interface, no hard coded MAC address | DHCP, and RDP enabled with the firewall allowing it |
| Disks | Mount by UUID in /etc/fstab, not by device name | SAN policy set to OnlineAll so data disks come online |
| Boot type | Generation 1 for BIOS, Generation 2 for UEFI | Same rule |

This check on a RHEL server would have saved Aadhya's weekend.

```bash
sudo lsinitrd | grep -E 'hv_(vmbus|storvsc|netvsc)'
```

*`lsinitrd` lists what is inside the current initramfs on RHEL family systems. On Ubuntu and Debian use `lsinitramfs /boot/initrd.img-$(uname -r)`.*

On the ERP server it printed nothing, because the image had been built in host only mode for VMware. The fix is to tell dracut to include the drivers and rebuild the image.

```bash
echo 'add_drivers+=" hv_vmbus hv_netvsc hv_storvsc "' | sudo tee /etc/dracut.conf.d/hyperv.conf
sudo dracut -f -v
```

*Tell dracut to always include the Hyper-V drivers, then rebuild the initramfs for the running kernel.*

Running the `lsinitrd` check again on that RHEL 8 server now shows lines like these; your kernel version will differ.

```plaintext
-rw-r--r--   1 root     root        44912 Oct 14 09:12 usr/lib/modules/4.18.0-553.el8_10.x86_64/kernel/drivers/hv/hv_vmbus.ko.xz
-rw-r--r--   1 root     root        21480 Oct 14 09:12 usr/lib/modules/4.18.0-553.el8_10.x86_64/kernel/drivers/net/hyperv/hv_netvsc.ko.xz
-rw-r--r--   1 root     root        13860 Oct 14 09:12 usr/lib/modules/4.18.0-553.el8_10.x86_64/kernel/drivers/scsi/hv_storvsc.ko.xz
```

---

## 5. Replicate, Test Migrate, Then Migrate

![Six steps across two rows. Top row from left to right: Discover, the appliance finds VMs. Assess, size, readiness and cost, in yellow. Replicate, initial copy then deltas. An arrow drops to the second row: Test migrate, boot a copy and check apps, in yellow. Migrate, final sync with the source off. Complete, stop replication and tidy up, in black.](../images/azure-vm-migration/1796034524143-937980846.png)

*Test migration is the step that makes the real night boring.*

Most teams start replication from the portal, choosing the target region, resource group, virtual network, VM size and disk type for each server. Once servers are replicating, the Az.Migrate PowerShell module is handy for running tests and migrations across a wave.

```powershell
$rep = Get-AzMigrateServerReplication -ProjectName "migrate-oragadam" `
  -ResourceGroupName "rg-migrate" -MachineName "erp-app01"
$rep.MigrationState
$rep.MigrationStateDescription
```

*Check that the server is replicating and ready before you test it.*

```plaintext
Replicating
Ready to migrate
```

```powershell
$testNet = Get-AzVirtualNetwork -Name "vnet-migrate-test" -ResourceGroupName "rg-migrate"
Start-AzMigrateTestMigration -InputObject $rep -TestNetworkID $testNet.Id
```

*A test migration boots a copy from the replica disks in an isolated network. The source VM is untouched and replication continues.*

After checking the app in the test copy, clean it up with `Start-AzMigrateTestMigrationCleanup -InputObject $rep`. When the real window arrives, migrate and let Azure Migrate shut down the source first so the final sync is consistent.

```powershell
Start-AzMigrateServerMigration -InputObject $rep -TurnOffSourceServer
```

*Shuts down the source VM, replicates the last changes and creates the production Azure VM.*

---

## 6. The Manual Path: Uploading a VHD

Sometimes you only have a disk file, for example an appliance from a vendor or a VM on an unsupported platform. Azure managed disks accept a **fixed size VHD** whose virtual size is a whole number of MiB. Here is the path Aadhya used for that first server, done correctly.

```bash
qemu-img convert -f vmdk -O raw erp-app01.vmdk erp-app01.raw
qemu-img resize -f raw erp-app01.raw 200G
qemu-img convert -f raw -O vpc -o subformat=fixed,force_size erp-app01.raw erp-app01.vhd
SIZE=$(wc -c < erp-app01.vhd)

az disk create -g rg-erp -n erp-app01-os -l centralindia \
  --upload-type Upload --upload-size-bytes "$SIZE" \
  --sku Premium_LRS --os-type Linux --hyper-v-generation V1

SAS=$(az disk grant-access -g rg-erp -n erp-app01-os \
  --access-level Write --duration-in-seconds 86400 --query accessSas -o tsv)
azcopy copy erp-app01.vhd "$SAS" --blob-type PageBlob
az disk revoke-access -g rg-erp -n erp-app01-os

az vm create -g rg-erp -n erp-app01 --attach-os-disk erp-app01-os \
  --os-type linux --size Standard_D4s_v5 \
  --vnet-name vnet-prod --subnet snet-app --public-ip-address ""
```

*Convert to raw, round the size to whole GiB, write a fixed VHD, create an empty upload disk of exactly that size, push the bytes with AzCopy, close access and boot a VM from the disk.*

The output of `wc -c` shows the 512 byte VHD footer on top of the 200 GiB disk, which is exactly what `--upload-size-bytes` expects.

```plaintext
214748365312
```

> **Note**
> 
> This path works, but it is a single, offline copy. The VM is down from export until the new VM boots. For anything more than a handful of servers, replication with Azure Migrate wins.

---

## 7. Aadhya's Waves

Aadhya redid the plan around Azure Migrate. The appliance discovered all 42 VMs in an afternoon, and the dependency analysis showed which servers talked to each other, so they could move together.

1. **Week 1:** appliance deployed, assessment run, 42 VMs grouped into four waves by dependency. Drivers checked on every Linux VM.
2. **Wave 1:** 8 low risk servers such as the intranet and print servers, to prove the process.
3. **Waves 2 and 3:** 26 servers, each with a test migration on a weekday and the real migration on Sunday morning.
4. **Wave 4:** the ERP app and its 7 related servers together, after two test migrations.
5. **After each wave:** replication completed, source VMs kept powered off for two weeks, then removed.

Downtime per server ranged from 20 to 40 minutes, almost all of it in application checks. The ERP wave was done in 52 minutes on a Sunday when the line was off. The whole move took three weeks, not the four months Aadhya had feared after that first weekend.

> 💡 **What changed**
> 
> The servers did not change, and the link was the same 300 Mbps. What changed was that copying happened in the background, every server was tested in Azure before its real night, and servers that depended on each other moved together.

---

## 8. Common Myths

**✅ Pros**

- Reality: replication runs while the source keeps working; downtime is only the final sync and checks.
- Reality: a test migration boots a real copy in an isolated network without touching the source.
- Reality: lift and shift is a valid first step; you can modernise once you are out of the data centre.
- Reality: the Azure VM size should come from the assessment's performance data, not the old allocation.

**❌ Cons**

- Myth: a VM is offline for as long as its disks take to copy.
- Myth: you cannot test a migrated server without risking production.
- Myth: moving VMs as they are is always a waste of the cloud.
- Myth: give each Azure VM the same CPU and RAM it had on VMware.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping driver checks on Linux | VM boots into an emergency shell in Azure | Confirm hv_storvsc and friends are in the initramfs |
| Hard coded IPs and MAC addresses | No network after boot | Use DHCP inside the guest and set static IPs on the Azure NIC |
| Moving dependent servers separately | App breaks across the VPN for days | Group servers by dependency into the same wave |
| No test migration | Surprises on the real night | Test migrate every server into an isolated network first |
| Uploading a dynamic VHD | Disk upload or VM creation fails | Convert to a fixed VHD with a whole MiB size |
| Deleting the source straight away | No rollback if something appears later | Keep the source powered off for a couple of weeks |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does agentless VMware migration work? | Appliance, VMware snapshots, changed block tracking, initial copy then delta cycles into managed disks |
| Agentless vs agent based? | Agentless for vCenter VMs; agent based with the Mobility service for physical servers and other clouds |
| Why run a test migration? | Boots a copy in an isolated network, proves the app works, source and replication untouched |
| A migrated Linux VM will not boot. What do you check? | Hyper-V drivers in the initramfs, fstab by UUID, boot diagnostics and serial console |
| How do you plan the order? | Dependency analysis, waves of related servers, low risk first |

#### A weak answer and a strong one

> I would export the VM from VMware and upload the disk to Azure, then create a VM from it.

> For 42 vCenter VMs I would use Azure Migrate agentless: the appliance discovers and assesses, replication copies disks in the background with changed block tracking, and every server gets a test migration in an isolated network. I group servers by dependency into waves and migrate with the source shut down for a consistent final sync. We did exactly that and moved 42 servers in three weeks with under an hour of downtime per server.

The strong answer names the mechanism, explains how risk is reduced and ends with numbers the interviewer can ask about.

---

## 11. Try This Today

Practise the manual path end to end with a small Linux VM, using your Azure free account.

- **Build a source:** create a small Ubuntu Server VM in VirtualBox or Hyper-V on your laptop with an 8 GB disk.
- **Check drivers:** run `lsinitramfs /boot/initrd.img-$(uname -r) | grep hv_`, install `walinuxagent`, and make sure the network uses DHCP.
- **Convert and upload:** follow section 6 with an 8G size, a small Premium SSD covered by the free account's managed disk allowance, and a B1s VM size.
- **Debug it:** if it does not boot, open **Boot diagnostics** and **Serial console** on the VM in the portal and read the boot log.
- **Clean up:** delete the resource group when you are done.

---

## 12. Key Takeaways

- VM migration moves whole servers to Azure as they are, usually by replicating disks and then switching over.
- Azure Migrate agentless replication uses snapshots and changed block tracking so copies run in the background.
- Linux guests need Hyper-V drivers in the initramfs, DHCP networking and the Azure Linux Agent.
- Test migrate every server into an isolated network, group dependent servers into waves, and keep sources for rollback.
- The manual VHD path needs a fixed VHD with a whole MiB size and suits only a few servers.
- Next up is **Application Migration**, which looks at moving the apps themselves, including their configuration, dependencies and the choice between lift and shift and modernising.
