# Configuring the Backup Node

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | File Copying, Terminal File Editing, Service Definitions, File Metadata, Service Control, Elevated Privileges, Network Interface Inspection, IP Addressing |
| Lab page | [https://labex.io/labs/configuring-the-backup-node-636572](https://labex.io/labs/configuring-the-backup-node-636572) |

> In this lab, you will learn how to configure a secondary Linux server as a VRRP Backup node using Keepalived to ensure high availability.

## Steps

1. Introduction
2. Clone the Configuration *(checked)* *(locked)*
3. Change Role to BACKUP *(checked)* *(locked)*
4. Lower the Priority *(checked)* *(locked)*
5. Deploy and Start *(checked)* *(locked)*
6. Verify Failover Behavior *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

High availability only works if there is at least one standby participant ready to take over. In this lab, you will configure the **backup** node in the VRRP pair.

The backup node needs to know the same shared settings as the master, such as the virtual IP and VRRP instance identity, but it must have a lower priority so it remains on standby until failover is needed.

That similarity is important. High availability pairs are not two unrelated servers; they are coordinated participants in the same virtual service, differing mainly in current role and election priority.

1. **Role**: Backup (Standby).
2. **Rank**: Lower than the Master (so they don't try to take over unless necessary).

In this lab, you will take the Master's configuration file and tweak it to create a perfect Backup node.

## 2. Clone the Configuration

*Locked on the site. Needs LabEx Pro.*

## 3. Change Role to BACKUP

*Locked on the site. Needs LabEx Pro.*

## 4. Lower the Priority

*Locked on the site. Needs LabEx Pro.*

## 5. Deploy and Start

*Locked on the site. Needs LabEx Pro.*

## 6. Verify Failover Behavior

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

