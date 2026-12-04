# Create a Safe SystemTap Diagnostic Probe

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Kernel Information, Kernel Messages, Log Viewing |
| Lab page | [https://labex.io/labs/rhel-create-a-safe-systemtap-diagnostic-probe-664476](https://labex.io/labs/rhel-create-a-safe-systemtap-diagnostic-probe-664476) |

> Create and run a bounded SystemTap smoke probe that collects short evidence without leaving tracing active.

## Steps

1. Introduction
2. Build a Bounded SystemTap Probe *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Dynamic tracing is useful during production incidents, but an unsafe probe can create a new outage. A diagnostic probe should be narrow, bounded, and leave behind enough output for another administrator to understand what was tested.

In this challenge, you must create a small SystemTap probe that proves tracing readiness without watching broad kernel activity or waiting for manual interruption. The probe should run briefly, print a few sample lines, exit on its own, and save the evidence in the project directory.

## 2. Build a Bounded SystemTap Probe

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

