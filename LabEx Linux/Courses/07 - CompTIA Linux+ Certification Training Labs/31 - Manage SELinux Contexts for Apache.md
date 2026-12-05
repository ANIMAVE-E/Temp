# Manage SELinux Contexts for Apache

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | CompTIA Linux+ Certification Training Labs |
| Skills | File Metadata, Connectivity Testing, Elevated Privileges, Service Control, File Creation, File Moving and Renaming |
| Lab page | [https://labex.io/labs/comptia-manage-selinux-file-contexts-for-apache-in-linux-590866](https://labex.io/labs/comptia-manage-selinux-file-contexts-for-apache-in-linux-590866) |

> In this lab, you will learn to manage SELinux file contexts for the Apache web server. You'll install Apache, trigger an access denial by using a file with an incorrect context, and then use the chcon command to correct the security label and restore access, building practical troubleshooting skills.

## Steps

1. Introduction
2. Install Apache and Verify SELinux is Enforcing *(checked)* *(locked)*
3. Create a Web Page and Verify its Default SELinux Context *(checked)* *(locked)*
4. Trigger an SELinux Denial by Moving a File with an Incorrect Context *(checked)* *(locked)*
5. Correct the File Context with chcon and Verify Access *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to manage SELinux file contexts to ensure services like the Apache web server can access necessary files. You will explore how Security-Enhanced Linux (SELinux) applies security labels, known as contexts, to files and how mismatched contexts can lead to access denial errors, even when standard file permissions appear correct. This hands-on experience is designed to build your practical skills in troubleshooting common security issues in a Linux environment.

Throughout the steps, you will install Apache, verify SELinux is in `enforcing` mode, and observe the default context of a correctly placed web page. You will then intentionally trigger a "Forbidden" error by moving a file with an incorrect context into the web root directory. To resolve this, you will use the `chcon` command to relabel the file, demonstrating a fundamental method for fixing SELinux context-related problems and restoring service functionality.

## 2. Install Apache and Verify SELinux is Enforcing

*Locked on the site. Needs LabEx Pro.*

## 3. Create a Web Page and Verify its Default SELinux Context

*Locked on the site. Needs LabEx Pro.*

## 4. Trigger an SELinux Denial by Moving a File with an Incorrect Context

*Locked on the site. Needs LabEx Pro.*

## 5. Correct the File Context with chcon and Verify Access

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

