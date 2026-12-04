# Configure User Resource Limits

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Command Execution, Elevated Privileges, Terminal Sessions, User Identity, Terminal File Editing, File Creation, Permission Modes |
| Lab page | [https://labex.io/labs/configure-user-resource-limits-663378](https://labex.io/labs/configure-user-resource-limits-663378) |

> Learn how to inspect temporary shell limits and configure persistent user limits with limits.d.

## Steps

1. Introduction
2. Inspect Current Shell Limits *(checked)* *(locked)*
3. Test a Temporary nofile Limit *(checked)* *(locked)*
4. Inspect a Practice User Login Session *(checked)* *(locked)*
5. Configure Persistent Limits *(checked)* *(locked)*
6. Verify the New Login Session Limits *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Linux resource limits help administrators control how much of a resource a user session can consume. Limits can protect a system from accidental overload, runaway scripts, or applications that open too many files. The common exam-level workflow is to inspect the current limit, understand soft and hard values, write a persistent rule, and verify it in a new login session.

In this lab, you will configure a file descriptor limit for a practice user named `limituser`. You will inspect current shell limits with `ulimit`, test a temporary limit, create a persistent rule under `/etc/security/limits.d`, and verify that a new login session receives the configured soft and hard limits. The lab focuses on `nofile`, the maximum number of open files, because it is easy to observe safely.

## 2. Inspect Current Shell Limits

*Locked on the site. Needs LabEx Pro.*

## 3. Test a Temporary nofile Limit

*Locked on the site. Needs LabEx Pro.*

## 4. Inspect a Practice User Login Session

*Locked on the site. Needs LabEx Pro.*

## 5. Configure Persistent Limits

*Locked on the site. Needs LabEx Pro.*

## 6. Verify the New Login Session Limits

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

