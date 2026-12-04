# Create a Simple systemd Service

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Service Control, Service Definitions, Command Execution, File Metadata, Permission Modes, File Creation, Output Duplication, System Journal, System Boot |
| Lab page | [https://labex.io/labs/create-a-simple-systemd-service-663381](https://labex.io/labs/create-a-simple-systemd-service-663381) |

> Learn how to turn a simple script into a systemd service by writing a unit file, reloading systemd, starting the service, and enabling it.

## Steps

1. Introduction
2. Understand the Command Behind the Service *(checked)* *(locked)*
3. Write the Service Unit *(checked)* *(locked)*
4. Reload systemd and Validate the Unit *(checked)* *(locked)*
5. Start the Service and Inspect Logs *(checked)* *(locked)*
6. Enable the Service for Boot *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

A systemd service starts with a unit file. The unit file tells systemd what command to run, which user should run it, where it should run, and whether it can be enabled for boot. In the previous lifecycle lab, you managed a prepared service. In this lab, you will create the service definition yourself.

You will work with a small Python worker script in `/home/labex/project`. You will run it once by hand to understand the command, write `/etc/systemd/system/lfcs-custom.service`, reload systemd, validate the unit, start the service, inspect its logs, and enable it for boot. The goal is to learn the minimum reliable path from a normal script to a managed service.

## 2. Understand the Command Behind the Service

*Locked on the site. Needs LabEx Pro.*

## 3. Write the Service Unit

*Locked on the site. Needs LabEx Pro.*

## 4. Reload systemd and Validate the Unit

*Locked on the site. Needs LabEx Pro.*

## 5. Start the Service and Inspect Logs

*Locked on the site. Needs LabEx Pro.*

## 6. Enable the Service for Boot

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

