# Configuring the Master Node

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Network Interface Inspection, Elevated Privileges, IP Addressing, File Creation, Network Interface Configuration, Service Definitions, Service Control |
| Lab page | [https://labex.io/labs/configuring-the-master-node-636573](https://labex.io/labs/configuring-the-master-node-636573) |

> In this lab, you will learn how to configure the primary node in a High Availability cluster using Keepalived. You will set up the VRRP Master instance and define the Virtual IP address.

## Steps

1. Introduction
2. Initialize Configuration *(checked)* *(locked)*
3. Define the Instance *(checked)* *(locked)*
4. Set Priority *(checked)* *(locked)*
5. Define Virtual IP *(checked)* *(locked)*
6. Verify VIP Assignment *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

In the previous lab, you prepared the system. Now you will define the actual HA behavior in the Keepalived configuration.

In this lab, you will configure the **Master Node**. Think of this as the **Lead Actor**.

In HA terms, "master" does not mean the only important node. It simply means the node currently responsible for owning the VIP and answering traffic through that shared identity.

- **Role**: Master (The one currently performing).
- **Rank (Priority)**: High (So everyone knows they are the leader).
- **Spotlight (VIP)**: The Virtual IP address that the audience watches.

You will write the configuration file that tells Keepalived this node is the preferred owner of the VIP. In HA terms, the **master** is simply the node currently responsible for serving the shared address.

## 2. Initialize Configuration

*Locked on the site. Needs LabEx Pro.*

## 3. Define the Instance

*Locked on the site. Needs LabEx Pro.*

## 4. Set Priority

*Locked on the site. Needs LabEx Pro.*

## 5. Define Virtual IP

*Locked on the site. Needs LabEx Pro.*

## 6. Verify VIP Assignment

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

