# Create LVM Storage

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Logical Volume Management, File Creation, Block Device Inspection, Output Redirection, Text Field Extraction, Filesystem Creation, Filesystem Mounting, File Ownership |
| Lab page | [https://labex.io/labs/create-lvm-storage-663380](https://labex.io/labs/create-lvm-storage-663380) |

> Learn how to build LVM storage from loop-backed physical volumes, create a volume group and logical volume, then mount it.

## Steps

1. Introduction
2. Prepare Loop-Backed Storage Devices *(checked)* *(locked)*
3. Create Physical Volumes *(checked)* *(locked)*
4. Create a Volume Group *(checked)* *(locked)*
5. Create a Logical Volume *(checked)* *(locked)*
6. Format and Mount the Logical Volume *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Logical Volume Manager, or LVM, adds an abstraction layer between physical storage and filesystems. Instead of mounting a disk partition directly, you initialize physical volumes, combine them into a volume group, allocate logical volumes from that group, then place filesystems on the logical volumes.

In this lab, you will build a safe LVM stack under `/home/labex/project` using two loop-backed disk images. You will create physical volumes, a volume group named `lfcs_vg`, a logical volume named `lfcs_lv`, then format and mount the logical volume. The next lab will build on this foundation by extending LVM storage.

## 2. Prepare Loop-Backed Storage Devices

*Locked on the site. Needs LabEx Pro.*

## 3. Create Physical Volumes

*Locked on the site. Needs LabEx Pro.*

## 4. Create a Volume Group

*Locked on the site. Needs LabEx Pro.*

## 5. Create a Logical Volume

*Locked on the site. Needs LabEx Pro.*

## 6. Format and Mount the Logical Volume

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

