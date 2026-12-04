# pvcreate

*Linux › 29: LVM (Logical Volume Manager)*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/pvcreate

LVM sits between your disks and your file systems and makes storage flexible. `pvcreate` is the first step, which is telling LVM a disk is available.

---

## 1. The Three Layers

![Physical volumes forming a volume group that logical volumes are carved from](../images/pvcreate/1785571019569-881593518.png)

Physical volumes are disks or partitions handed to LVM. They join a volume group, which is a pool of space. Logical volumes are carved out of that pool and get file systems.

The point of the middle layer is that a logical volume can span disks and can grow later, which a plain partition cannot.

---

## 2. Preparing a Disk

```bash
sudo pvcreate /dev/sdb
sudo pvcreate /dev/sdb1 /dev/sdc1     # several at once
sudo pvs                              # list physical volumes
sudo pvdisplay /dev/sdb               # details
```

This writes a small header marking the device as an LVM physical volume. Anything already on it is lost.

---

## 3. A Real-Life Analogy

Registering a plot of land before it can be built on.

The land existed already. Registering it means it can now be combined with neighbouring plots and divided differently later.

---

## 4. Whole Disk or Partition

```bash
sudo pvcreate /dev/sdb        # the whole disk
sudo pvcreate /dev/sdb1       # one partition
```

Using the whole disk is simpler and avoids partition alignment questions. Using a partition makes it obvious to other tools that the space is in use.

Either works. Whole disk is the common choice for a data disk and partitions for a boot disk that also holds the EFI partition.

---

## 5. Check First

```bash
lsblk
sudo pvs
sudo wipefs -n /dev/sdb       # show what is currently on it
```

`pvcreate` on the wrong device destroys whatever was there. `wipefs -n` lists existing signatures without changing anything, which is a cheap confirmation.

---

## 6. Removing One

```bash
sudo pvmove /dev/sdb          # move data off it first
sudo vgreduce myvg /dev/sdb   # remove it from the group
sudo pvremove /dev/sdb        # unregister it
```

`pvmove` relocates data to other physical volumes while everything stays online. That is how a failing disk is replaced without downtime.

---

## 7. Why Bother With LVM

- A file system can grow across several disks.
- You can add a disk and extend a volume without moving data.
- Snapshots let you back up a consistent state while the system runs.
- A volume can be moved between disks live.

The cost is one more layer to understand when something breaks. On a server that will need more space one day, it is worth it.

---

