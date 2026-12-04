# Installing and Removing Software

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Package Lifecycle, Elevated Privileges, Package Inspection, Command Execution, Command Lookup |
| Lab page | [https://labex.io/labs/installing-and-removing-software-636458](https://labex.io/labs/installing-and-removing-software-636458) |

> In this lab, you will learn how to manage software packages on Ubuntu Linux using the APT package manager, covering installation, verification, removal, and purging.

## Steps

1. Introduction
2. Install Software (apt install) *(checked)*
3. Verify Installation *(checked)*
4. Remove Software (apt remove) *(checked)*
5. Purge Software (apt purge) *(checked)*
6. Summary

---

## 1. Introduction

In this lab, you will manage software packages using `apt`.

Installing software on Linux is different from double-clicking an installer on a desktop system. The package manager keeps track of package files, dependencies, and configuration state. That means installing and removing software is part of overall system administration, not just a one-time setup action.

This lab uses the small tool `tree`, which is helpful for learning because it is easy to install, easy to run, and easy to remove. The same lifecycle applies to much larger software such as web servers, databases, and monitoring agents.

You will perform a full lifecycle for the tool `tree`:

1. **Install** (`install`).
2. **Verify** (Run it).
3. **Remove** (`remove`).
4. **Purge** (`purge` config files).

These are essential skills for system administration.

## 2. Install Software (apt install)

Install `tree`, a directory visualization tool.

When you run `apt install`, APT checks the package index, resolves dependencies, downloads the required package files, and asks for confirmation before changing the system.

```bash
sudo apt install tree
```

Type `y` if prompted to verify.

*This step is checked by the lab.*

## 3. Verify Installation

Check if `tree` works. Verifying by running the program is important because package installation success and practical usability are related but not identical ideas. Good administrators confirm both.

```bash
tree
```

To limit depth (cleaner output):

```bash
tree -L 1
```

If it shows a directory tree, success. The command is now available in your shell because the package manager placed the executable in a directory that is already on your `PATH`.

*This step is checked by the lab.*

## 4. Remove Software (apt remove)

Delete the app, but keep configuration files.

```bash
sudo apt remove tree
```

Verify it's gone:

```bash
tree
```

(Should say `command not found`).

That message does not mean the shell is broken. It means the executable is no longer present in the directories the shell searches when you type a command.

*This step is checked by the lab.*

## 5. Purge Software (apt purge)

Deep clean: remove the package and its configuration files.

```bash
sudo apt purge tree
```

**Remove vs Purge:**

- `remove`: Binaries only.
- `purge`: Binaries + Config files.

The distinction matters because Linux assumes that administrators may temporarily remove software and later reinstall it. Keeping configuration files can be useful when you want the software to come back with the same settings. Purging is better when you want a clean reset.

*This step is checked by the lab.*

## 6. Summary

In this lab, you have successfully learned the lifecycle of software management on a Linux system using APT. You have practiced:

1. **Installing** software with `sudo apt install`.
2. **Verifying** the installation by running the command.
3. **Removing** the software binaries with `sudo apt remove`.
4. **Purging** the software to remove all traces, including configuration files, with `sudo apt purge`.

Understanding the difference between `remove` and `purge` is a key skill for keeping your Linux system clean and organized. You can now see package management as a lifecycle: install, verify, remove, and fully clean up when needed.

