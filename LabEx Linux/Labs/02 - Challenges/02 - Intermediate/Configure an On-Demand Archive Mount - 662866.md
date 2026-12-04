# Configure an On-Demand Archive Mount

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Persistent Filesystem Mounts, Filesystem Mounting, Service Control, File Viewing |
| Lab page | [https://labex.io/labs/configure-an-on-demand-archive-mount-662866](https://labex.io/labs/configure-an-on-demand-archive-mount-662866) |

> Configure a systemd automount for a provided archive filesystem image and verify access-triggered mounting.

## Steps

1. Introduction
2. Configure the Archive Automount *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Archive data is stored in a local ext4 image, but it should not be mounted during normal boot. Operators want the archive path to become available automatically only when someone accesses it.

Your task is to configure a systemd-backed automount for the provided archive image. This exercise focuses on persistent mount configuration, `x-systemd.automount`, and validating that file access triggers the mount.

## 2. Configure the Archive Automount

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

