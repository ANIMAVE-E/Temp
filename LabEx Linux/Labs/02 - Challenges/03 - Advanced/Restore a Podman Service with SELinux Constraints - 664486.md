# Restore a Podman Service with SELinux Constraints

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, System Journal, Container Lifecycle, Container Inspection, Bind Mounts, Container Security |
| Lab page | [https://labex.io/labs/rhel-restore-a-podman-service-with-selinux-constraints-664486](https://labex.io/labs/rhel-restore-a-podman-service-with-selinux-constraints-664486) |

> Repair a Podman systemd service whose host volume is blocked by SELinux labeling and restore its worker marker.

## Steps

1. Introduction
2. Restore the Podman Worker *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Podman services on SELinux-enforcing systems need both correct systemd lifecycle handling and correct host-volume labeling. A container command can be valid while SELinux prevents it from reading or writing the mounted data.

In this challenge, a Podman worker service is already defined, but it fails because its host data directory is mounted without a container-accessible SELinux label. You must inspect the service, confirm the SELinux constraint, repair the volume access safely, and restart the worker.

## 2. Restore the Podman Worker

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

