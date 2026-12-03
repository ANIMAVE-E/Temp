# Local SSD

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-local-ssd

Kartik was the only platform engineer at a regional OTT startup in Hyderabad that streams Telugu and Tamil shows. Every night at 11 PM, six Compute Engine VMs picked up around 1,400 new episodes and trailers from Cloud Storage and transcoded each one into four resolutions with ffmpeg. The app team needed everything ready by 6 AM, when morning viewers in Vijayawada and Chennai opened the app.

The batch was taking 6 hours and 40 minutes. On bad nights it finished at 5:55 AM, and twice it missed the deadline. Kartik ran `iostat` during a run and saw the CPUs sitting at 45% while the 500 GB pd-balanced scratch disk on each VM was pinned at its IOPS limit. ffmpeg was not slow. It was waiting for the disk. Making the Persistent Disks bigger would raise the limit a little, but the bill would climb for space nobody needed. A senior engineer on a call said one line: "Scratch files do not need to survive. Put them on Local SSD."

That advice was right, and it also nearly cost Kartik a night of work, because Local SSD behaves very differently from every other disk on Google Cloud. This lesson follows what Kartik learned.

![Map of this topic. A black header node named Local SSD points to six parts. What it is, flash inside the host. Create and mount, with gcloud, mdadm and fstab. When data survives, reboot yes, stop no. Speed and design, fio numbers and the scratch pattern. Compared with disks, Persistent Disk, Hyperdisk and RAM. And interview questions, what they really ask.](../images/gcp-local-ssd/1796034448391-8193136.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Local SSD Actually Is

> 💡 **In one line**
> 
> Local SSD is flash storage physically attached to the server that hosts your Compute Engine VM, giving very high IOPS and very low latency, but its data is temporary and disappears when the VM is stopped, deleted or loses its host.

Most disks on Google Cloud, such as Persistent Disk and Hyperdisk, live in a separate storage system. Your VM reaches them over Google's network, and the data is replicated, so it survives the VM. **Local SSD** is different. The drive sits inside the same physical machine as your VM, connected over PCIe. There is no network hop, so reads and writes are much faster.

The price of that speed is durability. The Local SSD belongs to the host, not to your VM. If your VM leaves that host in a way that is not a live migration, the data stays behind and is wiped. That is why Google calls it ephemeral storage and why you can never take a snapshot of it.

- **Size:** on series like N2, N2D and C2, each Local SSD disk is a fixed 375 GiB. You add several disks to get more space.
- **Bundled shapes:** newer series such as C3 and C3D offer `-lssd` machine types, where the number of Local SSD disks is fixed by the shape you pick.
- **Interface:** NVMe or SCSI. NVMe is faster and is the only choice on newer series.
- **Create time only:** you add Local SSD when you create the VM. You cannot attach one to a running VM later.

#### Where it sits

Kartik's new design kept the boot disk on Persistent Disk, put scratch work on two Local SSD disks, and sent every finished file to Cloud Storage. The Local SSD only ever holds work in progress.

![Architecture inside a dashed box that stands for one physical host. Inside the box, the VM transcode-01, an n2-standard-16, writes to Local SSD x2, NVMe on the same machine, highlighted in yellow, over an arrow labelled same physical host. Outside the box, an arrow labelled network leads to a Persistent Disk, the boot disk reached over the network. From the Local SSD, finished files are copied to Cloud Storage, shown in black, where the finished files live.](../images/gcp-local-ssd/1796034449061-270978174.png)

*Fast scratch inside the host, durable storage outside it.*

---

## 2. When Local SSD Data Survives and When It Does Not

![Decision diagram. A black node, something happens to the VM, branches into two dashed groups. The arrow labelled data kept leads to a group holding guest reboot, such as sudo reboot, and live migration during host maintenance. The arrow labelled data gone leads to a yellow group holding stop or suspend with the default behaviour, and delete or Spot preemption, where the disks are released.](../images/gcp-local-ssd/1796034449710-40108358.png)

*If the VM stays on its host or moves by live migration, the data stays. Otherwise plan for it to vanish.*

| Event | Local SSD data | Why |
|---|---|---|
| Reboot from inside the guest | Kept | The VM never leaves the host |
| Live migration for host maintenance | Kept | Compute Engine copies the Local SSD data to the new host |
| Stop or suspend (default) | Lost | The VM releases its host, so the disks are wiped |
| Stop with `--discard-local-ssd=false` | Preserved | Data is saved to persistent storage first, which takes extra time and costs extra |
| Delete the VM | Lost | The disks are released and erased |
| Spot VM preemption | Lost | Preemption stops the VM |
| Host hardware failure | Can be lost | The drive itself may be gone |

Kartik learned this the hard way. In week one, a finance driven instance schedule stopped all six VMs at 4 AM to save money. The batch was still running. Around 380 half finished episodes vanished from `/mnt/scratch`, and the team had to rerun them in the morning.

---

## 3. Creating a VM With Local SSD

You ask for Local SSD with one `--local-ssd` flag per disk. This creates Kartik's transcoding VM in Mumbai with two NVMe disks, 750 GiB in total.

```bash
gcloud compute instances create transcode-01 \
  --zone=asia-south1-a \
  --machine-type=n2-standard-16 \
  --image-family=ubuntu-2404-lts-amd64 \
  --image-project=ubuntu-os-cloud \
  --boot-disk-size=50GB \
  --local-ssd=interface=NVME \
  --local-ssd=interface=NVME \
  --metadata-from-file=startup-script=setup-scratch.sh
```

*Each `--local-ssd` flag adds one 375 GiB disk. The startup script, shown in the next section, prepares the disks on every boot.*

On a C3 machine you would instead pick a shape like `c3-standard-22-lssd`, and the Local SSD comes with it. Each machine type allows only certain disk counts, so check the series page first.

Once the VM is up, SSH in and look at the disks. On an Ubuntu 24.04 VM with this setup, the output looks like this; your names can differ on other series.

```bash
lsblk -d -o NAME,SIZE,TYPE
ls -l /dev/disk/by-id/ | grep google-local
```

```plaintext
NAME     SIZE TYPE
sda       50G disk
nvme0n1  375G disk
nvme0n2  375G disk
lrwxrwxrwx 1 root root 13 Nov 30 23:02 google-local-nvme-ssd-0 -> ../../nvme0n1
lrwxrwxrwx 1 root root 13 Nov 30 23:02 google-local-nvme-ssd-1 -> ../../nvme0n2
```

The disks arrive raw, with no file system. Always refer to them through the stable `/dev/disk/by-id/google-local-nvme-ssd-*` names rather than `nvme0n1`, because raw device names can change between machine series.

---

## 4. Striping and Mounting the Disks

Two disks are more useful as one fast volume. Kartik used RAID 0 with `mdadm`, which stripes writes across both disks, so capacity and IOPS add up. RAID 0 has no redundancy, but that does not matter here: if one Local SSD goes, the data is temporary anyway.

```bash
#!/usr/bin/env bash
set -euo pipefail

mount_point=/mnt/scratch

if mountpoint -q "$mount_point"; then
  exit 0
fi

mapfile -t disks < <(find /dev/disk/by-id -name 'google-local-nvme-ssd-*' | sort)
if [ "${#disks[@]}" -eq 0 ]; then
  echo "no Local SSD found" >&2
  exit 1
fi

command -v mdadm >/dev/null || { apt-get update -y && apt-get install -y mdadm; }

mdadm --create /dev/md0 --level=0 --raid-devices="${#disks[@]}" "${disks[@]}" --run
mkfs.ext4 -F /dev/md0
mkdir -p "$mount_point"
mount -o discard,defaults /dev/md0 "$mount_point"
chmod a+w "$mount_point"

uuid=$(blkid -s UUID -o value /dev/md0)
sed -i "\#[[:space:]]${mount_point}[[:space:]]#d" /etc/fstab
echo "UUID=$uuid $mount_point ext4 discard,defaults,nofail 0 2" >> /etc/fstab
```

*setup-scratch.sh runs as root on every boot. After a reboot the mount already exists and the script exits. After a stop and start the disks are blank, so it builds a fresh array.*

- **mountpoint -q:** makes the script safe to run on every boot. If the array survived a reboot and fstab already mounted it, nothing is touched.
- **discard:** passes TRIM to the SSDs so they keep their write speed as files are deleted.
- **nofail in fstab:** lets the VM finish booting even when the array does not exist yet, such as after a stop and start. Without it the VM can hang at boot.
- **Mount by UUID:** after a reboot the array may come back as `/dev/md127`, so the UUID keeps the mount working.

---

## 5. Measuring the Speed With fio

Kartik did not trust the brochure, so the team measured both disks with `fio`, a standard Linux disk benchmark. The test does 4 KiB random reads with direct I/O, which skips the page cache and hits the disk itself.

```bash
sudo apt-get install -y fio
sudo fio --name=randread --filename=/mnt/scratch/fio.test --size=10G \
  --rw=randread --bs=4k --iodepth=64 --ioengine=libaio --direct=1 \
  --numjobs=4 --runtime=60 --time_based --group_reporting
```

*Run the same command with the filename pointed at the old Persistent Disk mount to compare.*

These are trimmed results from Kartik's n2-standard-16 in asia-south1. The first line is the 500 GB pd-balanced disk, the second is the two disk Local SSD array. Your numbers will differ with machine type and disk count.

```plaintext
pd-balanced 500 GB:
  read: IOPS=5998, BW=23.4MiB/s (24.6MB/s)(1406MiB/60001msec)

Local SSD x2, RAID 0:
  read: IOPS=338k, BW=1320MiB/s (1384MB/s)(77.3GiB/60001msec)
```

That is more than fifty times the random read IOPS on the same VM. Latency drops in the same way, because there is no network trip for each I/O.

---

## 6. Local SSD Compared With Other Storage

|  | Local SSD | Persistent Disk (pd-balanced, pd-ssd) | Hyperdisk | RAM disk (tmpfs) |
|---|---|---|---|---|
| Where it lives | Inside the host | Network attached, replicated | Network attached, replicated | VM memory |
| Survives stop | No by default | Yes | Yes | No |
| Survives guest reboot | Yes | Yes | Yes | No |
| Snapshots | Not supported | Supported | Supported | Not supported |
| Resize later | No, fixed at create | Yes, grow online | Yes, and tune performance | Limited by RAM |
| Typical use | Scratch, caches, shuffle, temp DB files | Boot disks, app data | Databases needing tuned IOPS | Tiny, very hot temp files |

Good fits for Local SSD are media transcoding, Spark and Dataproc shuffle space, build caches, ML training data that is copied from Cloud Storage at start up, the `tempdb` of SQL Server, and databases like Cassandra or ScyllaDB that already replicate across nodes, so losing one node's disk is an expected event.

#### Local SSD on GKE

Kubernetes workloads can use Local SSD too. When you create a GKE Standard node pool you choose how the disks are exposed.

```bash
gcloud container node-pools create scratch-pool \
  --cluster=media-cluster \
  --location=asia-south1 \
  --machine-type=n2-standard-8 \
  --ephemeral-storage-local-ssd count=2
```

*Backs emptyDir volumes, container writable layers and image storage with Local SSD.*

Use `--local-nvme-ssd-block count=2` instead when an app needs raw block devices it formats itself. Either way, pods must treat the data as temporary, because a node upgrade or a node pool resize replaces the VM and wipes its Local SSD.

---

## 7. Kartik's Pipeline, Rebuilt Properly

After the 4 AM loss, Kartik rebuilt the job so that a stopped VM costs minutes, not a night.

1. **Source stays durable:** raw episodes stay in Cloud Storage, and each VM copies one episode at a time to `/mnt/scratch`.
2. **Work on Local SSD:** ffmpeg reads and writes all temporary files on the RAID 0 array.
3. **Upload, then mark done:** each finished rendition is copied to Cloud Storage before the episode is marked complete in the job queue.
4. **Clean up:** the episode's scratch folder is deleted, so the array never fills up.
5. **Fix the schedule:** the instance schedule now stops VMs at 9 AM, well after the batch, and the startup script rebuilds the array on the next start.
6. **Watch it:** a Cloud Monitoring alert fires if the queue still has more than 50 episodes at 5 AM.

```bash
#!/usr/bin/env bash
set -euo pipefail
episode=$1
work=/mnt/scratch/$episode
mkdir -p "$work"
gcloud storage cp "gs://tolly-raw/$episode.mov" "$work/"
ffmpeg -i "$work/$episode.mov" -c:v libx264 -preset fast -b:v 4M "$work/${episode}_1080p.mp4"
gcloud storage cp "$work/${episode}_1080p.mp4" "gs://tolly-ready/$episode/"
rm -rf "$work"
```

*transcode-one.sh handles a single episode. If the VM dies halfway, only that one episode is retried.*

The batch now finishes in 2 hours and 50 minutes, on the same six VMs.

> 💡 **What changed**
> 
> Kartik stopped treating Local SSD as a normal disk. Every byte on it is assumed to be lost at any moment, so the pipeline writes results to durable storage as it goes. Speed came from Local SSD, safety came from the design.

---

## 8. Common Myths

**✅ Pros**

- Reality: a reboot from inside the guest keeps Local SSD data; stop, delete and preemption are what wipe it.
- Reality: live migration keeps the data, so routine host maintenance is not a data loss event.
- Reality: it is ideal for any data you can rebuild, such as scratch, cache and shuffle files.
- Reality: on N2 you can attach many 375 GiB disks and stripe them into one large volume.

**❌ Cons**

- Myth: any restart of the VM erases Local SSD.
- Myth: every maintenance event on Google's side destroys the data.
- Myth: ephemeral storage is useless for production.
- Myth: Local SSD is too small for real workloads.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping the only copy of results on Local SSD | A stop or preemption wipes hours of work | Copy results to Cloud Storage or a database as you go |
| Stopping VMs on a schedule during a batch | Running jobs lose their scratch data | Schedule stops after the batch, or drain work first |
| Mounting without nofail in fstab | The VM hangs at boot after a stop and start | Add nofail and rebuild the array in a startup script |
| Using nvme0n1 style names in scripts | Names change across machine series | Use /dev/disk/by-id/google-local-nvme-ssd-* |
| Trying to add Local SSD to a running VM | The command fails; it is create time only | Recreate the VM or use an instance template |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Local SSD? | Flash physically on the host, very low latency, ephemeral |
| When is Local SSD data lost? | Stop or suspend by default, delete, Spot preemption, host failure; kept on guest reboot and live migration |
| Local SSD vs Persistent Disk? | Network attached and replicated vs on host; snapshots and resize only on PD |
| How do you combine several Local SSDs? | mdadm RAID 0, mount by UUID, nofail, startup script |
| Name good workloads for it | Transcoding scratch, Spark shuffle, caches, replicated databases like Cassandra |

#### A weak answer and a strong one

> Local SSD is a faster disk you can use on Google Cloud when you need performance.

> Local SSD is NVMe flash on the same host as the VM, so there is no network hop and IOPS are far higher than Persistent Disk. The data survives a guest reboot and live migration, but a stop, delete or Spot preemption wipes it, so I only put rebuildable data on it. In a transcoding job I striped two disks with mdadm, mounted them with nofail, and uploaded every output to Cloud Storage before marking it done.

---

## 11. Try This Today

Using the free trial credit for a new Google Cloud account, this exercise costs very little if you delete the VM within the hour.

- **Create:** an `n2-standard-4` VM in `asia-south1-a` with one `--local-ssd=interface=NVME` disk.
- **Mount:** format it with `mkfs.ext4`, mount it at `/mnt/scratch` and write a test file.
- **Reboot:** run `sudo reboot`, mount again and confirm the file is still there.
- **Stop:** stop and start the VM from the console, then confirm the disk is blank.
- **Clean up:** delete the VM with `gcloud compute instances delete`.

---

## 12. Key Takeaways

- Local SSD is flash inside the VM's host, so it is the fastest block storage Compute Engine offers.
- Data survives a guest reboot and live migration, but a default stop, a delete or a Spot preemption wipes it.
- Add it only at create time, refer to it by its google-local name, and stripe several disks with mdadm.
- Use nofail in fstab and a startup script that rebuilds the array after a stop and start.
- Keep every result in Cloud Storage or a database, and let Local SSD hold only work you can redo.
- Next up is **Storage Transfer Service**, which moves large amounts of data into Cloud Storage from other clouds, on premises servers and other buckets on a schedule.
