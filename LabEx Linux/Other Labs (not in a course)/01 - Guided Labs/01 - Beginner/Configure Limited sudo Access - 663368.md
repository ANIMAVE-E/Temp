# Configure Limited sudo Access

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, File Viewing, Command Execution, User Identity, File Metadata, Group Membership, User Accounts, File Creation, Permission Modes |
| Lab page | [https://labex.io/labs/configure-limited-sudo-access-663368](https://labex.io/labs/configure-limited-sudo-access-663368) |

> Learn how to delegate a small set of root commands with a sudoers.d rule and verify that access remains limited.

## Steps

1. Introduction
2. Observe the Starting Access *(checked)* *(locked)*
3. Create a Delegation Group *(checked)* *(locked)*
4. Draft and Validate the sudoers Rule *(checked)* *(locked)*
5. Install and Test Allowed Access *(checked)* *(locked)*
6. Verify Access Remains Limited *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

The `sudo` command lets an authorized user run selected commands as another user, usually `root`. Good sudo configuration is narrow: it grants the minimum access needed for a task instead of giving every administrator full root access.

In this lab, you will configure limited sudo access for a practice user named `supportuser`. The user will be allowed to run only two read-only commands against a root-owned log file: `head` and `tail`. You will use a group-based sudoers rule, validate the rule with `visudo`, install it under `/etc/sudoers.d`, and test both an allowed command and a denied command. This continues from the previous user and group labs, but the focus here is delegated privilege.

## 2. Observe the Starting Access

*Locked on the site. Needs LabEx Pro.*

## 3. Create a Delegation Group

*Locked on the site. Needs LabEx Pro.*

## 4. Draft and Validate the sudoers Rule

*Locked on the site. Needs LabEx Pro.*

## 5. Install and Test Allowed Access

*Locked on the site. Needs LabEx Pro.*

## 6. Verify Access Remains Limited

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

