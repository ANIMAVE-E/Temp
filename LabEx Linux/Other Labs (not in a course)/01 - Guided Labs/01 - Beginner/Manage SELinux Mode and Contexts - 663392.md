# Manage SELinux Mode and Contexts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Access Control Models, Elevated Privileges, File Metadata, Text Pattern Searching, User Identity, System Identification, Directory Listing |
| Lab page | [https://labex.io/labs/manage-selinux-mode-and-contexts-663392](https://labex.io/labs/manage-selinux-mode-and-contexts-663392) |

> Learn how to inspect SELinux mode, temporarily switch enforcement, inspect labels, apply a temporary context, and create a persistent file context rule.

## Steps

1. Introduction
2. Inspect SELinux Status *(checked)* *(locked)*
3. Switch Runtime Enforcement Safely *(checked)* *(locked)*
4. Read SELinux File Contexts *(checked)* *(locked)*
5. Apply a Temporary Context Change *(checked)* *(locked)*
6. Create a Persistent File Context Rule *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

SELinux is a mandatory access control system. Traditional Linux permissions ask whether a user, group, or other account may access a file. SELinux adds another decision layer based on security contexts and policy. A process can still be denied even when ordinary file permissions look correct.

In this lab, you will work on a Red Hat Enterprise Linux 9 instance where SELinux is enabled. You will inspect the current mode, temporarily switch between enforcing and permissive mode, read SELinux contexts, apply a temporary label with `chcon`, and then make a persistent file context rule with `semanage fcontext` and `restorecon`. The practice uses `/home/labex/project/selinux-site` so you can focus on the SELinux workflow without changing system login access.

## 2. Inspect SELinux Status

*Locked on the site. Needs LabEx Pro.*

## 3. Switch Runtime Enforcement Safely

*Locked on the site. Needs LabEx Pro.*

## 4. Read SELinux File Contexts

*Locked on the site. Needs LabEx Pro.*

## 5. Apply a Temporary Context Change

*Locked on the site. Needs LabEx Pro.*

## 6. Create a Persistent File Context Rule

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

