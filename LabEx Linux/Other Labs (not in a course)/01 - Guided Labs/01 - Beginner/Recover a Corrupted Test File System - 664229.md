# Recover a Corrupted Test File System

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Filesystem Inspection, Filesystem Mounting, File Metadata, File Viewing |
| Lab page | [https://labex.io/labs/recover-a-corrupted-test-file-system-664229](https://labex.io/labs/recover-a-corrupted-test-file-system-664229) |

> Practice checking, repairing, and validating a bounded ext4 file system image without touching system disks.

## Steps

1. Introduction
2. Identify the Test File System *(checked)* *(locked)*
3. Run a Read-Only File System Check *(checked)* *(locked)*
4. Repair the Test File System *(checked)* *(locked)*
5. Recheck After Repair *(checked)* *(locked)*
6. Mount Read-Only and Verify Data *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

File system repair should be deliberate. You normally identify the device, run a non-writing check first, repair only the intended file system, and then verify that data can still be read.

In this lab, `/var/tmp/rhce-corrupt.img` is a small ext4 test file system image with a staged inconsistency. You will inspect it, run a read-only `e2fsck` check, repair it, recheck it, and mount it read-only to confirm the staged data is accessible.

## 2. Identify the Test File System

*Locked on the site. Needs LabEx Pro.*

## 3. Run a Read-Only File System Check

*Locked on the site. Needs LabEx Pro.*

## 4. Repair the Test File System

*Locked on the site. Needs LabEx Pro.*

## 5. Recheck After Repair

*Locked on the site. Needs LabEx Pro.*

## 6. Mount Read-Only and Verify Data

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

