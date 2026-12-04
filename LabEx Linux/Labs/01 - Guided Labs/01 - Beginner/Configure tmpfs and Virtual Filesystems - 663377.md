# Configure tmpfs and Virtual Filesystems

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Filesystem Mounting, Disk Usage Analysis, Filesystem Inspection, Filesystem Hierarchy, Resource Monitoring, Permission Modes, File Ownership, File Creation, Directory Listing |
| Lab page | [https://labex.io/labs/configure-tmpfs-and-virtual-filesystems-663377](https://labex.io/labs/configure-tmpfs-and-virtual-filesystems-663377) |

> Learn how to inspect virtual filesystems, mount a tmpfs workspace, adjust tmpfs options, and cleanly unmount it.

## Steps

1. Introduction
2. Inspect Virtual Filesystems *(checked)* *(locked)*
3. Mount a Lab-Owned tmpfs *(checked)* *(locked)*
4. Write Data and Remount tmpfs *(checked)* *(locked)*
5. Unmount tmpfs Cleanly *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Linux uses several virtual filesystems to expose live kernel and device information. For example, `/proc` exposes process and kernel state, `/sys` exposes device and kernel object information, and many systems use `tmpfs` for memory-backed temporary files. These filesystems are not ordinary disk filesystems, but administrators still inspect and manage them with familiar tools such as `findmnt`, `mount`, and `df`.

In this lab, you will inspect existing virtual filesystems, mount a lab-owned `tmpfs` under `/home/labex/project`, write data into it, remount it with a different size, and finally unmount it cleanly. The lab avoids changing system mount entries and keeps all learner-created content under `/home/labex/project`.

## 2. Inspect Virtual Filesystems

*Locked on the site. Needs LabEx Pro.*

## 3. Mount a Lab-Owned tmpfs

*Locked on the site. Needs LabEx Pro.*

## 4. Write Data and Remount tmpfs

*Locked on the site. Needs LabEx Pro.*

## 5. Unmount tmpfs Cleanly

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

