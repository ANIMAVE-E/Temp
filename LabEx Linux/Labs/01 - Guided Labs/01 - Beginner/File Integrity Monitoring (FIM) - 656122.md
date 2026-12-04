# File Integrity Monitoring (FIM)

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Security Controls, Elevated Privileges, Package Lifecycle, File Copying, File Metadata, Text Stream Editing, File Creation, Remediation Validation, Digital Forensics |
| Lab page | [https://labex.io/labs/linux-file-integrity-monitoring-fim-656122](https://labex.io/labs/linux-file-integrity-monitoring-fim-656122) |

> In this lab, you will learn how to detect unauthorized changes to a Linux server using AIDE. You will create a cryptographic baseline of critical system files and run integrity checks to discover modified, added, or deleted files indicative of a compromise.

## Steps

1. Introduction
2. Install and Configure AIDE *(checked)* *(locked)*
3. Backup the Known Good Database *(checked)* *(locked)*
4. Modify Critical System Files *(checked)* *(locked)*
5. Run Integrity Check and Analyze *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

File Integrity Monitoring (FIM) is a critical security control that validates the integrity of operating system and application software files. It works by comparing the current state of files against a known, good baseline. If files are altered, added, or deleted unexpectedly, it could indicate a system compromise or unauthorized changes.

FIM is valuable because many important attacks eventually become file changes. Malware may drop a new executable, a persistence mechanism may alter a startup file, and a careless administrator may unintentionally modify a configuration. Watching for these changes does not tell you why they happened, but it gives you a dependable signal that something on the host is no longer in its expected state.

In this lab, you will use AIDE (Advanced Intrusion Detection Environment), a popular open-source FIM tool for Linux. You will learn how to install AIDE, generate a cryptographic baseline database of your system, simulate a malicious file modification, and finally run an integrity check to detect the unauthorized changes.

## 2. Install and Configure AIDE

*Locked on the site. Needs LabEx Pro.*

## 3. Backup the Known Good Database

*Locked on the site. Needs LabEx Pro.*

## 4. Modify Critical System Files

*Locked on the site. Needs LabEx Pro.*

## 5. Run Integrity Check and Analyze

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

