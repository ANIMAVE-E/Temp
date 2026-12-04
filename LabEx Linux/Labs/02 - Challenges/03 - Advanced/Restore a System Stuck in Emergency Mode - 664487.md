# Restore a System Stuck in Emergency Mode

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Boot, Filesystem Inspection, Filesystem Mounting, Persistent Filesystem Mounts |
| Lab page | [https://labex.io/labs/rhel-restore-a-system-stuck-in-emergency-mode-664487](https://labex.io/labs/rhel-restore-a-system-stuck-in-emergency-mode-664487) |

> Repair default target and fstab drift so a RHEL system can boot normally with its required data mount.

## Steps

1. Introduction
2. Recover the Boot Path and Data Mount *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Systems commonly fall into emergency mode because a required local file system cannot mount, the default systemd target was changed, or both problems exist together. A good recovery fixes persistent configuration, not just the current shell.

In this challenge, a host has boot-target drift and a broken persistent data mount. You must inspect the default target, validate `/etc/fstab`, discover the correct file-system identity, restore the mount, and set the host back to the normal multi-user boot path.

## 2. Recover the Boot Path and Data Mount

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

