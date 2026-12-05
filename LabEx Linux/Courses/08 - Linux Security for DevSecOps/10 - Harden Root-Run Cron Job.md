# Harden Root-Run Cron Job

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | Linux Security for DevSecOps |
| Skills | Scheduled Tasks, File Viewing, File Metadata, Permission Modes, Permission Modification, Elevated Privileges, Privileged Access |
| Lab page | [https://labex.io/labs/linux-harden-root-run-cron-job-662312](https://labex.io/labs/linux-harden-root-run-cron-job-662312) |

> Harden a Linux root-run cron path after a temporary fix by removing an unsafe world-writable directory dependency and keeping the job working.

## Steps

1. Introduction
2. Harden the Cron Execution Path *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

You are reviewing a root-run maintenance job on a Linux host after someone temporarily loosened a directory boundary to get scheduled work moving again. The cron definition itself is simple, but the job now depends on a script path inside a directory that is writable by any local user, which makes the root execution chain unsafe.

Before the host review is closed, you need to identify the weak permission boundary, harden the execution path, and verify that the simulated cron job still runs successfully. This is a common trust-boundary cleanup for privileged automation on Linux systems.

The key risk is that root trusts a path that other local users can modify. Hardening the job means protecting the path root will execute, not merely checking that the script exists.

## 2. Harden the Cron Execution Path

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

