# Diagnose and Repair a Failed Boot Service

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, System Boot, File Viewing, System Journal, Service Definitions, File Copying, Text Stream Editing |
| Lab page | [https://labex.io/labs/diagnose-and-repair-a-failed-boot-service-664218](https://labex.io/labs/diagnose-and-repair-a-failed-boot-service-664218) |

> Practice diagnosing an enabled boot-time systemd service failure, identifying configuration drift, and restoring the service.

## Steps

1. Introduction
2. Find the Failed Boot-Time Unit *(checked)* *(locked)*
3. Read Unit State and Logs *(checked)* *(locked)*
4. Inspect the Unit and Configuration *(checked)* *(locked)*
5. Repair the Readiness Setting *(checked)* *(locked)*
6. Verify the Boot Service State *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

An enabled service that fails during boot can leave a host in a degraded state. The repair workflow is not just "restart it"; you need to identify the failed unit, read the exit status and journal, inspect the configuration that caused the failure, then restart and clear the failed state.

In this lab, an enabled demo service is failed because its configuration says boot readiness is disabled. You will diagnose the failed unit and repair the setting without rebooting the VM.

## 2. Find the Failed Boot-Time Unit

*Locked on the site. Needs LabEx Pro.*

## 3. Read Unit State and Logs

*Locked on the site. Needs LabEx Pro.*

## 4. Inspect the Unit and Configuration

*Locked on the site. Needs LabEx Pro.*

## 5. Repair the Readiness Setting

*Locked on the site. Needs LabEx Pro.*

## 6. Verify the Boot Service State

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

