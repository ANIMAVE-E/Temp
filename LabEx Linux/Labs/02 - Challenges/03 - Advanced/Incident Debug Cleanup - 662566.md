# Incident Debug Cleanup

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Compose Services, Compose Lifecycle, Container Lifecycle, Port Publishing, File Removal, Connectivity Testing, Attack Surface |
| Lab page | [https://labex.io/labs/incident-debug-cleanup-662566](https://labex.io/labs/incident-debug-cleanup-662566) |

> Clean up a temporary Docker Compose incident override that exposes a debug service and leaves a bypass flag enabled.

## Steps

1. Introduction
2. Remove the Incident Override *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A checkout support stack was changed during an incident. The temporary Compose override enabled a debug HTTP service and set an application bypass flag so responders could inspect the system quickly.

The incident is over, so the emergency runtime shape should no longer be the default. Your task is to return the stack to normal operation: the debug entry point should be gone, the bypass flag should no longer be part of the default Compose config, and the app and worker should still run.

## 2. Remove the Incident Override

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

