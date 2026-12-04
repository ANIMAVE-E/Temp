# Verify Hydra Installation

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 5 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Package Lifecycle, Command Lookup, Command Structure |
| Lab page | [https://labex.io/labs/hydra-verify-hydra-installation-549983](https://labex.io/labs/hydra-verify-hydra-installation-549983) |

> In this challenge, you will verify your Hydra installation. This hands-on exercise ensures that Hydra is correctly set up and ready for use. Follow the provided steps to confirm the installation and begin exploring Hydra's capabilities.

## Steps

1. Introduction
2. Verify Hydra Installation *(checked)*
3. Summary

---

## 1. Introduction

In this challenge, you'll verify the installation of Hydra, a tool reported as not working by a colleague. Your task is to use the `which` command to confirm Hydra is installed and determine its full executable path. This information will then be used to update your colleague's system PATH.

The challenge requires you to execute `which hydra` in the terminal and ensure the output displays the correct path to the Hydra executable, which should be `/usr/bin/hydra`. Successful completion involves confirming Hydra's presence and verifying its location.

## 2. Verify Hydra Installation

A colleague reports Hydra isn't working. Verify it's installed and find its location to update their system PATH.

### Tasks

Hydra is installed automatically during environment setup; you do not need to download or install it.

- Verify the prepared Hydra installation.
- Use the `which` command to confirm Hydra is installed and output its full executable path.

### Requirements

1. Execute the `which hydra` command in the terminal.
2. Ensure the output displays the full path to the Hydra executable.

### Examples

If Hydra is installed, the output should look like:

```
/usr/bin/hydra
```

### Hints

The `which` command searches your system's PATH for the executable.

*This step is checked by the lab.*

## 3. Summary

In this challenge, the goal is to verify the installation of Hydra and determine its executable path. The task involves using the `which` command to locate the Hydra executable within the system's PATH.

The key learning point is understanding how to use the `which` command to confirm the existence and location of a program. The verification scripts confirm that Hydra is installed and that its path is correctly identified as `/usr/bin/hydra`.

