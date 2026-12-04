# Extend an LVM Logical Volume

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Logical Volume Management, Filesystem Inspection, Filesystem Mounting, File Viewing |
| Lab page | [https://labex.io/labs/extend-an-lvm-logical-volume-662876](https://labex.io/labs/extend-an-lvm-logical-volume-662876) |

> Extend an existing LVM-backed ext4 filesystem online while preserving application data.

## Steps

1. Introduction
2. Grow the Metrics Filesystem *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A metrics collector already stores data on an LVM-backed ext4 filesystem. The mount is working, but the logical volume was created too small and must be expanded without replacing the storage stack or losing existing files.

Your task is to extend the existing logical volume and grow the mounted filesystem so the application has more usable space. This reflects a common LFCS storage operation: inspect an existing LVM layout, extend the LV, resize the filesystem, and verify that data remains intact.

## 2. Grow the Metrics Filesystem

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

