# Create a Systemd Timer for Health Checks

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Definitions, Scheduled Tasks, Service Control, Terminal File Editing |
| Lab page | [https://labex.io/labs/create-a-systemd-timer-for-health-checks-662874](https://labex.io/labs/create-a-systemd-timer-for-health-checks-662874) |

> Create and enable a systemd service and timer that run a local health check script on the required schedule.

## Steps

1. Introduction
2. Create the Health Check Timer *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

An application host has a local health check script installed, but the operations handoff is missing the recurring systemd timer that should run it. The script can already record a health result; the missing work is the persistent timer and service unit that make the check run under systemd.

Your task is to create a small oneshot service and a matching timer, enable the timer, and prove that the health check can run successfully. This mirrors a common LFCS administration workflow: convert an operational schedule requirement into systemd unit files, reload systemd, enable the timer, and validate the final system state.

## 2. Create the Health Check Timer

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

