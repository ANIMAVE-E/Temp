# Repair the Service Command

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Definitions, Service Control, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-repair-the-service-command-664895](https://labex.io/labs/linux-repair-the-service-command-664895) |

> Fix a systemd unit that points to the wrong executable and restore the service.

## Steps

1. Introduction
2. Repair the Service Command *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A service can fail even when the application script itself is healthy. If the `systemd` unit points to the wrong command, `systemd` cannot start the service until the unit is corrected and reloaded.

In this challenge, a dispatch service is installed but failed because its unit points to the wrong executable path. Your job is to leave the unit pointing to the valid executable and the service restored.

## 2. Repair the Service Command

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

