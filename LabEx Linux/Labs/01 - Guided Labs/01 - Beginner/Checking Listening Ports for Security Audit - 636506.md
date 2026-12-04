# Checking Listening Ports for Security Audit

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Network Connection Inspection, Process Inspection, Attack Surface, Elevated Privileges, Command Pipelines, Text Pattern Searching, User Identity, Incident Response |
| Lab page | [https://labex.io/labs/checking-listening-ports-for-security-audit-636506](https://labex.io/labs/checking-listening-ports-for-security-audit-636506) |

> In this lab, you will learn how to audit listening ports on a Linux system to minimize the attack surface. You will use the ss command to identify open ports and investigate suspicious processes.

## Steps

1. Introduction
2. List Listening TCP Ports *(checked)* *(locked)*
3. Identify Suspicious Ports *(checked)* *(locked)*
4. Investigate Process Ownership *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

In server security, the "attack surface" is the total number of points where an unauthorized user can try to enter or extract data. A key part of reducing this attack surface is managing network ports.

Every open port is a potential entry point for an attacker. If a service is listening on a port, it is ready to receive data. If that service is vulnerable or should not be publicly accessible, your system is at risk.

A listening port does not automatically mean danger, but it does mean exposure. Security auditing starts by knowing which services are reachable and whether that exposure is intentional.

This is why port auditing is part of basic hardening. Good security is not only about patching software, but also about reducing unnecessary exposure.

In this lab, you will perform a basic security audit. You will:

1. List all listening TCP ports using the `ss` command.
2. Identify suspicious or non-standard ports.
3. Investigate the process and user responsible for opening a port.

## 2. List Listening TCP Ports

*Locked on the site. Needs LabEx Pro.*

## 3. Identify Suspicious Ports

*Locked on the site. Needs LabEx Pro.*

## 4. Investigate Process Ownership

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

