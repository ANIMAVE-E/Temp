# Resolve SELinux and Containerized Service Failure

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Container Lifecycle, Container Inspection, Bind Mounts, Container Security |
| Lab page | [https://labex.io/labs/rhel-resolve-selinux-and-containerized-service-failure-664469](https://labex.io/labs/rhel-resolve-selinux-and-containerized-service-failure-664469) |

> Troubleshoot a systemd-managed Podman service that fails because SELinux blocks mounted container data.

## Steps

1. Introduction
2. Restore the Podman Worker Service *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Container service failures often involve more than the image name. A unit can call Podman correctly, but SELinux can still prevent the confined container process from reading or writing bind-mounted host paths.

In this challenge, a systemd-managed Podman workload should start a container, keep a port mapping in place, and write a readiness marker into a host directory. You must inspect the service, Podman output, SELinux state, and mounted path contexts, then repair the volume labeling while keeping SELinux enforcing.

## 2. Restore the Podman Worker Service

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

