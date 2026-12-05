# Repair a Failed Systemd Service

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 6 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Service Definitions, System Journal, Connectivity Testing |
| Lab page | [https://labex.io/labs/repair-a-failed-systemd-service-662858](https://labex.io/labs/repair-a-failed-systemd-service-662858) |

> Diagnose a failed systemd service, repair its unit configuration, start it successfully, and enable it for future boots.

## Steps

1. Introduction
2. Restore the Status API Service *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A small internal status service was prepared for an operations handoff, but it is not running. The service is managed by `systemd`, and the team expects it to answer a local health check before the host is returned to normal use.

Your task is to troubleshoot the failed service from the system state, repair the unit configuration, start the service, and make sure it is enabled for future boots. This is a typical LFCS-style service recovery task: diagnose the failure, apply the minimal fix, and validate the final service state.

## 2. Restore the Status API Service

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

