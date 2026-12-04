# Configure IPv4 Networking and Hostname Resolution

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | IP Addressing, Routing Tables, Network Interface Configuration, Network Interface Inspection, Elevated Privileges, Host Name Resolution, Terminal File Editing, Connectivity Testing, Output Duplication |
| Lab page | [https://labex.io/labs/configure-ipv4-networking-and-hostname-resolution-663364](https://labex.io/labs/configure-ipv4-networking-and-hostname-resolution-663364) |

> Learn how to inspect IPv4 settings, create a safe dummy interface, assign an IPv4 address, configure local hostname resolution, and verify connectivity.

## Steps

1. Introduction
2. Inspect Current IPv4 Settings *(checked)* *(locked)*
3. Create a Safe Dummy Interface *(checked)* *(locked)*
4. Assign and Verify an IPv4 Address *(checked)* *(locked)*
5. Configure Hostname Resolution *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

IPv4 administration starts with understanding which interface has which address, then making controlled changes and proving that name resolution points to the expected address. On a remote lab system, changing the primary network interface would be risky because it could break your connection.

In this lab, you will use a Linux dummy interface named `lfcsdummy0`. A dummy interface behaves like a local network interface but does not depend on a physical network card. You will inspect current IPv4 information, create the dummy interface, assign `192.0.2.50/24`, add a local hostname mapping in `/etc/hosts`, and verify resolution and connectivity. The address range `192.0.2.0/24` is reserved for documentation, which makes it suitable for safe lab practice.

## 2. Inspect Current IPv4 Settings

*Locked on the site. Needs LabEx Pro.*

## 3. Create a Safe Dummy Interface

*Locked on the site. Needs LabEx Pro.*

## 4. Assign and Verify an IPv4 Address

*Locked on the site. Needs LabEx Pro.*

## 5. Configure Hostname Resolution

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

