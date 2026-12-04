# Manage Network Security

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Terminal File Editing, Package Lifecycle, Permission Modification, Host Firewall Rules, File Creation, Connectivity Testing |
| Lab page | [https://labex.io/labs/rhel-secure-with-firewalld-and-selinux-in-rhel-589259](https://labex.io/labs/rhel-secure-with-firewalld-and-selinux-in-rhel-589259) |

> In this lab, you will learn to secure an Apache web server on RHEL. You'll configure httpd on a custom port, explore SELinux port management with `semanage`, and use `firewall-cmd` to open the port in the firewall to ensure proper access and security compliance.

## Steps

1. Introduction
2. Configure httpd on a Custom Port and Understand SELinux Context *(checked)* *(locked)*
3. Understanding and Managing SELinux Port Labels with semanage *(checked)* *(locked)*
4. Open a Custom Port in the Firewall with firewall-cmd *(checked)* *(locked)*
5. Verify Access to Standard and Custom Web Server Ports *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to secure an Apache web server (`httpd`) on Red Hat Enterprise Linux (RHEL) by managing SELinux policies and firewall rules. You will work through a practical scenario where you configure `httpd` to listen on a non-standard port and explore how SELinux and firewall systems manage security for such configurations. This exercise provides hands-on experience with common security administration tasks in an RHEL environment.

You will begin by configuring the `httpd` service to run on a custom port and observing how it behaves under SELinux enforcement. You will use the `semanage` command to understand and manage SELinux port labels, ensuring proper security compliance. You will then use `firewall-cmd` to open this custom port in the system's firewall. Finally, you will verify that the web server is accessible, confirming that your security configurations are correctly applied.

## 2. Configure httpd on a Custom Port and Understand SELinux Context

*Locked on the site. Needs LabEx Pro.*

## 3. Understanding and Managing SELinux Port Labels with semanage

*Locked on the site. Needs LabEx Pro.*

## 4. Open a Custom Port in the Firewall with firewall-cmd

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Access to Standard and Custom Web Server Ports

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

