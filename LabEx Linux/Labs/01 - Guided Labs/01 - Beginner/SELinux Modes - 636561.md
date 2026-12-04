# SELinux Modes

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Security Controls, Elevated Privileges, Command Execution, File Viewing, Text Stream Editing |
| Lab page | [https://labex.io/labs/selinux-modes-636561](https://labex.io/labs/selinux-modes-636561) |

> In this lab, you will learn how to manage SELinux security modes on Linux. You will check the current status, switch between Enforcing and Permissive modes temporarily using command-line tools, and configure persistent mode settings by editing the configuration file.

## Steps

1. Introduction
2. Check Current Status *(checked)* *(locked)*
3. Switch to Permissive Mode *(checked)* *(locked)*
4. Switch Back to Enforcing *(checked)* *(locked)*
5. Configure Persistent Mode *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will explore **SELinux** (**Security-Enhanced Linux**) modes. SELinux is a **mandatory access control** system, which means it can enforce security policy even when traditional Unix permissions would otherwise allow an action.

SELinux operates in one of three modes:

- **Enforcing**: The security guard is active. It blocks unauthorized actions and logs them. This is the default and safest mode.
- **Permissive**: The security guard is watching but not stopping you. It allows unauthorized actions but logs a warning. This is very useful for troubleshooting to see *what* would have been blocked.
- **Disabled**: SELinux is turned off completely.

This is an important concept because many beginners meet SELinux only when it blocks something. To administer Linux securely, you need to understand that SELinux is a separate policy layer, not just another file permission bit.

You will learn how to check the current status, switch between Enforcing and Permissive modes temporarily, and how to configure the mode persistently so it stays that way after a reboot.

## 2. Check Current Status

*Locked on the site. Needs LabEx Pro.*

## 3. Switch to Permissive Mode

*Locked on the site. Needs LabEx Pro.*

## 4. Switch Back to Enforcing

*Locked on the site. Needs LabEx Pro.*

## 5. Configure Persistent Mode

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

