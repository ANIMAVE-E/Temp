# Reloading Configuration without Downtime

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Process Inspection, Terminal File Editing |
| Lab page | [https://labex.io/labs/reloading-configuration-without-downtime-636464](https://labex.io/labs/reloading-configuration-without-downtime-636464) |

> In this lab, you will learn how to apply configuration changes to a running service without interrupting its availability using systemctl reload. You will verify that the service process ID (PID) remains constant.

## Steps

1. Introduction
2. Check PID and Edit Config *(checked)* *(locked)*
3. Reload Service (systemctl reload) *(checked)* *(locked)*
4. Verify PID (Unchanged) *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

Some services can update their configuration without fully stopping. This is valuable because it reduces or avoids downtime.

- **Restart**: Stop and Start (Disruptive, PID changes).
- **Reload**: Read new config while running (Zero downtime, PID stays same).

This distinction is especially important in operations work. Restart is simple but disruptive. Reload is safer for availability when the service supports it.

In this lab, you will reload **Apache2** configuration.

## 2. Check PID and Edit Config

*Locked on the site. Needs LabEx Pro.*

## 3. Reload Service (systemctl reload)

*Locked on the site. Needs LabEx Pro.*

## 4. Verify PID (Unchanged)

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

