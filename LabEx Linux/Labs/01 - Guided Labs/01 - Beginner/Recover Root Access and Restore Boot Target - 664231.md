# Recover Root Access and Restore Boot Target

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Boot, User Accounts, Elevated Privileges, Service Control |
| Lab page | [https://labex.io/labs/recover-root-access-and-restore-boot-target-664231](https://labex.io/labs/recover-root-access-and-restore-boot-target-664231) |

> Practice a safe recovery workflow for boot target drift and a locked emergency administrator account.

## Steps

1. Introduction
2. Observe the Recovery Symptoms *(checked)* *(locked)*
3. Use a Safe Root Context *(checked)* *(locked)*
4. Restore the Default Boot Target *(checked)* *(locked)*
5. Unlock the Emergency Administrator *(checked)* *(locked)*
6. Verify the Recovered State *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Root recovery work must be controlled. On a real host, you might boot into a rescue environment to repair a locked account or a bad default target. In this LabEx VM, rebooting into rescue mode would interrupt the browser session, so you will use your existing `sudo` rights as the safe equivalent of a rescue root shell.

The VM has two staged problems: the default boot target points to `rescue.target`, and an emergency administrator account named `rescueadmin` is locked. You will inspect both symptoms, use root privileges carefully, restore `multi-user.target`, unlock only the staged account, and verify the repaired state.

## 2. Observe the Recovery Symptoms

*Locked on the site. Needs LabEx Pro.*

## 3. Use a Safe Root Context

*Locked on the site. Needs LabEx Pro.*

## 4. Restore the Default Boot Target

*Locked on the site. Needs LabEx Pro.*

## 5. Unlock the Emergency Administrator

*Locked on the site. Needs LabEx Pro.*

## 6. Verify the Recovered State

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

