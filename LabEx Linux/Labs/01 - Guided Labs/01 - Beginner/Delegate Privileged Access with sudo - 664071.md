# Delegate Privileged Access with sudo

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Group Membership, File Creation, Permission Modification, User Accounts, File Viewing, File Ownership, User Identity, Command Execution, File Metadata, Permission Modes |
| Lab page | [https://labex.io/labs/delegate-privileged-access-with-sudo-664071](https://labex.io/labs/delegate-privileged-access-with-sudo-664071) |

> Practice least-privilege sudo delegation with sudoers drop-in files, visudo validation, command aliases, and behavior tests.

## Steps

1. Introduction
2. Inspect sudo Policy Sources *(checked)* *(locked)*
3. Create a User-Specific sudo Rule *(checked)* *(locked)*
4. Test Allowed and Denied Commands *(checked)* *(locked)*
5. Refactor the Rule to a Group Command Alias *(checked)* *(locked)*
6. Validate Final Least-Privilege Access *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Administrators often need to let a user run a small set of privileged commands without giving full root access. On Red Hat based systems, this is usually handled with `sudo` policy in `/etc/sudoers` and drop-in files under `/etc/sudoers.d`.

In this lab, you will manage sudo access for one temporary user named `rhcsasudo` and one temporary group named `rhcsaops`. You will inspect the sudo configuration layout, create a user-specific sudoers rule, test allowed and denied commands, then replace the rule with a group-based command alias. You will not modify the `labex` account, SSH access, the main `/etc/sudoers` policy, passwords, or sudo access for the LabEx connection user.

## 2. Inspect sudo Policy Sources

*Locked on the site. Needs LabEx Pro.*

## 3. Create a User-Specific sudo Rule

*Locked on the site. Needs LabEx Pro.*

## 4. Test Allowed and Denied Commands

*Locked on the site. Needs LabEx Pro.*

## 5. Refactor the Rule to a Group Command Alias

*Locked on the site. Needs LabEx Pro.*

## 6. Validate Final Least-Privilege Access

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

