# RAID 6

*Linux › 30: RAID*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/raid-6

RAID 6 is RAID 5 with a second parity block. It survives two disk failures instead of one, which matters more than it sounds.

---

## 1. Two Parity Blocks

![RAID 6 surviving two simultaneous disk failures](../images/raid-6/1785571499209-764878345.png)

Each stripe carries two independently calculated parity values. Any two disks can fail and the data is still recoverable.

You lose the capacity of two disks. Six one terabyte disks give four terabytes usable.

---

## 2. Why the Second One Matters

The dangerous window in RAID 5 is the rebuild. It takes hours, it stresses every remaining disk, and disks bought together tend to fail around the same time.

RAID 6 removes that window. A second failure during a rebuild is survivable, which turns a plausible disaster into an inconvenience.

---

## 3. A Real-Life Analogy

Two spare tyres instead of one.

The second one seems excessive until you get a puncture while already running on the spare, a long way from anywhere.

---

## 4. Creating One

```bash
sudo mdadm --create /dev/md0 --level=6 --raid-devices=6 \
    /dev/sd[bcdefg]
cat /proc/mdstat
```

Minimum four disks, and it only makes economic sense from about six.

---

## 5. The Cost

|  | RAID 5 | RAID 6 |
|---|---|---|
| Disks lost to parity | One | Two |
| Failures survived | One | Two |
| Write penalty | Four operations | Six operations |
| Rebuild risk | High on large disks | Much lower |

Writes are slower because two parity values have to be calculated. For an archive or a file server that is rarely the constraint.

---

## 6. When to Choose It

- Disks larger than about two terabytes, where rebuilds take many hours.
- Arrays of six or more disks.
- Data you would rather not restore from backup.
- Anywhere replacing a failed disk might take days.

For write heavy workloads such as a busy database, RAID 10 is usually the better answer despite using half the capacity.

---

## 7. Still Not a Backup

RAID 6 protects against disks dying. It does nothing about deleting the wrong directory, a corrupt application write or ransomware.

All of those are written faithfully to every disk in the array. The backup is a separate requirement and always has been.

---

