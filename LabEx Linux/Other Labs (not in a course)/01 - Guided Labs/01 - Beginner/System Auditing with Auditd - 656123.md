# System Auditing with Auditd

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Security Logging, Elevated Privileges, Security Controls, Service Control, File Viewing, Digital Forensics, Text Pattern Searching |
| Lab page | [https://labex.io/labs/linux-system-auditing-with-auditd-656123](https://labex.io/labs/linux-system-auditing-with-auditd-656123) |

> In this lab, you will learn how to monitor low-level operating system events using the Linux Audit Daemon (`auditd`). You will configure custom audit rules to track exactly which user account executed specific commands or accessed highly sensitive configuration directories.

## Steps

1. Introduction
2. Check Auditd Service Status *(checked)* *(locked)*
3. Configure Audit Rules for Files *(checked)* *(locked)*
4. Monitor Directory Access *(checked)* *(locked)*
5. Search Audit Logs with ausearch *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

The Linux Audit Daemon (`auditd`) is a powerful security tool that allows system administrators to monitor and record system events. It operates at the kernel level, providing deep visibility into system calls, file access, and command execution. This makes it an essential component for security auditing, compliance, and troubleshooting.

Compared with ordinary logs, `auditd` sits closer to the operating system's decision point. That is why it can answer questions such as which user account accessed a sensitive file or which process performed a privileged action. In security operations, this low-level trace is especially useful when normal application logs are incomplete or easy to tamper with.

In this lab, you will learn the basics of system auditing using `auditd`. You will start by verifying the service status, then move on to configuring custom audit rules to monitor specific files and directories. Finally, you will learn how to extract and interpret the generated audit logs using the `ausearch` utility. By the end of this lab, you will have a solid foundation in tracking user activities and securing sensitive data on a Linux system.

## 2. Check Auditd Service Status

*Locked on the site. Needs LabEx Pro.*

## 3. Configure Audit Rules for Files

*Locked on the site. Needs LabEx Pro.*

## 4. Monitor Directory Access

*Locked on the site. Needs LabEx Pro.*

## 5. Search Audit Logs with ausearch

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

