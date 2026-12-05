# Use Network Block Devices

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Block Device Inspection, File Creation, Command Execution, Filesystem Mounting, Kernel Information, File Metadata, Elevated Privileges, Filesystem Creation, File Ownership |
| Lab page | [https://labex.io/labs/use-network-block-devices-663408](https://labex.io/labs/use-network-block-devices-663408) |

> Practice connecting a file-backed Network Block Device, formatting it, mounting it, and disconnecting it safely.

## Steps

1. Introduction
2. Prepare the NBD Kernel Device and Backing File *(checked)* *(locked)*
3. Connect the Backing File to /dev/nbd0 *(checked)* *(locked)*
4. Format and Mount the NBD Device *(checked)* *(locked)*
5. Unmount and Disconnect the NBD Device *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

A Network Block Device, or NBD, lets Linux expose storage through a block device such as `/dev/nbd0`. After the connection is active, the client treats the NBD device like other block devices: you can inspect it, create a filesystem, mount it, write files, unmount it, and disconnect it.

The current lab image includes the Linux `nbd` kernel module but does not include tools such as `qemu-nbd` or `nbd-client`. To keep this lab independent from package installation, setup builds a small helper named `nbd-helper` in `/home/labex/project`. The helper only provides the missing connect and disconnect actions; you will still practice the NBD workflow with the real `/dev/nbd0` kernel device.

## 2. Prepare the NBD Kernel Device and Backing File

*Locked on the site. Needs LabEx Pro.*

## 3. Connect the Backing File to /dev/nbd0

*Locked on the site. Needs LabEx Pro.*

## 4. Format and Mount the NBD Device

*Locked on the site. Needs LabEx Pro.*

## 5. Unmount and Disconnect the NBD Device

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

