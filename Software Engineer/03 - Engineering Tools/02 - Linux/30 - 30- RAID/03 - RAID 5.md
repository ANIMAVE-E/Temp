# RAID 5

*Linux › 30: RAID*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/raid-5

RAID 5 stripes data across three or more disks and adds parity, which lets it survive one disk failure without mirroring everything.

---

## 1. Parity Instead of Mirroring

![Parity letting any one lost disk be reconstructed](../images/raid-5/1785571499209-54527502.png)

For each stripe, one disk holds a value calculated from the others. Lose any single disk and its contents can be reconstructed from what remains.

You lose the capacity of one disk to parity. Four one terabyte disks give three terabytes usable, which is far better than the half you get from mirroring.

---

## 2. Creating One

```bash
sudo mdadm --create /dev/md0 --level=5 --raid-devices=4 \
    /dev/sd[bcde]
cat /proc/mdstat
sudo mkfs.ext4 /dev/md0
```

Minimum three disks. Parity is distributed across all of them rather than sitting on one dedicated disk, which avoids a bottleneck.

---

## 3. A Real-Life Analogy

Four people each memorising part of a message plus one checksum between them.

Lose any one and the others can work out what they knew. Lose two and the message is gone.

---

## 4. The Write Penalty

Changing a small piece of data means reading the old data, reading the old parity, calculating the new parity and writing both.

That is four operations for one logical write. RAID 5 is noticeably slower than RAID 10 for write heavy workloads such as databases.

---

## 5. The Rebuild Problem

This is the serious criticism of RAID 5 on large modern disks.

Rebuilding after a failure reads every block on every remaining disk. On multi terabyte drives that takes many hours under full load, and it is exactly when a second disk is most likely to fail.

An unreadable sector discovered during the rebuild can also fail the whole operation. This is why RAID 6 is generally recommended for large disks.

---

## 6. Scrubbing

```bash
echo check | sudo tee /sys/block/md0/md/sync_action
cat /sys/block/md0/md/mismatch_cnt
```

A scrub reads everything and finds bad sectors before a rebuild does. Most distributions schedule this monthly, and it turns a silent latent failure into a warning.

---

## 7. Monitoring

```bash
cat /proc/mdstat
sudo mdadm --detail /dev/md0
sudo smartctl -a /dev/sdb | grep -i reallocated
```

SMART attributes often warn before a disk fails outright. A rising reallocated sector count is a disk asking to be replaced while the array is still healthy.

---

