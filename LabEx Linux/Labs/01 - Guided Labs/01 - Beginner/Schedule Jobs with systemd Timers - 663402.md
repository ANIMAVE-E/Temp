# Schedule Jobs with systemd Timers

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Scheduled Tasks, Log Viewing, Service Definitions, File Creation, Service Control, Command Execution, Output Duplication, Text Pattern Searching, System Journal, Text Counting |
| Lab page | [https://labex.io/labs/schedule-jobs-with-systemd-timers-663402](https://labex.io/labs/schedule-jobs-with-systemd-timers-663402) |

> Learn how to schedule a oneshot service with a systemd timer, inspect timer state, and verify scheduled execution.

## Steps

1. Introduction
2. Test the Scheduled Command *(checked)* *(locked)*
3. Create the oneshot Service *(checked)* *(locked)*
4. Create the Timer Unit *(checked)* *(locked)*
5. Start and Inspect the Timer *(checked)* *(locked)*
6. Verify Timer Execution *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Systemd timers are another way to schedule work on Linux. A timer does not usually run a shell command directly. Instead, it activates a systemd service unit. This gives scheduled jobs the same logging, status, dependency, and enablement model as other systemd-managed work.

In this lab, you will schedule a small script with a oneshot service and a timer unit. You will test the script first, create `lfcs-timer-task.service`, create `lfcs-timer-task.timer`, start the timer, inspect timer state, and verify that systemd activated the service. This builds on the cron lab by showing a more systemd-native scheduling workflow.

## 2. Test the Scheduled Command

*Locked on the site. Needs LabEx Pro.*

## 3. Create the oneshot Service

*Locked on the site. Needs LabEx Pro.*

## 4. Create the Timer Unit

*Locked on the site. Needs LabEx Pro.*

## 5. Start and Inspect the Timer

*Locked on the site. Needs LabEx Pro.*

## 6. Verify Timer Execution

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

