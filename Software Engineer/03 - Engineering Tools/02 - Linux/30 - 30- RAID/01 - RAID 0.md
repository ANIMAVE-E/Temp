# RAID 0

*Linux › 30: RAID*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/raid-0

RAID 0 splits data across several disks to make them faster. It provides no protection at all, and the name is misleading because there is no redundancy in it.

---

## 1. Striping

![The common RAID levels and what each trades](../images/raid-0/1785571019571-59104741.png)

Data is written in stripes alternating across the disks. Two disks means roughly double the read and write throughput, because both work at once.

You also get the full combined capacity, which no other RAID level offers.

---

## 2. Every Disk Is a Single Point of Failure

Lose one disk and the whole array is gone. Half of every file was on it.

With four disks you are four times as likely to lose everything as with one. Reliability goes down as the disk count goes up, which is the opposite of what people assume RAID does.

---

## 3. A Real-Life Analogy

Tearing every page of a book in half and storing the halves in two buildings.

Reading is faster because two people fetch at once. Lose either building and no page is readable.

---

## 4. Creating One

```bash
sudo mdadm --create /dev/md0 --level=0 --raid-devices=2 /dev/sdb /dev/sdc
sudo mkfs.ext4 /dev/md0
sudo mount /dev/md0 /mnt/fast
cat /proc/mdstat
```

---

## 5. Where It Is Reasonable

- Scratch space for video editing or rendering, where the source is elsewhere.
- A build or CI cache that can be regenerated.
- Temporary processing space for a data pipeline.

The common thread is that losing it costs time and not data. Anything else wants RAID 1 or RAID 10.

---

## 6. It Is Not a Backup

![RAID surviving a disk failure but not deletion](../images/raid-0/1785571019571-410887007.png)

This is worth saying plainly because RAID 0 gives you neither. No redundancy and no history.

Even RAID levels that survive a disk failure do not protect against deleting the wrong folder, ransomware or a corrupt write, because all of those are faithfully replicated.

---

## 7. Making It Permanent

```bash
sudo mdadm --detail --scan | sudo tee -a /etc/mdadm/mdadm.conf
sudo update-initramfs -u
```

Without this the array may not assemble at boot and comes up under a different device name. Adding it to `fstab` by UUID rather than by `/dev/md0` avoids the second problem.

---

