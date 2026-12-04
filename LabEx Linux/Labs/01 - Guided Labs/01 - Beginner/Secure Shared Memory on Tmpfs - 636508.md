# Secure Shared Memory on Tmpfs

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Filesystem Mounting, Security Controls, Command Pipelines, Text Pattern Searching, Permission Modification, File Creation, Elevated Privileges |
| Lab page | [https://labex.io/labs/secure-shared-memory-on-tmpfs-636508](https://labex.io/labs/secure-shared-memory-on-tmpfs-636508) |

> In this lab, you will learn how to secure shared memory on Linux by modifying mount options for /dev/shm. You will practice identifying current settings and applying the noexec flag to prevent unauthorized script execution in temporary storage.

## Steps

1. Introduction
2. Check Current Mount Options *(checked)* *(locked)*
3. Secure Shared Memory with noexec *(checked)* *(locked)*
4. Verify the Security Configuration *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

In Linux, the `/dev/shm` directory is used for **shared memory**. It functions like a temporary file system stored in RAM, which makes it extremely fast.

Because it is backed by memory through `tmpfs`, `/dev/shm` behaves differently from normal disk-backed directories. It is meant for temporary, fast-access data exchange between processes.

However, `/dev/shm` often has permissions that allow any user to create files in it (similar to `/tmp`). This makes it a common target for malicious actors, who may try to hide and execute malicious scripts directly from memory to avoid detection.

To secure your system, you can restrict this directory so that files stored there **cannot be executed**. Mount options such as `noexec` are a classic Linux hardening technique: instead of trusting every writable location, you reduce what those locations are allowed to do.

In this lab, you will:

1. Verify the vulnerability by running a script in `/dev/shm`.
2. Secure the directory using the `noexec` mount option.
3. Confirm that execution is now blocked.

## 2. Check Current Mount Options

*Locked on the site. Needs LabEx Pro.*

## 3. Secure Shared Memory with noexec

*Locked on the site. Needs LabEx Pro.*

## 4. Verify the Security Configuration

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

