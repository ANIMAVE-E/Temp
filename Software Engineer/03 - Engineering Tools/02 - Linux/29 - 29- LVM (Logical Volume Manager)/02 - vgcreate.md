# vgcreate

*Linux › 29: LVM (Logical Volume Manager)*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/vgcreate

`vgcreate` makes a volume group, which is the pool of space that logical volumes are taken from.

---

## 1. Creating a Pool

![Several physical volumes pooled into one volume group](../images/vgcreate/1785571499207-87695970.png)

```bash
sudo vgcreate myvg /dev/sdb /dev/sdc
sudo vgs                     # list groups
sudo vgdisplay myvg          # details including free space
```

Two disks become one pool. From here, a logical volume can be larger than either individual disk.

---

## 2. A Real-Life Analogy

Knocking two rooms into one before dividing the space.

The walls between the original rooms are gone. You now decide where the new divisions go without being limited by the old layout.

---

## 3. Adding Space Later

```bash
sudo pvcreate /dev/sdd
sudo vgextend myvg /dev/sdd
sudo vgs                     # more free space now
```

This is the everyday LVM operation. A server runs low on space, you attach another disk, and two commands make it available to the existing volumes.

No downtime and nothing is copied.

---

## 4. Naming

```bash
sudo vgcreate data-vg /dev/sdb
sudo vgcreate vg_database /dev/sdc
```

The name appears in device paths such as `/dev/myvg/mylv` and in `/etc/fstab`. Something descriptive is worth the extra characters.

---

## 5. Extent Size

```bash
sudo vgcreate -s 32M myvg /dev/sdb
sudo vgdisplay myvg | grep "PE Size"
```

A volume group allocates space in fixed extents, four megabytes by default. Larger extents mean fewer of them to track on a very large group.

The default is fine for almost everything. It is worth knowing about because logical volume sizes are rounded up to a whole number of extents.

---

## 6. Checking Free Space

```bash
sudo vgs
  VG    #PV #LV #SN Attr   VSize   VFree
  myvg    2   1   0 wz--n- 931.51g 431.51g
```

`VFree` is what is left to allocate. It is separate from the free space inside a file system, which `df` reports.

A volume group with free space and a full file system means you can extend the volume, which is the next topic.

---

## 7. Removing

```bash
sudo lvremove /dev/myvg/mylv      # remove logical volumes first
sudo vgremove myvg
```

A volume group cannot be removed while it contains logical volumes. That refusal is a safety net rather than an obstacle.

---

