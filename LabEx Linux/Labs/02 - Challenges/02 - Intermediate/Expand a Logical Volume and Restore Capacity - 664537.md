# Expand a Logical Volume and Restore Capacity

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Block Device Inspection, Logical Volume Management, Filesystem Inspection, Filesystem Mounting |
| Lab page | [https://labex.io/labs/rhel-expand-a-logical-volume-and-restore-capacity-664537](https://labex.io/labs/rhel-expand-a-logical-volume-and-restore-capacity-664537) |

> Extend an existing LVM-backed XFS data volume with staged spare capacity while preserving data.

## Steps

1. Introduction
2. Expand the LVM Data Volume *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Logical volumes let administrators add capacity without replacing an existing file system. A correct expansion preserves existing data, adds physical capacity to the volume group, extends the logical volume, and grows the mounted file system.

In this challenge, an XFS data volume is mounted and working, but it is too small for the next report import. A spare block device has been attached for safe practice. You will add the spare capacity to LVM and grow the mounted volume to the requested size.

## 2. Expand the LVM Data Volume

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

