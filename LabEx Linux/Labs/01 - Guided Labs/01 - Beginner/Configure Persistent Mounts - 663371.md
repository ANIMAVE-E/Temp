# Configure Persistent Mounts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | File Viewing, Persistent Filesystem Mounts, Filesystem Mounting, Filesystem Inspection, File Metadata, File Copying, Output Duplication, Terminal File Editing, Disk Usage Analysis, File Ownership, File Creation |
| Lab page | [https://labex.io/labs/configure-persistent-mounts-663371](https://labex.io/labs/configure-persistent-mounts-663371) |

> Learn how to add a safe lab-owned filesystem entry to /etc/fstab and verify it with mount -a.

## Steps

1. Introduction
2. Inspect the Prepared Filesystem *(checked)* *(locked)*
3. Add a Lab Entry to fstab *(checked)* *(locked)*
4. Mount from fstab *(checked)* *(locked)*
5. Verify Writes on the Persistent Mount *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Manual mounts disappear after reboot unless the system has a persistent mount configuration. On Linux, `/etc/fstab` describes filesystems that should be mounted by the system or by `mount -a`. A correct entry needs a source, a mount point, a filesystem type, mount options, and dump/fsck fields.

In this lab, you will configure one safe lab-owned persistent mount. The setup prepares an `ext4` filesystem inside `/home/labex/project/persistent-disk.img`. You will add a single `/etc/fstab` line that mounts that image at `/home/labex/project/persistent-mount` using the `loop` option, then verify it with `mount -a`. You will not modify any existing system mount entries.

## 2. Inspect the Prepared Filesystem

*Locked on the site. Needs LabEx Pro.*

## 3. Add a Lab Entry to fstab

*Locked on the site. Needs LabEx Pro.*

## 4. Mount from fstab

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Writes on the Persistent Mount

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

