# Configure On-Demand NFS Access

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Filesystem Mounting, Service Control, Persistent Filesystem Mounts |
| Lab page | [https://labex.io/labs/rhel-configure-on-demand-nfs-access-664519](https://labex.io/labs/rhel-configure-on-demand-nfs-access-664519) |

> Configure autofs to mount a staged NFS export only when the requested path is accessed.

## Steps

1. Introduction
2. Configure the NFS Automount *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Network file systems should not always be mounted permanently. For paths that are used only occasionally, `autofs` can create an on-demand mount that appears when a user accesses the path and later disconnects after it becomes idle.

In this challenge, a local NFS export has already been staged to simulate a small shared reports area. You will configure the client side with `autofs`, verify the shared file is available, and keep the mount out of `/etc/fstab`.

## 2. Configure the NFS Automount

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

