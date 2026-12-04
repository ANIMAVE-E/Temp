# Debug a Crashing Application Process

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, System Journal, Kernel Messages, Text Stream Editing |
| Lab page | [https://labex.io/labs/rhel-debug-a-crashing-application-process-664477](https://labex.io/labs/rhel-debug-a-crashing-application-process-664477) |

> Use service status, journal output, and coredump evidence to repair a crashing application configuration.

## Steps

1. Introduction
2. Recover the Crashing Application *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A crashing service should be handled as an evidence problem before it becomes an editing problem. `systemctl status`, `journalctl`, and `coredumpctl` can show whether a process exited normally, failed validation, or crashed with a signal.

In this challenge, a small application service crashes during startup because its configuration selects a diagnostic crash path. You must inspect the failure evidence, choose the supported non-crashing mode from the configuration file, restart the service, and verify the health marker.

## 2. Recover the Crashing Application

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

