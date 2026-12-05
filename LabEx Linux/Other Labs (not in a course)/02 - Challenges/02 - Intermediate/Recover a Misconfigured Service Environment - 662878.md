# Recover a Misconfigured Service Environment

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, System Journal, Environment Variables, Terminal File Editing, Connectivity Testing |
| Lab page | [https://labex.io/labs/recover-a-misconfigured-service-environment-662878](https://labex.io/labs/recover-a-misconfigured-service-environment-662878) |

> Diagnose a failed systemd service caused by a bad environment file, fix it, restart the service, and enable it.

## Steps

1. Introduction
2. Restore the Status Service *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A small internal status service is installed on the host, but it is not running after a handoff. The systemd unit exists and points to an environment file, so the likely problem is not the service code itself but the configuration passed into it at startup.

Your task is to inspect the failed service, identify the bad environment setting, apply the minimal correction, and restore the service under systemd. Success means the service is active, enabled for future starts, and serving the expected local health endpoint.

## 2. Restore the Status Service

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

