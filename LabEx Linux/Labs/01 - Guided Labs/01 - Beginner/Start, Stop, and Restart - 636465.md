# Start, Stop, and Restart

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Network Connection Inspection, Text Pattern Searching, Elevated Privileges, Connectivity Testing, Process Inspection |
| Lab page | [https://labex.io/labs/start-stop-and-restart-636465](https://labex.io/labs/start-stop-and-restart-636465) |

> In this lab, you will learn how to manage the lifecycle of system services in Linux. You will practice stopping, starting, and restarting the Apache2 web server to understand service control operations.

## Steps

1. Introduction
2. Stop Service (systemctl stop) *(checked)* *(locked)*
3. Verify Port Closed (netstat) *(checked)* *(locked)*
4. Start Service (systemctl start) *(checked)* *(locked)*
5. Restart Service (systemctl restart) *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Services need to be managed across their lifecycle. A service may be installed on disk, but that does not automatically mean it is currently running.

This distinction matters in Linux operations. A **process** is a running instance of a program, while a **service** is the managed unit that tells `systemd` how that program should be started, stopped, restarted, and supervised.

- **Stop**: Halt the service.
- **Start**: Launch the service.
- **Restart**: Stop and Start immediately (Get a new Process ID).

In this lab, you will control the **Apache2** web server and see how service state is connected to network behavior.

## 2. Stop Service (systemctl stop)

*Locked on the site. Needs LabEx Pro.*

## 3. Verify Port Closed (netstat)

*Locked on the site. Needs LabEx Pro.*

## 4. Start Service (systemctl start)

*Locked on the site. Needs LabEx Pro.*

## 5. Restart Service (systemctl restart)

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

