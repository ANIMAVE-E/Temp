# Repair a Broken fstab Entry

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 8 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Persistent Filesystem Mounts, Filesystem Mounting, Terminal File Editing, Filesystem Paths |
| Lab page | [https://labex.io/labs/repair-a-broken-fstab-entry-662857](https://labex.io/labs/repair-a-broken-fstab-entry-662857) |

> Fix a broken fstab mount entry and validate that mount -a succeeds with the corrected configuration.

## Steps

1. Introduction
2. Fix the Archive Mount *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A persistent mount was added for application archives, but the current `/etc/fstab` entry is wrong. The archive storage exists and has a valid filesystem, yet `mount -a` cannot apply the configuration successfully.

Your task is to repair the persistent mount entry and validate the final configuration. This is an LFCS-style troubleshooting task: identify the bad mount target, correct the persistent configuration, and prove the mount works.

## 2. Fix the Archive Mount

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

