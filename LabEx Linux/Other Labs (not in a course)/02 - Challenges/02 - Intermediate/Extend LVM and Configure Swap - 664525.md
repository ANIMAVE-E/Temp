# Extend LVM and Configure Swap

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Logical Volume Management, Filesystem Inspection, Filesystem Mounting, Swap Management, Persistent Filesystem Mounts |
| Lab page | [https://labex.io/labs/rhel-extend-lvm-and-configure-swap-664525](https://labex.io/labs/rhel-extend-lvm-and-configure-swap-664525) |

> Extend an existing XFS logical volume with staged LVM capacity and add persistent swap with a fixed priority.

## Steps

1. Introduction
2. Extend the Application Volume and Add Swap *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Administrators often inherit storage that is already in service. The safe workflow is to inspect the current volume, add capacity without destroying existing data, grow the mounted file system, and make any new runtime storage persistent.

In this challenge, an application data volume is mounted but too small, and a separate disk has been staged for swap. You will extend the LVM-backed XFS file system and configure persistent swap with the requested priority.

## 2. Extend the Application Volume and Add Swap

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

