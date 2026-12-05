# Restore a Failed Service

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Service Definitions, Process Inspection |
| Lab page | [https://labex.io/labs/rhel-restore-a-failed-service-664528](https://labex.io/labs/rhel-restore-a-failed-service-664528) |

> Diagnose and repair a failed systemd service so it starts now, remains enabled, and produces the expected runtime status file.

## Steps

1. Introduction
2. Restore the Status Service *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Service failures are common after handoffs because a unit file may reference the wrong executable, the wrong environment file, or an incomplete runtime directory. A system administrator must be able to inspect systemd evidence, repair the unit, reload systemd, and confirm the service is both running and enabled.

In this challenge, a small status service has been staged but fails to start. You will diagnose the failed unit, correct its configuration, start it now, and make it persistent for the next boot.

## 2. Restore the Status Service

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

