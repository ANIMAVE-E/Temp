# Rescue Mode Concepts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Boot, File Viewing, Text Pattern Searching, Filesystem Paths |
| Lab page | [https://labex.io/labs/rescue-mode-concepts-636501](https://labex.io/labs/rescue-mode-concepts-636501) |

> In this lab, you will learn how to inspect GRUB configurations to understand how Linux boots. You will explore the grub.cfg file, identify kernel boot parameters, and understand the 'ro' flag used in rescue scenarios.

## Steps

1. Introduction
2. Examine GRUB Configuration *(checked)* *(locked)*
3. Identify Kernel Boot Line *(checked)* *(locked)*
4. Understand Boot Parameters *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

Imagine you lost the keys to your house (Root Password). How do you get in?

In Linux, bootloaders and kernel parameters are part of that recovery path. When administrators talk about rescue mode, single-user mode, or boot-time recovery, they are usually talking about changing how the system starts so they can regain control.

This is why boot-time recovery is powerful: you are changing the startup path before the normal login and service flow fully takes over. In some failure cases, that is the only practical way to recover access.

To do this, you need to edit the "Startup Recipe" that the computer follows. This recipe is stored in GRUB (the bootloader).

In this lab, you will not actually reboot the machine, but you will learn where the boot recipe is defined and which parameters matter during recovery.

## 2. Examine GRUB Configuration

*Locked on the site. Needs LabEx Pro.*

## 3. Identify Kernel Boot Line

*Locked on the site. Needs LabEx Pro.*

## 4. Understand Boot Parameters

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

