# Repair the Persistent Mount

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Persistent Filesystem Mounts, Filesystem Mounting, Text Stream Editing, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-repair-the-persistent-mount-664894](https://labex.io/labs/linux-repair-the-persistent-mount-664894) |

> Fix one fstab bind mount entry so mount -a restores a recovery handoff path.

## Steps

1. Introduction
2. Repair the Persistent Mount *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Persistent mounts are often restored from `/etc/fstab`. A small typo in a mount source can make `mount -a` fail and leave a recovery path unavailable.

In this challenge, one LabEx-marked bind mount entry points to the wrong source path. The expected result is a working persistent recovery mount and a copied proof file from that mounted path.

## 2. Repair the Persistent Mount

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

