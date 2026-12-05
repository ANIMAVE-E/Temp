# Repair Bootloader Arguments and Device Symptoms

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Boot, Kernel Information, Service Control, Network Interface Inspection |
| Lab page | [https://labex.io/labs/rhel-repair-bootloader-arguments-and-device-symptoms-664481](https://labex.io/labs/rhel-repair-bootloader-arguments-and-device-symptoms-664481) |

> Remove a bad kernel module blacklist, persist a safe device module, and restore a device health check.

## Steps

1. Introduction
2. Restore the Dummy Device Path *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Device symptoms can be caused by current runtime state and by persistent boot configuration. If a required module is blacklisted in kernel arguments, a manual runtime fix may not survive the next boot.

In this challenge, a service expects a safe dummy network device to exist. The device is absent, and the bootloader configuration contains a module blacklist that would keep the problem recurring. You must repair both the current state and the persistent boot configuration.

## 2. Restore the Dummy Device Path

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

