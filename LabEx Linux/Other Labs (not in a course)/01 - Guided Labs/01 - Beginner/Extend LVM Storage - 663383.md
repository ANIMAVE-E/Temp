# Extend LVM Storage

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Logical Volume Management, Disk Usage Analysis, File Viewing, File Creation, Filesystem Mounting, Block Device Inspection, Output Redirection, Filesystem Inspection |
| Lab page | [https://labex.io/labs/extend-lvm-storage-663383](https://labex.io/labs/extend-lvm-storage-663383) |

> Practice extending an existing LVM stack by adding a new physical volume, expanding the volume group, and growing the logical volume filesystem.

## Steps

1. Introduction
2. Inspect the Existing LVM Stack *(checked)* *(locked)*
3. Add a New Physical Volume *(checked)* *(locked)*
4. Extend the Volume Group *(checked)* *(locked)*
5. Grow the Logical Volume and Filesystem *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

The previous LVM workflow created storage from scratch: physical volumes provide capacity, a volume group pools that capacity, and logical volumes are the block devices that receive filesystems. The next practical skill is expansion. When a logical volume needs more space, you usually add capacity to the volume group first, then grow the logical volume and its filesystem.

In this lab, the setup prepares a small mounted LVM filesystem under `/home/labex/project/lvm-extend-mount`. You will inspect the starting state, add a second loop-backed disk as a new LVM physical volume, extend the existing volume group, then grow the logical volume and ext4 filesystem while keeping the original file intact.

## 2. Inspect the Existing LVM Stack

*Locked on the site. Needs LabEx Pro.*

## 3. Add a New Physical Volume

*Locked on the site. Needs LabEx Pro.*

## 4. Extend the Volume Group

*Locked on the site. Needs LabEx Pro.*

## 5. Grow the Logical Volume and Filesystem

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

