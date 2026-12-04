# Read-Only Config Mount

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Inspection, Bind Mounts, Container Lifecycle, Terminal File Editing, Connectivity Testing, Access Control Models |
| Lab page | [https://labex.io/labs/read-only-config-mount-662479](https://labex.io/labs/read-only-config-mount-662479) |

> Protect a mounted production configuration file by changing a Docker bind mount to read-only while preserving service startup.

## Steps

1. Introduction
2. Protect the Config Mount *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A notification service reads its production configuration from the host. During an incident review, the team found that the container can write back to the same host config file even though it only needs to read it at startup.

The boundary is the direction of trust for a host config file: the container may consume it, but should not modify it. In this challenge, you will inspect the bind mount, update the run script to make the config mount read-only, recreate the container, and verify that the service still starts with the mounted configuration.

## 2. Protect the Config Mount

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

