# Configure Reliable Scheduled Cleanup

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | File Creation, Text Stream Editing, File Removal, Service Definitions, Scheduled Tasks, Service Control |
| Lab page | [https://labex.io/labs/rhel-configure-reliable-scheduled-cleanup-664534](https://labex.io/labs/rhel-configure-reliable-scheduled-cleanup-664534) |

> Create a cleanup script and systemd timer that remove stale cache files while preserving recent data and logs.

## Steps

1. Introduction
2. Schedule the Cleanup Job *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Scheduled maintenance should be repeatable, observable, and narrow in scope. A cleanup job that deletes too much is dangerous, while a job that cannot be triggered or checked is difficult to operate.

In this challenge, a cache directory contains stale and recent files. You will create a cleanup script, run it once, and configure a systemd timer so the cleanup remains scheduled.

## 2. Schedule the Cleanup Job

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

