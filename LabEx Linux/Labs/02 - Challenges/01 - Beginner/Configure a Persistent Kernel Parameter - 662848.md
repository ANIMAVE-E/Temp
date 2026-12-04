# Configure a Persistent Kernel Parameter

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 6 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Kernel Information, Terminal File Editing, File Creation, Elevated Privileges |
| Lab page | [https://labex.io/labs/configure-a-persistent-kernel-parameter-662848](https://labex.io/labs/configure-a-persistent-kernel-parameter-662848) |

> Set a runtime kernel parameter, make it persistent with sysctl configuration, and validate the final system state.

## Steps

1. Introduction
2. Enable IPv4 Forwarding Persistently *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A host is being prepared for workloads that require IPv4 packet forwarding. The current runtime value is not suitable, and the setting also needs to survive future restarts through normal `sysctl` configuration.

Your task is to apply the required kernel parameter now and make the setting persistent. This mirrors a common LFCS administration task: change a live kernel tunable, place the setting in the correct configuration path, and validate the final state without relying on command history.

## 2. Enable IPv4 Forwarding Persistently

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

