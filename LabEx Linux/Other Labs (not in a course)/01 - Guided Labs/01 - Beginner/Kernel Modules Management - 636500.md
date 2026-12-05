# Kernel Modules Management

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Kernel Information, Command Pipelines, Text Pattern Searching, Command Help, Elevated Privileges |
| Lab page | [https://labex.io/labs/kernel-modules-management-636500](https://labex.io/labs/kernel-modules-management-636500) |

> In this lab, you will learn how to manage Linux kernel modules. You will inspect currently loaded modules using lsmod, view detailed module information with modinfo, and safely load and unload modules using modprobe.

## Steps

1. Introduction
2. List Loaded Modules *(checked)* *(locked)*
3. Inspect Module Details *(checked)* *(locked)*
4. Load and Unload Modules *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

The Linux Kernel is like a **Smartphone**. It comes with basic features (calling, texting), but you often need extra features (games, flashlight, maps).

In Linux, these extra features are called **kernel modules**.

Modules are pieces of code such as hardware drivers or filesystem support that can often be loaded and unloaded **on the fly**, without rebooting the computer.

A module is not just an ordinary program. It runs in kernel space, which means it becomes part of the operating system's core at runtime. That is why module management is powerful and also why it usually requires administrative privileges.

This is one of Linux's practical strengths. The kernel can stay flexible without compiling every possible feature directly into the core.

In this lab, you will act as the Phone Administrator. You will:

1. **Check Installed Apps** (`lsmod`): See what is currently running.
2. **Read App Details** (`modinfo`): See who made the app and what it does.
3. **Install/Uninstall Apps** (`modprobe`): Add or remove functionality safely.

## 2. List Loaded Modules

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect Module Details

*Locked on the site. Needs LabEx Pro.*

## 4. Load and Unload Modules

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

