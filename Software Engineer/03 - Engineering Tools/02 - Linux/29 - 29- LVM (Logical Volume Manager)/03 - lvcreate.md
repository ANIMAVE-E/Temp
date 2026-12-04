# lvcreate

*Linux › 29: LVM (Logical Volume Manager)*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/lvcreate

`lvcreate` carves a logical volume out of a volume group. This is the thing you put a file system on.

---

## 1. Creating One

```bash
sudo lvcreate -L 100G -n data myvg
sudo lvcreate -l 100%FREE -n data myvg      # all remaining space
sudo lvs                                    # list them
```

`-L` takes a size and `-l` takes extents or a percentage. The volume appears at `/dev/myvg/data`.

---

## 2. Making It Usable

```bash
sudo mkfs.ext4 /dev/myvg/data
sudo mkdir /data
sudo mount /dev/myvg/data /data
```

A logical volume is just a block device. Everything you know about formatting and mounting applies unchanged.

```bash
# in /etc/fstab
/dev/myvg/data  /data  ext4  defaults  0  2
```

Unlike a plain disk, the LVM path is stable. It does not change when disks are added or reordered, so a UUID is less essential here.

---

## 3. A Real-Life Analogy

Dividing an open floor with movable partitions.

The walls are not structural. You can move one next month to make a room bigger without rebuilding anything.

---

## 4. Do Not Allocate Everything

```bash
sudo lvcreate -L 100G -n data myvg      # leave room
sudo vgs                                # check VFree
```

Leaving free space in the volume group is what makes LVM useful. Allocating all of it immediately gives you the inflexibility of plain partitions with extra steps.

Free space is also required for snapshots, which need somewhere to store changes.

---

## 5. Snapshots

![A snapshot allowing a consistent backup while the volume stays live](../images/lvcreate/1785571499209-135896858.png)

```bash
sudo lvcreate -L 10G -s -n data-snap /dev/myvg/data
sudo mount -o ro /dev/myvg/data-snap /mnt/snap
# back up from /mnt/snap
sudo umount /mnt/snap && sudo lvremove /dev/myvg/data-snap
```

A snapshot is a frozen view of the volume at one instant. It lets you back up a database directory without stopping the database.

> **Snapshots fill up**
> 
> A snapshot stores the blocks that changed since it was taken. If it runs out of space it becomes invalid and the backup is lost. Size it generously and remove it as soon as the backup finishes.

---

## 6. Striping Across Disks

```bash
sudo lvcreate -L 200G -i 2 -n fast myvg
```

`-i 2` stripes across two physical volumes, which roughly doubles throughput. It also means losing either disk loses the volume, exactly like RAID 0.

---

## 7. Naming and Paths

```bash
ls -l /dev/myvg/
ls -l /dev/mapper/ | grep myvg
```

Both paths work and point at the same device. `/dev/mapper/myvg-data` is what most tools display, and the hyphen is why hyphens in volume names get confusing.

---

