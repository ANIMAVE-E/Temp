# Repair a Multi-Issue Web Service Host

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 60 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, File Metadata, Connectivity Testing, System Journal, Permission Modes, File Ownership, Permission Modification, Access Control Models, Host Firewall Rules |
| Lab page | [https://labex.io/labs/repair-a-multi-issue-web-service-host-664086](https://labex.io/labs/repair-a-multi-issue-web-service-host-664086) |

> Diagnose and repair a broken web service host across systemd, permissions, SELinux labels, port labels, and firewalld.

## Steps

1. Introduction
2. Reproduce and Diagnose the Service Failure *(checked)* *(locked)*
3. Repair Content Permissions *(checked)* *(locked)*
4. Make the Service Persistent *(checked)* *(locked)*
5. Add SELinux Context and Port Labels *(checked)* *(locked)*
6. Open the Firewall and Validate End to End *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Real administration tasks rarely involve only one command. A service can fail because the unit is inactive, the service user cannot read content, SELinux labels are incomplete, or the firewall does not expose the required port.

In this lab, you will repair a prepared web service host. The service should run as `labex`, serve content from `/srv/rhcsa-review/site`, listen on `127.0.0.1:18082`, be enabled at boot, have correct SELinux labels, and expose `18082/tcp` through firewalld.

## 2. Reproduce and Diagnose the Service Failure

*Locked on the site. Needs LabEx Pro.*

## 3. Repair Content Permissions

*Locked on the site. Needs LabEx Pro.*

## 4. Make the Service Persistent

*Locked on the site. Needs LabEx Pro.*

## 5. Add SELinux Context and Port Labels

*Locked on the site. Needs LabEx Pro.*

## 6. Open the Firewall and Validate End to End

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

