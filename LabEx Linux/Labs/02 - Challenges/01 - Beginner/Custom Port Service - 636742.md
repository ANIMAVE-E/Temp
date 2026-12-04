# Custom Port Service

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Service Control, Terminal File Editing, Service Definitions, Process Inspection, Log Viewing, Text Pattern Searching, Security Logging, Command Pipelines, Security Controls, Connectivity Testing |
| Lab page | [https://labex.io/labs/custom-port-service-636742](https://labex.io/labs/custom-port-service-636742) |

> In this challenge, you will configure a web server to listen on a non-standard port and resolve SELinux permission issues.

## Steps

1. Introduction
2. Reconfigure Nginx *(checked)* *(locked)*
3. Trigger the Failure *(checked)* *(locked)*
4. Identify the Cause *(checked)* *(locked)*
5. Authorize the Port *(checked)* *(locked)*
6. Verify Success *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

You are a Junior DevOps Engineer at a fast-growing fintech startup. The security team has recently implemented strict server hardening policies to protect internal tools.

Your task is to deploy a new internal dashboard using Nginx. To reduce the noise from automated scanners targeting standard ports, the security architect has mandated that this specific service must run on the non-standard port **8088**.

However, the servers are protected by SELinux (Security-Enhanced Linux), which enforces strict access controls. Simply changing the configuration file won't be enough; the operating system kernel will likely block the web server from binding to an unauthorized port.

In this challenge, you will configure Nginx to listen on port 8088, diagnose the resulting startup failure, analyze the security audit logs to understand the denial, and use the SELinux troubleshooting tools you learned (`audit2allow`) to authorize the new port.

## 2. Reconfigure Nginx

*Locked on the site. Needs LabEx Pro.*

## 3. Trigger the Failure

*Locked on the site. Needs LabEx Pro.*

## 4. Identify the Cause

*Locked on the site. Needs LabEx Pro.*

## 5. Authorize the Port

*Locked on the site. Needs LabEx Pro.*

## 6. Verify Success

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

