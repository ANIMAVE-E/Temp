# Migrate to Virtual Machines

*Google Cloud › Migration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-migrate-to-virtual-machines

Pari was the platform engineer at a logistics company in Gurugram that ran warehouses across North India. Everything ran on 46 virtual machines on VMware vSphere in a rented colocation rack in Noida: the warehouse management system, a PostgreSQL server, the rider app backend and a pile of small Windows and Linux utility servers. In September the landlord sent the renewal: ₹18 lakh for one more year. Management decided to move to Google Cloud in Mumbai instead, and gave Pari 90 days.

Pari's first try was the obvious one. Export the 280 GB warehouse VM as an OVF, upload it to Cloud Storage and import it. The upload took almost 7 hours over the office's 100 Mbps line, the VM had to stay switched off the whole time so the disk would not change, and when it finally booted on Compute Engine the network interface did not come up. Nine hours of downtime for one server, and 45 more to go. The warehouses ran 24 hours a day with about 1,200 riders on the app. Pari needed a way to copy disks while the VMs kept running, and switch each one over in minutes. That tool is Migrate to Virtual Machines.

![Map of this topic. At the top is Migrate to Virtual Machines. Below it are six parts in two rows: what it does, replicate, test and cut over. The lifecycle, sync, clone and cutover. Sources it reads, VMware, AWS and Azure. Pari's migration, 46 VMs in waves. The setup, connector and target project. And interview questions, what they really ask.](../images/gcp-migrate-to-virtual-machines/1796027280432-525510261.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Migrate to Virtual Machines Is

> 💡 **In one line**
> 
> Migrate to Virtual Machines is a Google Cloud service that copies running virtual machines from VMware, AWS or Azure into Compute Engine by replicating their disks in the background, lets you boot test copies, and then cuts each VM over with only a short shutdown at the end.

The service was earlier called **Migrate for Compute Engine**, and you will still see that name in old blog posts and Stack Overflow answers. Today it lives in the console under **Migrate to VMs**, and its API is `vmmigration.googleapis.com`.

The key idea is **replication before cutover**. The source VM keeps serving users while its disks are copied to Google Cloud. After the first full copy, only changed blocks are sent in later syncs. When you finally cut over, the service shuts down the source, sends the last few changes and creates the Compute Engine VM. Downtime is the length of that final step, not the length of the whole copy.

During cutover the service also **adapts** the operating system for Compute Engine. It installs the drivers and the Google guest environment the VM needs to boot and get a network, which is exactly the step that failed in Pari's manual import.

Google does not charge for Migrate to Virtual Machines itself. You pay for the Compute Engine resources it creates, such as the replica disks, snapshots, test clones and the final VMs.

---

## 2. Sources and Building Blocks

A migration is built from a few resources. Learning their names helps a lot, because the console, the API and error messages all use them.

| Resource | What it is | Pari's example |
|---|---|---|
| Source | Where VMs come from: a vCenter, an AWS account and region, or an Azure subscription and region | dc-noida, the vCenter in the colo rack |
| Migrate Connector | A small appliance (OVA) deployed inside vCenter that reads disks and sends data to Google Cloud. Needed only for VMware | One connector VM in the Noida cluster |
| Target project | A Google Cloud project registered as a place where migrated VMs can be created | logistics-prod in asia-south1 |
| Migrating VM | One source VM being replicated, with its target details such as name, machine type, zone and subnet | wms-app-01 |
| Group | A set of migrating VMs you move together as a wave | wave-1-utilities |
| Clone job and cutover job | A test copy of a VM, and the final switch | test-1 and cut-1 |

![Architecture of a migration from top to bottom: vCenter in Noida with 46 source VMs sends data to the Migrate Connector, an OVA that reads changed blocks. The connector sends data to the Migrate to VMs service in asia-south1, which keeps replica disks, highlighted in yellow. A grey AWS or Azure source also points at the service, with no connector needed. The service creates the final Compute Engine VM in the target project.](../images/gcp-migrate-to-virtual-machines/1796027284433-53679920.png)

*VMware sources go through a connector inside vCenter. AWS and Azure sources are read directly by the service.*

For VMware, the connector uses vSphere's **Changed Block Tracking** to find which disk blocks changed since the last sync. For AWS and Azure, you give the service credentials for the source account, and it reads the disks from the cloud side. In both cases nothing has to be installed inside the guest operating system.

Migrate to VMs can also **import a disk image** such as a VMDK or VHD file sitting in Cloud Storage and turn it into a Compute Engine image or disk. That suits a single appliance or an exported file, but it has no replication, so the source has to stay frozen while you copy it.

---

## 3. Setting Up: APIs, Target Project and Connector

Pari started with a host project for the migration and the production project as the target. First, enable the API in the host project.

```bash
gcloud config set project logistics-migration
gcloud services enable vmmigration.googleapis.com servicemanagement.googleapis.com servicecontrol.googleapis.com iam.googleapis.com compute.googleapis.com
```

*Enable Migrate to VMs and the services it depends on in the host project.*

Next, register the production project as a target project. You can click this in the console under Migrate to VMs, Target projects, or call the API. The API calls below use an access token from your own `gcloud` login.

```bash
TOKEN=$(gcloud auth print-access-token)
API=https://vmmigration.googleapis.com/v1/projects/logistics-migration/locations
curl -s -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "$API/global/targetProjects?targetProjectId=logistics-prod" \
  -d '{"project": "projects/logistics-prod"}'
```

*Target projects are global. Sources and migrating VMs live in a region.*

Then the connector. Pari downloaded the Migrate Connector OVA from the console and deployed it in vCenter like any other appliance, gave it the CPU, memory and disk the docs list for the connector, and allowed outbound HTTPS to Google Cloud. After it booted, Pari connected to it over SSH as the `admin` user and ran the registration command.

```bash
ssh admin@10.20.0.40
m2vm register
```

*m2vm register asks for the project, region, source name and vCenter details, then creates the source and links the connector to it.*

> **Note**
> 
> The connector only needs outbound traffic on port 443. No inbound firewall rule from the internet into the colo network is required, which made the network team in Noida much happier.

---

## 4. Onboarding a VM and Its Target Details

Once the source is connected, the console lists every VM in vCenter. You pick a VM, and it becomes a **migrating VM**. You then fill in its target details: what the Compute Engine VM should look like after cutover.

```json
{
  "sourceVmId": "vm-1042",
  "displayName": "wms-app-01",
  "computeEngineTargetDefaults": {
    "vmName": "wms-app-01",
    "targetProject": "projects/logistics-migration/locations/global/targetProjects/logistics-prod",
    "zone": "asia-south1-a",
    "machineType": "n2-standard-8",
    "diskType": "COMPUTE_ENGINE_DISK_TYPE_BALANCED",
    "networkInterfaces": [
      {
        "network": "projects/logistics-prod/global/networks/prod-vpc",
        "subnetwork": "projects/logistics-prod/regions/asia-south1/subnetworks/app-subnet",
        "internalIp": "10.40.1.21"
      }
    ],
    "labels": {"wave": "2", "app": "wms"}
  }
}
```

*target.json: the shape of the Compute Engine VM that cutover will create.*

- **sourceVmId:** the ID vCenter uses for the VM. For AWS it is the EC2 instance ID, such as `i-0a1b2c3d4e5f67890`.
- **machineType:** the size on Compute Engine. Pick from real usage, not from the old VMware allocation.
- **diskType:** balanced persistent disk is a sensible default; SSD for the database server.
- **internalIp:** a fixed internal IP so other servers and firewall rules keep working after the move.

```bash
curl -s -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "$API/asia-south1/sources/dc-noida/migratingVms?migratingVmId=wms-app-01" \
  -d @target.json
curl -s -X POST \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  "$API/asia-south1/sources/dc-noida/migratingVms/wms-app-01:startMigration" \
  -d '{}'
```

*Create the migrating VM, then start replication. Both calls return a long running operation.*

---

## 5. The Migration Lifecycle

Every migrating VM walks through the same steps. Knowing the order is the heart of this topic and a favourite interview question.

![Lifecycle of one migrating VM in two rows. First row, left to right: onboard, add the VM and set the target. First sync, a full disk copy. Incremental syncs, changed blocks only, highlighted in yellow. The flow continues to the second row: test clone, a VM from the latest sync. Cut over, stop the source and do a final sync, highlighted in yellow. Finalize, clean up replica data, shown as the black final outcome.](../images/gcp-migrate-to-virtual-machines/1796027285521-635171552.png)

*Replication runs for days while users keep working. Downtime happens only in the cut over step.*

1. **First sync:** the whole disk is copied once. For the 280 GB warehouse VM this took most of a night, with the VM running normally.
2. **Incremental syncs:** on a schedule you can tune, only changed blocks are sent. These usually finish in minutes.
3. **Test clone:** creates a Compute Engine VM from the latest synced data. The source keeps running and replication keeps going. Put test clones in an isolated test subnet so they do not clash with production.
4. **Cut over:** the service shuts down the source VM, runs one last sync, adapts the OS and creates the final VM from your target details.
5. **Finalize:** once you are happy, finalizing deletes the replication data, so you stop paying for replica storage. After this there is no going back through the service.

You can watch the state of every VM from the API. On Pari's project the listing looked like this; your names and times will differ.

```bash
curl -s -H "Authorization: Bearer $TOKEN" \
  "$API/asia-south1/sources/dc-noida/migratingVms" \
  | jq -r '.migratingVms[] | [.displayName, .state, .lastSync.lastSyncTime] | @tsv'
```

```plaintext
util-dns-01   CUTOVER   2026-11-18T21:14:09Z
wms-app-01    ACTIVE    2026-11-24T10:02:51Z
wms-db-01     ACTIVE    2026-11-24T09:58:30Z
rider-api-01  FIRST_SYNC
bi-report-01  PAUSED    2026-11-22T16:40:12Z
```

| State | Meaning |
|---|---|
| PENDING, READY | Onboarded but replication has not started |
| FIRST_SYNC | The first full copy of the disks is running |
| ACTIVE | Replicating with incremental syncs; test clones are allowed |
| PAUSED | Replication paused, for example during a busy sale week |
| CUTTING_OVER, CUTOVER | Cutover is running, then done |
| FINALIZED | Replica data removed; the migration is complete |

---

## 6. Pari's Migration, Replayed Properly

With the service in place, Pari planned the 46 VMs in four waves using groups. Small utility servers went first to build confidence, and the database went last.

1. **Size first:** used vCenter usage data to shrink most VMs. Many had 8 vCPUs and used under 20% of them.
2. **Onboard a wave:** added 12 VMs to the group wave-1-utilities and started replication on Friday evening.
3. **Test clone everything:** booted test clones in an isolated subnet on Monday. One Linux VM would not mount its data disk because `/etc/fstab` used `/dev/sdb1` instead of a UUID; Pari fixed the source VM and re synced.
4. **Cut over in a window:** Tuesday from 2 AM to 4 AM, the slowest hours for the warehouses. Each VM was down for 10 to 20 minutes.
5. **Verify and switch DNS:** health checks, logins and a short smoke test for each app, then Cloud DNS records pointed at the new IPs.
6. **Finalize after a week:** once the new VMs were stable, Pari finalized the wave and powered off the old VMs in vCenter.

> 💡 **What changed**
> 
> The data still had to cross the same 100 Mbps line. What changed was when it crossed. Replication moved hundreds of GB in the background over several days, so the cutover only carried the last few minutes of changes. Pari finished all four waves in seven weeks and the colo lease was not renewed.

---

## 7. Migrate to VMs Compared With Other Ways to Move a VM

|  | Migrate to Virtual Machines | Disk image import | Rebuild with Terraform and config tools |
|---|---|---|---|
| Source keeps running during copy | Yes, with incremental syncs | No, the disk must be frozen | Yes, you build a new server |
| Downtime | Minutes per VM at cutover | Hours, as long as the upload | Depends on data migration |
| OS adaptation for Compute Engine | Done automatically | Done automatically for supported images | Not needed, fresh image |
| Test before switching | Test clones from live replicas | Boot the imported image | Full testing of the new build |
| Best for | Lift and shift of many VMs | One off appliances and exported files | Apps worth modernising |

Migrate to VMs is a lift and shift tool. It moves a server as it is. If an app is a good fit for containers or managed services, rebuilding it may be the better long term choice, and the next topics in this module come back to that decision.

---

## 8. Common Myths

**✅ Pros**

- Reality: source VMs keep running during replication; only cutover needs a short shutdown.
- Reality: nothing is installed inside the guest OS; VMware uses a connector in vCenter.
- Reality: the service is free, but replica disks, snapshots and test clones cost money until you finalize.
- Reality: test clones exist so you can find boot and app problems before the real cutover.

**❌ Cons**

- Myth: you must switch off every VM for the whole migration.
- Myth: you need to install an agent on every server you migrate.
- Myth: because the service is free, a slow migration costs nothing.
- Myth: if replication succeeds, the VM will surely work on Compute Engine.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying VMware sizes as they are | You pay for idle vCPUs and RAM every month | Right size from real usage before cutover |
| Skipping test clones | Boot or mount problems appear during the real cutover | Test clone every VM in an isolated subnet |
| Test clones in the production subnet | Duplicate hostnames and two apps writing to one database | Use a separate test VPC or subnet |
| Disk names like /dev/sdb1 in fstab | Data disks fail to mount after the move | Mount by UUID or label |
| Never finalizing | Replica storage keeps billing for months | Finalize once the new VM is stable |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Migrate to Virtual Machines? | Replicates VMware, AWS and Azure VMs into Compute Engine, with test clones and short cutover |
| Why is downtime low? | Background replication with incremental syncs; only the final sync happens with the source down |
| What is a test clone? | A Compute Engine VM from the latest replica, created without stopping the source or replication |
| What happens at cutover? | Source shut down, final sync, OS adaptation, target VM created from the target details |
| Why finalize? | Deletes replica data and stops its cost; it ends the migration for that VM |

#### A weak answer and a strong one

> We exported the VMs and imported them into Google Cloud, it worked fine.

> We moved 46 VMware VMs with Migrate to Virtual Machines. A Migrate Connector in vCenter replicated disks to asia-south1 while the VMs kept running. We test cloned every VM in an isolated subnet, which caught an fstab problem, then cut over in waves at 2 AM with 10 to 20 minutes of downtime per VM, and finalized a week later to stop replica costs.

The strong answer names the pieces, explains why downtime was short, shows testing and ends with cleanup. That is what an interviewer wants to hear from someone who has actually done it.

---

## 11. Try This Today

You do not need a VMware lab to learn the moving parts. This takes about 30 minutes on a free trial or free tier project, and costs nothing as long as you do not create migrating VMs.

- **Enable the API:** run the `gcloud services enable vmmigration.googleapis.com` command from section 3 in a test project.
- **Explore the console:** open Compute Engine, then Migrate to VMs, and look at the Sources, Target projects and Migrating VMs tabs.
- **Register a target project:** add your own project as a target project, then list it with a GET call to `$API/global/targetProjects`.
- **Write a wave plan:** take five servers you know, and write down for each one the machine type, disk type, subnet, internal IP and the order you would cut them over.

---

## 12. Key Takeaways

- Migrate to Virtual Machines copies VMware, AWS and Azure VMs into Compute Engine while they keep running.
- VMware sources use a Migrate Connector in vCenter; nothing is installed inside the guest OS.
- The lifecycle is onboard, first sync, incremental syncs, test clone, cut over, finalize.
- Downtime is only the cutover: source shutdown, final sync and OS adaptation.
- Right size, test clone in an isolated subnet, and finalize to stop replica costs.
- Next up is **Database Migration Service**, which moves live databases into Cloud SQL and AlloyDB with continuous replication and a short cutover.
