# Port Forwarding

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Elevated Privileges, Network Connection Inspection, Connectivity Testing, System Identification, Environment Variables |
| Lab page | [https://labex.io/labs/port-forwarding-636556](https://labex.io/labs/port-forwarding-636556) |

> In this lab, you will learn how to configure Network Address Translation (NAT) port forwarding using Firewalld on Linux. You will redirect traffic from one port to another.

## Steps

1. Introduction
2. Enable Masquerading *(checked)* *(locked)*
3. Create Forward Rule *(checked)* *(locked)*
4. Test Forwarding *(checked)* *(locked)*
5. Remove the Rule *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn **port forwarding**.

Imagine you live at an address where you receive mail. But you move to a new room, and you want all mail sent to your old room number (Room 80) to be automatically delivered to your new room number (Room 8080). You don't want to tell everyone to update their address books; you just want the building manager to handle the redirection.

Port forwarding is part of **NAT** (**Network Address Translation**). It rewrites incoming traffic so requests that arrive on one port are redirected to another destination.

This means the firewall is doing more than simply allowing or blocking traffic. It is actively transforming packet destination information so one externally visible service entry point can lead to a different internal destination.

**The Scenario:**

You have a web server running on **Port 8080**. However, standard web browsers look for websites on **Port 80**. Instead of changing the web server, you will tell the firewall: "If anyone knocks on Port 80, send them directly to Port 8080."

In this lab, you will:

1. Prepare the firewall for traffic handling (Masquerading).
2. Create a rule to forward Port 80 to 8080.
3. Test and understand the behavior of port redirection.

## 2. Enable Masquerading

*Locked on the site. Needs LabEx Pro.*

## 3. Create Forward Rule

*Locked on the site. Needs LabEx Pro.*

## 4. Test Forwarding

*Locked on the site. Needs LabEx Pro.*

## 5. Remove the Rule

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

