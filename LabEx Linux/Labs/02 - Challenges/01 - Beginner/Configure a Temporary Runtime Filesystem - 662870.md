# Configure a Temporary Runtime Filesystem

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 10 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Filesystem Mounting, Persistent Filesystem Mounts, Permission Modes, File Ownership, Group Membership |
| Lab page | [https://labex.io/labs/configure-a-temporary-runtime-filesystem-662870](https://labex.io/labs/configure-a-temporary-runtime-filesystem-662870) |

> Mount a size-limited tmpfs cache with the required ownership, permissions, and persistent fstab entry.

## Steps

1. Introduction
2. Mount the Runtime Cache *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

An application needs a runtime cache that is fast, temporary, and capped so it cannot consume unbounded disk space. The target directory exists, but it is still an ordinary directory on the root filesystem.

Your task is to mount a tmpfs at the cache path, apply the required size and permission options, and make the configuration persistent through `/etc/fstab`. This is a focused LFCS-style exercise in virtual filesystems, mount options, and persistence checks.

## 2. Mount the Runtime Cache

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

