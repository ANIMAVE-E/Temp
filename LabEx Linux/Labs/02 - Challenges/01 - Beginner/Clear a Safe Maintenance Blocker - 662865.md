# Clear a Safe Maintenance Blocker

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 7 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | File Removal, Command Execution, Log Viewing, Elevated Privileges |
| Lab page | [https://labex.io/labs/clear-a-safe-maintenance-blocker-662865](https://labex.io/labs/clear-a-safe-maintenance-blocker-662865) |

> Identify and remove only the stale maintenance lock, run the maintenance script, and preserve unrelated lock files.

## Steps

1. Introduction
2. Clear the Cache Refresh Blocker *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A routine cache refresh did not run during an operations handoff because a stale lock file was left behind by an interrupted maintenance job. The refresh script is installed and safe to run, but it refuses to proceed while its own lock file exists.

Your task is to identify the specific stale blocker, remove only that blocker, run the maintenance script, and confirm the expected log entry. This is a small recovery task where precision matters: clearing the wrong lock or deleting unrelated files would be unsafe.

## 2. Clear the Cache Refresh Blocker

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

