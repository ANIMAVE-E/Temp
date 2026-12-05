# Find the Provider Package

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Command Lookup, Package Inspection |
| Lab page | [https://labex.io/labs/linux-find-the-provider-package-664858](https://labex.io/labs/linux-find-the-provider-package-664858) |

> Identify which installed package provides a command requested by a teammate.

## Steps

1. Introduction
2. Find the Provider Package *(checked)*
3. Summary

---

## 1. Introduction

A teammate found a command in a support script and needs to know which installed package provides it. That package name is useful when documenting prerequisites or rebuilding the environment later.

Your job is to leave the handoff file with the installed package name that owns the required command on this machine.

## 2. Find the Provider Package

The support notes should name the package that provides a required command. You have the command name, but the handoff needs the package name.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The prepared files are in `package-provider`.

The command is already installed on this machine.

### Scope

- Command to trace: `tree`
- Useful commands: `command -v`, `dpkg-query` or `dpkg -S`
- Required output: `package-provider/output/provider-package.txt`

### Your Goal

The package-provider handoff should identify the installed package that provides the required command.

When you are finished, `package-provider/output/provider-package.txt` must contain only the package name that owns the executable path for `tree` on this machine.

### Acceptance Criteria

- The output file exists.
- It contains the package name that owns the command executable.
- The saved name can be confirmed against the package database on this machine.

### Hints

<details>
<summary>How do I find the command path?</summary>

`command -v COMMAND` prints the executable path that the shell would run.

</details>

<details>
<summary>How do I ask which package owns a file?</summary>

`dpkg-query -S PATH` and `dpkg -S PATH` can show which installed package owns a file path.

</details>

*This step is checked by the lab.*

## 3. Summary

You traced an installed command to its executable path, found the package that owns that executable, and saved the provider package name for a support handoff.

