# Create and Mount Filesystems

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | File Creation, Block Device Inspection, File Metadata, Output Redirection, File Viewing, Filesystem Creation, Filesystem Inspection, Filesystem Mounting, File Ownership, Disk Usage Analysis |
| Lab page | [https://labex.io/labs/create-and-mount-filesystems-663379](https://labex.io/labs/create-and-mount-filesystems-663379) |

> Learn how to create a safe loop-backed disk image, format it with ext4, mount it, and verify that the filesystem works.

## Steps

1. Introduction
2. Create a Safe Disk Image *(checked)* *(locked)*
3. Attach the Image to a Loop Device *(checked)* *(locked)*
4. Create an ext4 Filesystem *(checked)* *(locked)*
5. Mount and Verify the Filesystem *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Creating a filesystem is a controlled sequence: prepare a block device, write filesystem metadata to it, mount it at a directory, and verify that files can be stored there. The previous storage lab focused on observing devices and mounts; this lab makes the first safe storage change.

In this lab, you will use a 64 MiB file under `/home/labex/project` as a safe disk image. You will attach it to a loop device, format that loop device as `ext4`, mount it at `/home/labex/project/lab-mount`, and verify the mounted filesystem with `findmnt`, `df`, and a test file. You will not edit `/etc/fstab`; persistent mounts are covered in the next lab.

## 2. Create a Safe Disk Image

*Locked on the site. Needs LabEx Pro.*

## 3. Attach the Image to a Loop Device

*Locked on the site. Needs LabEx Pro.*

## 4. Create an ext4 Filesystem

*Locked on the site. Needs LabEx Pro.*

## 5. Mount and Verify the Filesystem

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

