# Block Devices and Partitions

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Block Device Inspection, Output Redirection, Filesystem Inspection |
| Lab page | [https://labex.io/labs/block-devices-and-partitions-636119](https://labex.io/labs/block-devices-and-partitions-636119) |

> In this lab, you will learn how to visualize attached storage hardware in Linux. You will use command-line tools to identify block devices, inspect disk partitions, and check storage sizes.

## Steps

1. Introduction
2. List All Block Devices (lsblk) *(checked)* *(locked)*
3. Filter Physical Disks (lsblk -d) *(checked)* *(locked)*
4. Check Filesystems (lsblk -f) *(checked)* *(locked)*
5. Check Exact Size (lsblk -b) *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Imagine looking at an office building blueprint.

- **The Building**: Disk Drive (Physical Storage).
- **The Rooms**: Partitions (Logical sections).
- **Room Name**: Mount Point (Access path like `/home`).

In this lab, you will use `lsblk` to visualize this blueprint.

This layered view is important because Linux storage is built in stages. A physical or virtual device may contain partitions, those partitions may contain filesystems, and those filesystems may then be mounted into the main directory tree.

## 2. List All Block Devices (lsblk)

*Locked on the site. Needs LabEx Pro.*

## 3. Filter Physical Disks (lsblk -d)

*Locked on the site. Needs LabEx Pro.*

## 4. Check Filesystems (lsblk -f)

*Locked on the site. Needs LabEx Pro.*

## 5. Check Exact Size (lsblk -b)

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

