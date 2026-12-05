# Configure LDAP User Lookup

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, User Accounts, Group Membership, Command Execution, Terminal File Editing, Package Lifecycle, Package Updates, Command Lookup, File Viewing, Service Definitions, Permission Modification, Text Stream Editing, User Identity |
| Lab page | [https://labex.io/labs/configure-ldap-user-lookup-663367](https://labex.io/labs/configure-ldap-user-lookup-663367) |

> Install LDAP and SSSD tools, add a POSIX LDAP user, connect NSS to SSSD, and verify LDAP-backed account lookup.

## Steps

1. Introduction
2. Install LDAP and SSSD Tools *(checked)* *(locked)*
3. Add POSIX User and Group Entries *(checked)* *(locked)*
4. Configure SSSD for the LDAP Domain *(checked)* *(locked)*
5. Connect NSS to SSSD *(checked)* *(locked)*
6. Verify LDAP-Backed Account Lookup *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Local users and groups are not the only source of Linux identity information. In many environments, accounts are stored in LDAP, and Linux systems use a client service such as SSSD so normal tools like `getent passwd`, `getent group`, and `id` can resolve directory-backed identities.

In this lab, you will build a small local LDAP practice environment on `127.0.0.1`. You will install the required packages, add one POSIX group and one POSIX user to LDAP, configure SSSD to read that directory, update NSS so Linux asks SSSD for users and groups, and verify the result with normal account lookup commands.

Package installation is intentionally part of the guided path. It may take a little time, but it is a real administration step and helps you connect the tools to the workflow.

## 2. Install LDAP and SSSD Tools

*Locked on the site. Needs LabEx Pro.*

## 3. Add POSIX User and Group Entries

*Locked on the site. Needs LabEx Pro.*

## 4. Configure SSSD for the LDAP Domain

*Locked on the site. Needs LabEx Pro.*

## 5. Connect NSS to SSSD

*Locked on the site. Needs LabEx Pro.*

## 6. Verify LDAP-Backed Account Lookup

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

