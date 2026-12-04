# Configure Scheduled Maintenance and Boot Defaults

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Boot, Service Definitions, Service Control, File Removal |
| Lab page | [https://labex.io/labs/rhel-configure-scheduled-maintenance-and-boot-defaults-664520](https://labex.io/labs/rhel-configure-scheduled-maintenance-and-boot-defaults-664520) |

> Set the correct default boot target and configure a persistent systemd timer for a cleanup maintenance job.

## Steps

1. Introduction
2. Configure the Boot Target and Cleanup Timer *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Boot defaults and scheduled maintenance are part of day-to-day Linux administration. A server should boot into the correct target, and recurring cleanup jobs should be managed by systemd so their schedule, persistence, and execution state are visible.

In this challenge, the default boot target is wrong for a server handoff, and a cleanup script exists without a service or timer. You will set the correct boot default, create the systemd units, enable the timer, and run the cleanup once.

## 2. Configure the Boot Target and Cleanup Timer

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

