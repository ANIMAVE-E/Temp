# Configure On-Demand Mounts with systemd Automounts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Filesystem Mounting, Service Definitions, Service Control, Directory Creation, File Creation, File Viewing |
| Lab page | [https://labex.io/labs/configure-on-demand-mounts-with-systemd-automounts-664062](https://labex.io/labs/configure-on-demand-mounts-with-systemd-automounts-664062) |

> Practice systemd mount and automount units, bind mounts, on-demand activation, and final mount auditing.

## Steps

1. Introduction
2. Prepare Source and Mount Point *(checked)* *(locked)*
3. Create the systemd Mount Unit *(checked)* *(locked)*
4. Create and Start the Automount Unit *(checked)* *(locked)*
5. Trigger the On-Demand Mount *(checked)* *(locked)*
6. Audit and Restart the Automount *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

On-demand mounts are useful when a file system should appear only when a path is accessed. systemd can manage this with a pair of units: a `.mount` unit that describes what to mount, and a `.automount` unit that watches the mount point and triggers the mount.

In this lab, you will configure a safe bind mount from `/srv/rhcsa-auto-source` to `/mnt/rhcsaauto`. You will create the matching systemd mount and automount units, start the automount, trigger it by accessing the path, and audit the final state.

## 2. Prepare Source and Mount Point

*Locked on the site. Needs LabEx Pro.*

## 3. Create the systemd Mount Unit

*Locked on the site. Needs LabEx Pro.*

## 4. Create and Start the Automount Unit

*Locked on the site. Needs LabEx Pro.*

## 5. Trigger the On-Demand Mount

*Locked on the site. Needs LabEx Pro.*

## 6. Audit and Restart the Automount

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

