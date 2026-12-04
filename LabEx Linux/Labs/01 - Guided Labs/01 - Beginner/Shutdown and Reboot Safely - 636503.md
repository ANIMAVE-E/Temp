# Shutdown and Reboot Safely

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Boot, Service Control, Elevated Privileges, File Metadata, Time Synchronization, File Viewing, Filesystem Paths |
| Lab page | [https://labex.io/labs/shutdown-and-reboot-safely-636503](https://labex.io/labs/shutdown-and-reboot-safely-636503) |

> In this lab, you will learn how to safely manage system power states in Linux. You will practice scheduling a reboot, checking broadcast messages, and canceling pending shutdown operations to prevent data loss.

## Steps

1. Introduction
2. Schedule a Delayed Reboot *(checked)* *(locked)*
3. Verify the Shutdown Schedule *(checked)* *(locked)*
4. Cancel the Pending Shutdown *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

Shutting down a Linux server is not just a power action. The operating system may still be writing files, flushing buffers, closing network sessions, and stopping services in the correct order.

This is why safe shutdown exists at all. Modern systems keep a lot of state in memory and coordinate many services at once, so an orderly stop is part of protecting data integrity.

The `shutdown` command coordinates this process. It allows you to:

1. **Set a Timer**: Tell everyone "We are landing in 10 minutes."
2. **Broadcast Warnings**: Send messages to all screens.
3. **Abort Landing**: Cancel the shutdown if plans change.

In this lab, you will practice setting a **Countdown** (a scheduled reboot) and then using the **Cancel Command** to stop it before it executes.

## 2. Schedule a Delayed Reboot

*Locked on the site. Needs LabEx Pro.*

## 3. Verify the Shutdown Schedule

*Locked on the site. Needs LabEx Pro.*

## 4. Cancel the Pending Shutdown

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

