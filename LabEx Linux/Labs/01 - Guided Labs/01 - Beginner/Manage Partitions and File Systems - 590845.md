# Manage Partitions and File Systems

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | CompTIA Linux+ Certification Training Labs |
| Skills | Partition Management, Block Device Inspection, Elevated Privileges, Filesystem Creation, Filesystem Mounting, File Creation, Persistent Filesystem Mounts, File Copying, Terminal File Editing, Swap Management |
| Lab page | [https://labex.io/labs/comptia-manage-linux-partitions-and-filesystems-590845](https://labex.io/labs/comptia-manage-linux-partitions-and-filesystems-590845) |

> In this lab, you will learn to manage disk partitions and filesystems in Linux. You'll use fdisk to create a new partition, format it with ext4, mount it, configure persistent mounting in /etc/fstab, and create a swap partition, all on a safe secondary virtual disk.

## Steps

1. Introduction
2. Inspect Disks and Create a New Linux Partition with fdisk *(checked)* *(locked)*
3. Create and Format an ext4 Filesystem with mkfs.ext4 *(checked)* *(locked)*
4. Mount, Test, and Unmount the Filesystem *(checked)* *(locked)*
5. Configure Persistent Mounting in /etc/fstab *(checked)* *(locked)*
6. Create and Manage a Linux Swap Partition *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn the fundamental skills required to manage disk partitions and filesystems in a Linux environment. You will work with command-line utilities like `fdisk` to inspect available disks, create new partitions, and format them with a standard filesystem. To ensure a safe learning experience, all operations will be performed on a dedicated secondary virtual disk, `/dev/sdb`, leaving the primary operating system disk untouched.

**Note:** In this lab environment, `/dev/sdb` is implemented as a loop device (a file that acts like a disk). When you create partitions, they will appear with names like `loop13p1` or `loop14p1`. The exact loop number depends on which loop device is free in your session, so it may differ from the examples shown here. You will create symbolic links to access those partitions as `/dev/sdb1`, `/dev/sdb2`, and so on, as you would with real hardware.

Throughout the exercises, you will create a standard Linux partition, format it with the `ext4` filesystem, and learn how to mount it for immediate use. You will then configure the system to mount this filesystem automatically on boot by editing the `/etc/fstab` file. Finally, you will extend your skills by creating and managing a dedicated Linux swap partition, a critical component for system performance.

## 2. Inspect Disks and Create a New Linux Partition with fdisk

*Locked on the site. Needs LabEx Pro.*

## 3. Create and Format an ext4 Filesystem with mkfs.ext4

*Locked on the site. Needs LabEx Pro.*

## 4. Mount, Test, and Unmount the Filesystem

*Locked on the site. Needs LabEx Pro.*

## 5. Configure Persistent Mounting in /etc/fstab

*Locked on the site. Needs LabEx Pro.*

## 6. Create and Manage a Linux Swap Partition

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

