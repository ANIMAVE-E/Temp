# Hardened Web Server

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Firewalls, Security Logging, Elevated Privileges, Service Control, Network Security, Secure Remote Access |
| Lab page | [https://labex.io/labs/hardened-web-server-636739](https://labex.io/labs/hardened-web-server-636739) |

> In this challenge, you will secure a Linux web server by configuring a strict firewall policy using Firewalld. You will set up zones, restrict SSH access to specific subnets, and enable logging for rejected packets.

## Steps

1. Introduction
2. Inspect the Target Zone *(checked)* *(locked)*
3. Allow Web Traffic *(checked)* *(locked)*
4. Restrict SSH Access *(checked)* *(locked)*
5. Block and Log Threats *(checked)* *(locked)*
6. Audit Configuration *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

You have just been hired as a Junior DevOps Engineer at a rapidly growing fintech startup. The company is preparing to launch a new internal dashboard, but the security team has flagged a critical issue: the production web server configuration needs to be prepared for a "Default Deny" policy.

**Safety First:** In a real production environment, you would set the default zone to `drop` immediately. However, in this remote lab environment, doing so would instantly disconnect your web terminal. Therefore, your mission is to **stage** the security policy in the `drop` zone without making it the active default zone yet.

You need to configure the `drop` zone so that:

1. HTTP and HTTPS are allowed.
2. SSH is restricted to a specific subnet.
3. Traffic from a known malicious IP is blocked and logged.

You will be using `firewalld` to implement these security policies safely.

## 2. Inspect the Target Zone

*Locked on the site. Needs LabEx Pro.*

## 3. Allow Web Traffic

*Locked on the site. Needs LabEx Pro.*

## 4. Restrict SSH Access

*Locked on the site. Needs LabEx Pro.*

## 5. Block and Log Threats

*Locked on the site. Needs LabEx Pro.*

## 6. Audit Configuration

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

