# Diagnose SELinux Application Denials

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Access Control Models, Network Connection Inspection, Service Control, File Metadata, Security Logging, Log Viewing, Permission Modes |
| Lab page | [https://labex.io/labs/diagnose-selinux-application-denials-664222](https://labex.io/labs/diagnose-selinux-application-denials-664222) |

> Practice diagnosing an HTTP access failure caused by an incorrect SELinux file context and repairing it with restorecon.

## Steps

1. Introduction
2. Reproduce the HTTP Failure *(checked)* *(locked)*
3. Inspect Service and File Context *(checked)* *(locked)*
4. Look for Audit Evidence *(checked)* *(locked)*
5. Restore the Correct Context *(checked)* *(locked)*
6. Verify the Application Works *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

SELinux failures often look like ordinary application failures. The file exists and permissions may look normal, but the security context prevents the confined service from reading it.

In this lab, `httpd` serves `/var/www/html/rhce-selinux.html`, but the file has the wrong SELinux type. You will reproduce the HTTP failure, inspect the SELinux context, look for audit evidence, restore the correct context, and verify that the page is served.

## 2. Reproduce the HTTP Failure

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect Service and File Context

*Locked on the site. Needs LabEx Pro.*

## 4. Look for Audit Evidence

*Locked on the site. Needs LabEx Pro.*

## 5. Restore the Correct Context

*Locked on the site. Needs LabEx Pro.*

## 6. Verify the Application Works

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

