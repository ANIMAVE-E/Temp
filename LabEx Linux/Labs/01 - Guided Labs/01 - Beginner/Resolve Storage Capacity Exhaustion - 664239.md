# Resolve Storage Capacity Exhaustion

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Disk Usage Analysis, Service Control, System Journal, File Viewing, File Removal |
| Lab page | [https://labex.io/labs/resolve-storage-capacity-exhaustion-664239](https://labex.io/labs/resolve-storage-capacity-exhaustion-664239) |

> Practice diagnosing a full mounted file system, finding old cache data, freeing space, and verifying service recovery.

## Steps

1. Introduction
2. Confirm the Capacity Service Failure *(checked)* *(locked)*
3. Measure File System Usage *(checked)* *(locked)*
4. Identify Safe Cleanup Data *(checked)* *(locked)*
5. Free Space and Recheck *(checked)* *(locked)*
6. Restart the Service and Verify Recovery *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Capacity incidents are common and easy to make worse with the wrong cleanup. A good workflow checks which file system is full, identifies large data by directory, removes only safe-to-delete content, then verifies that the affected service recovers.

In this lab, `/mnt/rhce-capacity` is a small test file system. A service named `rhce-capacity-check.service` fails because available space is below its threshold. You will find the old cache file that caused the pressure, remove it, and restart the service.

## 2. Confirm the Capacity Service Failure

*Locked on the site. Needs LabEx Pro.*

## 3. Measure File System Usage

*Locked on the site. Needs LabEx Pro.*

## 4. Identify Safe Cleanup Data

*Locked on the site. Needs LabEx Pro.*

## 5. Free Space and Recheck

*Locked on the site. Needs LabEx Pro.*

## 6. Restart the Service and Verify Recovery

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

