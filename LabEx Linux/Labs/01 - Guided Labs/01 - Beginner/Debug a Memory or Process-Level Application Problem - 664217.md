# Debug a Memory or Process-Level Application Problem

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Service Control, Elevated Privileges, Text Stream Editing, File Viewing |
| Lab page | [https://labex.io/labs/debug-a-memory-or-process-level-application-problem-664217](https://labex.io/labs/debug-a-memory-or-process-level-application-problem-664217) |

> Practice inspecting a running process with ps and pmap, repairing an excessive memory allocation setting, and verifying lower RSS after restart.

## Steps

1. Introduction
2. Find the Running Process *(checked)* *(locked)*
3. Measure Resident Memory *(checked)* *(locked)*
4. Inspect Process Memory Mappings *(checked)* *(locked)*
5. Repair the Memory Setting *(checked)* *(locked)*
6. Verify Lower Memory Usage *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Process-level problems are not always crashes. A service can stay active while using far more memory than expected. The workflow is to identify the process, measure it, inspect its mappings, find the setting that drives the behavior, and verify the new process after restart.

In this lab, `rhce-memory-app.service` starts a small program that allocates memory based on `/etc/rhce-memory/app.conf`. The staged value is too high. You will inspect the process and reduce the allocation.

## 2. Find the Running Process

*Locked on the site. Needs LabEx Pro.*

## 3. Measure Resident Memory

*Locked on the site. Needs LabEx Pro.*

## 4. Inspect Process Memory Mappings

*Locked on the site. Needs LabEx Pro.*

## 5. Repair the Memory Setting

*Locked on the site. Needs LabEx Pro.*

## 6. Verify Lower Memory Usage

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

