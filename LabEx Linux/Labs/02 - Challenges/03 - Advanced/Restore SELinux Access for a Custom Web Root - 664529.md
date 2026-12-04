# Restore SELinux Access for a Custom Web Root

| | |
|---|---|
| Type | Challenge |
| Level | Advanced |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Access Control Models, Service Control, Network Connection Inspection |
| Lab page | [https://labex.io/labs/rhel-restore-selinux-access-for-a-custom-web-root-664529](https://labex.io/labs/rhel-restore-selinux-access-for-a-custom-web-root-664529) |

> Repair SELinux context and boolean settings so Apache can serve a custom web root and proxy to a local backend.

## Steps

1. Introduction
2. Restore the SELinux Web Access *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

SELinux failures should be fixed by restoring the correct policy state, not by disabling enforcement. For web services, that often means correcting persistent file context mappings and enabling only the boolean that matches the service behavior.

In this challenge, Apache is configured for a custom document root and a local backend proxy, but SELinux state prevents the site from working correctly. You will repair the file context and boolean, then start the service while keeping SELinux enforcing.

## 2. Restore the SELinux Web Access

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

