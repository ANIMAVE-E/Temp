# System Identity and OS Version

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | System Identification, Kernel Information, File Viewing, Resource Monitoring |
| Lab page | [https://labex.io/labs/system-identity-and-os-version-636118](https://labex.io/labs/system-identity-and-os-version-636118) |

> In this lab, you will learn how to identify critical system information on Linux, including the kernel version, operating system release details, and system uptime.

## Steps

1. Introduction
2. Check Kernel Version (uname) *(checked)*
3. Check OS Version (/etc/os-release) *(checked)*
4. Check Uptime (uptime) *(checked)*
5. Summary

---

## 1. Introduction

When you log into a Linux server, you need to know what you are driving.

- **Kernel**: The Engine.
- **OS Version**: The Model.
- **Uptime**: How long it's been running.

In this lab, you will check the "Registration Papers" of your Linux system.

This kind of information is often the first thing an administrator gathers on an unfamiliar machine. Before changing anything, it helps to know what system you are on, what software family it belongs to, and how long it has been stable.

## 2. Check Kernel Version (uname)

The **Kernel** is the heart of Linux.

More precisely, the kernel is the core software layer that manages hardware, processes, memory, and many low-level system services. The Linux kernel and the distribution built around it are related, but they are not the same thing.

Use `uname -a` (Unix Name - All) to see details:

```bash
uname -a
```

Output:

```plaintext
Linux labex-instance 5.4.0... x86_64 ... GNU/Linux
```

This tells you the kernel name (`Linux`), version (`5.4.0`), and architecture (`x86_64`).

Architecture matters because it tells you what kind of CPU platform the system is using, which can affect software compatibility and package selection.

*This step is checked by the lab.*

## 3. Check OS Version (/etc/os-release)

What logical "Flavor" (Distribution) is this? (e.g., Ubuntu, CentOS).

Read `/etc/os-release`:

```bash
cat /etc/os-release
```

Output:

```plaintext
PRETTY_NAME="Ubuntu 22.04.4 LTS"
NAME="Ubuntu"
...
```

This confirms you are using **Ubuntu 22.04**.

The distribution name matters because administration tools, package managers, file locations, and defaults can vary between Linux families.

*This step is checked by the lab.*

## 4. Check Uptime (uptime)

How long has the computer been on?

Run `uptime`:

```bash
uptime
```

Output:

```plaintext
 14:30:05 up 2 days,  4:15,  1 user,  load average: ...
```

- **up 2 days**: It's been running for 2 days.
- **load average**: How busy it is (more on this later).

Long uptime can be a sign of stability, but it is not automatically proof that a system is healthy. It is just one clue among many.

*This step is checked by the lab.*

## 5. Summary

In this lab, you learned how to inspect your vehicle. You learned:

- **uname -a**: To check the engine (Kernel).
- **cat /etc/os-release**: To check the brand and model (OS Version).
- **uptime**: To check the dashboard stats (Time running).

Now, whenever you log into a new server, you'll know exactly what you are dealing with!

