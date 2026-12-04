# Configure Filesystem Automounts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Filesystem Mounting, Service Definitions, Service Control, Block Device Inspection, Filesystem Inspection, Terminal File Editing, File Ownership, File Creation, File Viewing |
| Lab page | [https://labex.io/labs/configure-filesystem-automounts-663362](https://labex.io/labs/configure-filesystem-automounts-663362) |

> Learn how to configure a systemd automount for a prepared filesystem and trigger the mount on first access.

## Steps

1. Introduction
2. Inspect the Prepared Filesystem *(checked)* *(locked)*
3. Create the systemd Mount Unit *(checked)* *(locked)*
4. Create and Start the Automount Unit *(checked)* *(locked)*
5. Trigger the Automount *(checked)* *(locked)*
6. Stop and Disable the Automount *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

An automounter mounts a filesystem when it is first accessed instead of mounting it immediately at boot or by a manual `mount` command. This is useful for filesystems that are not always needed, remote mounts that may be slow, and systems where you want a mount point to appear on demand.

In this lab, you will configure a systemd automount for a safe loop-backed ext4 filesystem prepared under `/home/labex/project`. You will inspect the prepared filesystem, create the matching `.mount` unit, create and start the `.automount` unit, trigger the mount by accessing the directory, write a file through the on-demand mount, and then disable the automount cleanly.

## 2. Inspect the Prepared Filesystem

*Locked on the site. Needs LabEx Pro.*

## 3. Create the systemd Mount Unit

*Locked on the site. Needs LabEx Pro.*

## 4. Create and Start the Automount Unit

*Locked on the site. Needs LabEx Pro.*

## 5. Trigger the Automount

*Locked on the site. Needs LabEx Pro.*

## 6. Stop and Disable the Automount

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

