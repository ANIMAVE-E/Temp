# Cron Jobs and Scheduled Tasks

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | File Viewing, Privileged Access, Scheduled Tasks, File Metadata, Permission Modes, Output Redirection, Command Execution, Remediation Validation |
| Lab page | [https://labex.io/labs/linux-cron-jobs-and-scheduled-tasks-656182](https://labex.io/labs/linux-cron-jobs-and-scheduled-tasks-656182) |

> In this lab, you will learn how to hijack automated system maintenance tasks by enumerating root Cron jobs, locating poorly secured writable scripts, and injecting a command payload to gain high privileges.

## Steps

1. Introduction
2. Enumerate Cron Jobs *(checked)* *(locked)*
3. Identify Writable Scripts *(checked)* *(locked)*
4. Inject a Root Command Payload *(checked)* *(locked)*
5. Wait for the Root-Owned Task to Run *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In Linux systems, administrators frequently use automated task schedulers to perform routine maintenance, backups, and system updates. The most common utility for this purpose is Cron. While Cron is incredibly useful, misconfigured scheduled tasks can introduce severe security vulnerabilities.

Scheduled tasks are dangerous when trust and write access do not align. If a privileged task executes something that lower-privileged users can modify, the schedule becomes a delayed privilege-escalation mechanism.

In this lab, you will explore a scenario where a system administrator has created a maintenance script that runs automatically as the `root` user. However, the administrator accidentally left the file permissions too loose. You will learn how to identify this misconfiguration, understand its implications, and exploit it by injecting your own command payload to escalate your privileges from a standard user to `root`.

## 2. Enumerate Cron Jobs

*Locked on the site. Needs LabEx Pro.*

## 3. Identify Writable Scripts

*Locked on the site. Needs LabEx Pro.*

## 4. Inject a Root Command Payload

*Locked on the site. Needs LabEx Pro.*

## 5. Wait for the Root-Owned Task to Run

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

