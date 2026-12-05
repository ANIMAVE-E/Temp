# Create and Extend Logical Volumes

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Logical Volume Management, Partition Management, Filesystem Creation, Persistent Filesystem Mounts, Filesystem Mounting, Filesystem Inspection |
| Lab page | [https://labex.io/labs/rhel-create-and-extend-lvm-logical-volumes-in-rhel-589245](https://labex.io/labs/rhel-create-and-extend-lvm-logical-volumes-in-rhel-589245) |

> In this lab, you will learn the fundamental process of creating and managing LVM storage on a RHEL system. You will create and format a logical volume, mount it, and then dynamically extend the volume group and logical volume, resizing the XFS filesystem online without downtime.

## Steps

1. Introduction
2. Prepare Physical Volumes with `parted` and `pvcreate` *(checked)* *(locked)*
3. Create a Volume Group from Physical Volumes with `vgcreate` *(checked)* *(locked)*
4. Create and Format a Logical Volume with `lvcreate` and `mkfs.xfs` *(checked)* *(locked)*
5. Persistently Mount the Logical Volume using `/etc/fstab` *(checked)* *(locked)*
6. Extend the Volume Group and Logical Volume with `vgextend` and `lvextend` *(checked)* *(locked)*
7. Resize the XFS Filesystem with `xfs_growfs` *(checked)* *(locked)*
8. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn the fundamental process of creating and managing LVM (Logical Volume Manager) storage on a Red Hat Enterprise Linux system. You will start by preparing a physical disk, partitioning it with `parted`, and initializing it as an LVM Physical Volume (PV) using `pvcreate`. Following this, you will pool this PV into a Volume Group (VG) with `vgcreate`, and then create a flexible Logical Volume (LV) from that group using `lvcreate`. The initial setup concludes with formatting the new LV with an XFS filesystem and mounting it persistently for system use.

Building on the initial configuration, you will then explore one of LVM's key advantages: the ability to dynamically resize storage. You will learn how to extend an existing Volume Group by adding a new Physical Volume with `vgextend`. Subsequently, you will expand the Logical Volume to utilize this new space using `lvextend` and resize the XFS filesystem online with `xfs_growfs` to make the additional capacity immediately available to the operating system without downtime.

## 2. Prepare Physical Volumes with `parted` and `pvcreate`

*Locked on the site. Needs LabEx Pro.*

## 3. Create a Volume Group from Physical Volumes with `vgcreate`

*Locked on the site. Needs LabEx Pro.*

## 4. Create and Format a Logical Volume with `lvcreate` and `mkfs.xfs`

*Locked on the site. Needs LabEx Pro.*

## 5. Persistently Mount the Logical Volume using `/etc/fstab`

*Locked on the site. Needs LabEx Pro.*

## 6. Extend the Volume Group and Logical Volume with `vgextend` and `lvextend`

*Locked on the site. Needs LabEx Pro.*

## 7. Resize the XFS Filesystem with `xfs_growfs`

*Locked on the site. Needs LabEx Pro.*

## 8. Summary

*Locked on the site. Needs LabEx Pro.*

