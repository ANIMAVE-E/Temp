# VRRP Concepts and Installation

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Package Updates, Package Lifecycle, File Viewing, Output Duplication, Kernel Information, Network Interface Inspection, IP Addressing |
| Lab page | [https://labex.io/labs/vrrp-concepts-and-installation-636576](https://labex.io/labs/vrrp-concepts-and-installation-636576) |

> In this lab, you will learn how to install Keepalived and prepare the system for a Virtual IP setup by enabling IP forwarding and identifying network interfaces.

## Steps

1. Introduction
2. Install Keepalived *(checked)* *(locked)*
3. Enable IP Forwarding *(checked)* *(locked)*
4. Identify Network Interface *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn the basics of **high availability** (**HA**).

Imagine a school play. If the lead actor gets sick, the show must go on. That's why there is an **Understudy**—an actor who learns the same lines and can step in instantly if the main actor fails.

In the world of servers, **VRRP** (**Virtual Router Redundancy Protocol**) is a standard way for multiple machines to coordinate ownership of a shared virtual IP address.

The important mental model is that users should not need to know which physical node is serving them right now. The VIP becomes the stable service identity, while the actual machine behind it can change during failover.

- **Virtual IP (VIP)**: This is the "Lead Role". The audience (users) only cares about seeing this character.
- **Master Node**: The server currently playing the role.
- **Backup Node**: The server waiting in the wings (Understudy) to take over if the Master crashes.

**Keepalived** is the Linux software commonly used to manage this process.

High availability matters because even if an application is healthy, a single node failure can still make the service unreachable. A floating VIP helps users continue connecting to "the service" instead of caring which machine currently owns it.

In this lab, you will prepare your "Actors" (Servers) by:

1. Installing the Keepalived software.
2. Enabling "IP Forwarding" (allowing traffic to flow through).
3. Finding the correct "Stage" (Network Interface) to perform on.

## 2. Install Keepalived

*Locked on the site. Needs LabEx Pro.*

## 3. Enable IP Forwarding

*Locked on the site. Needs LabEx Pro.*

## 4. Identify Network Interface

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

