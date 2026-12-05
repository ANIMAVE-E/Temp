# Configure Kernel Parameters

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Kernel Information, File Viewing, Elevated Privileges, Filesystem Hierarchy, File Creation, Output Duplication, Filesystem Paths |
| Lab page | [https://labex.io/labs/configure-kernel-parameters-663366](https://labex.io/labs/configure-kernel-parameters-663366) |

> Learn how to inspect, change, persist, and verify Linux kernel parameters with sysctl and /etc/sysctl.d.

## Steps

1. Introduction
2. Inspect the Current Kernel Parameter *(checked)* *(locked)*
3. Compare sysctl with /proc *(checked)* *(locked)*
4. Apply a Temporary sysctl Change *(checked)* *(locked)*
5. Create Persistent sysctl Configuration *(checked)* *(locked)*
6. Load and Verify the Persistent Setting *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Linux exposes many runtime kernel settings through `sysctl`. These settings affect kernel behavior such as networking, memory management, file limits, and security controls. Some changes are temporary and affect only the running system. Other changes are made persistent through files under `/etc/sysctl.d`.

In this lab, you will practice both forms using `vm.swappiness`, a memory-management parameter that controls how readily the kernel uses swap. You will inspect the current value, compare `sysctl` output with `/proc/sys`, apply a temporary change, create a persistent configuration file, load that file, and verify the final runtime and persistent state.

## 2. Inspect the Current Kernel Parameter

*Locked on the site. Needs LabEx Pro.*

## 3. Compare sysctl with /proc

*Locked on the site. Needs LabEx Pro.*

## 4. Apply a Temporary sysctl Change

*Locked on the site. Needs LabEx Pro.*

## 5. Create Persistent sysctl Configuration

*Locked on the site. Needs LabEx Pro.*

## 6. Load and Verify the Persistent Setting

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

