# RAID 1

*Linux › 30: RAID*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/raid-1

RAID 1 writes the same data to two disks. It is the simplest form of redundancy and the easiest to reason about.

---

## 1. Mirroring

![Every write going to both disks of a mirror](../images/raid-1/1785571499209-330580351.png)

Every write goes to both disks. Either one holds a complete, usable copy.

You get the capacity of one disk from two, which is the price. Reads can be served from either disk, so read performance improves while writes do not.

---

## 2. Surviving a Failure

```bash
cat /proc/mdstat
md0 : active raid1 sdc[1] sdb[0]
      976630464 blocks [2/2] [UU]
```

`[UU]` means both disks are up. `[U_]` means one has failed and the array is running on the survivor.

The system keeps working through the failure. Nobody notices unless someone is watching the array status, which is exactly why monitoring matters.

---

## 3. A Real-Life Analogy

Writing every entry into two identical ledgers.

Lose one and the other is complete. It costs twice the paper and it means no single accident loses the record.

---

## 4. Creating One

```bash
sudo mdadm --create /dev/md0 --level=1 --raid-devices=2 /dev/sdb /dev/sdc
sudo mkfs.ext4 /dev/md0
watch cat /proc/mdstat        # watch the initial sync
```

The array is usable immediately while it synchronises in the background. Performance is reduced until that finishes.

---

## 5. Replacing a Failed Disk

```bash
sudo mdadm --detail /dev/md0            # identify the failed device
sudo mdadm /dev/md0 --remove /dev/sdb
# physically replace the disk
sudo mdadm /dev/md0 --add /dev/sdb
watch cat /proc/mdstat                  # rebuild progress
```

The rebuild happens while the array stays online. During it the array has no redundancy, so a second failure at that moment is fatal.

---

## 6. Get Told About Failures

```bash
sudo nano /etc/mdadm/mdadm.conf
MAILADDR admin@example.com

sudo mdadm --monitor --scan --daemonise
sudo mdadm --detail --test /dev/md0     # exit status reflects health
```

An unmonitored RAID 1 silently becomes a single disk. People discover this when the second disk fails, which is the one scenario the setup was meant to prevent.

---

## 7. Where It Fits

RAID 1 is the right choice for a boot disk and for small servers where simplicity matters more than capacity.

For more than two disks, RAID 10 gives the same protection with better performance, and RAID 5 or 6 gives more usable capacity.

---

