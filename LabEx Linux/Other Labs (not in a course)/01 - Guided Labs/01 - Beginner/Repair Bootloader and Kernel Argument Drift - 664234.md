# Repair Bootloader and Kernel Argument Drift

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Boot, Kernel Information, Text Pattern Searching |
| Lab page | [https://labex.io/labs/repair-bootloader-and-kernel-argument-drift-664234](https://labex.io/labs/repair-bootloader-and-kernel-argument-drift-664234) |

> Practice inspecting and repairing a staged kernel command-line argument drift with grubby.

## Steps

1. Introduction
2. Identify the Default Kernel Entry *(checked)* *(locked)*
3. Find the Drift Argument *(checked)* *(locked)*
4. Remove Only the Bad Argument *(checked)* *(locked)*
5. Save the Repaired Arguments *(checked)* *(locked)*
6. Confirm the Final Bootloader State *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Kernel command-line arguments change how the kernel and early userspace start. A wrong argument can cause a boot failure, disable an expected feature, or make a host behave differently after the next reboot.

In this lab, the default kernel entry contains a harmless staged drift argument named `rhce_boot_drift=enabled`. You will inspect the default kernel entry, find the argument in the `args=` line, remove only that argument, and verify that the rest of the entry remains intact.

## 2. Identify the Default Kernel Entry

*Locked on the site. Needs LabEx Pro.*

## 3. Find the Drift Argument

*Locked on the site. Needs LabEx Pro.*

## 4. Remove Only the Bad Argument

*Locked on the site. Needs LabEx Pro.*

## 5. Save the Repaired Arguments

*Locked on the site. Needs LabEx Pro.*

## 6. Confirm the Final Bootloader State

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

