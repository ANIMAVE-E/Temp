# Diagnose an SELinux Port Label Denial

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Access Control Models, Security Logging, System Journal, Service Control, Network Connection Inspection |
| Lab page | [https://labex.io/labs/rhel-diagnose-an-selinux-port-label-denial-664536](https://labex.io/labs/rhel-diagnose-an-selinux-port-label-denial-664536) |

> Restore Apache on a nonstandard port by diagnosing and fixing the persistent SELinux port label.

## Steps

1. Introduction
2. Restore Apache on the Nonstandard SELinux Port *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

SELinux controls which network ports a confined service may bind. When a service is configured for a nonstandard port, opening a firewall or changing the service unit is not enough if the port is not labeled for that service type.

In this challenge, Apache is configured to serve a small site on a nonstandard TCP port. The content and configuration are staged, but SELinux prevents the service from binding the port while enforcement remains enabled.

## 2. Restore Apache on the Nonstandard SELinux Port

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

