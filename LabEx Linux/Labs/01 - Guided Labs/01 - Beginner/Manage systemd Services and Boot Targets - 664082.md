# Manage systemd Services and Boot Targets

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, System Boot, File Viewing, File Creation, Permission Modification, Service Definitions, Filesystem Links |
| Lab page | [https://labex.io/labs/manage-systemd-services-and-boot-targets-664082](https://labex.io/labs/manage-systemd-services-and-boot-targets-664082) |

> Practice systemd service unit loading, start/stop/status, enable/disable, and default target inspection.

## Steps

1. Introduction
2. Inspect systemd Context *(checked)* *(locked)*
3. Create and Load a Service Unit *(checked)* *(locked)*
4. Start and Inspect the Service *(checked)* *(locked)*
5. Enable the Service at Boot *(checked)* *(locked)*
6. Inspect Targets and Clean Up Enablement *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

RHEL systems use systemd to manage services and boot targets. RHCSA-style administration expects you to inspect service state, start and stop services, enable or disable services at boot, reload unit files, and understand the default target used during startup.

In this lab, you will create a safe custom oneshot service named `rhcsa-demo.service`. The service writes a small state file under `/var/tmp`, so you can see exactly when systemd starts and stops it. You will not reboot the VM; boot target work is limited to inspecting and setting the persistent default target.

## 2. Inspect systemd Context

*Locked on the site. Needs LabEx Pro.*

## 3. Create and Load a Service Unit

*Locked on the site. Needs LabEx Pro.*

## 4. Start and Inspect the Service

*Locked on the site. Needs LabEx Pro.*

## 5. Enable the Service at Boot

*Locked on the site. Needs LabEx Pro.*

## 6. Inspect Targets and Clean Up Enablement

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

