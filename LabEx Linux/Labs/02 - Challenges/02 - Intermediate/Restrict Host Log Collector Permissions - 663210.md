# Restrict Host Log Collector Permissions

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | User Accounts, Group Membership, File Ownership, Permission Modes, Permission Modification, Elevated Privileges, Privileged Access, Remediation Validation |
| Lab page | [https://labex.io/labs/restrict-host-log-collector-permissions-663210](https://labex.io/labs/restrict-host-log-collector-permissions-663210) |

> Remove broad sudo and write access from a local log collector while preserving read-only access to staged host logs.

## Steps

1. Introduction
2. Restrict Host Log Collector Permissions *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Host-level log collectors often need narrow read access to specific diagnostic files. If the collector can write those logs or use broad passwordless sudo, a read-only triage identity becomes a host escalation path.

In this challenge, a challenge-owned local collector identity has more access than the staged log review requires. Your task is to keep the required log reads available while removing write access, sensitive-file access, and broad sudo.

## 2. Restrict Host Log Collector Permissions

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

