# Configure Port Redirection and NAT

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Connectivity Testing, Elevated Privileges, Command Lookup, Network Connection Inspection, Text Pattern Searching |
| Lab page | [https://labex.io/labs/configure-port-redirection-and-nat-663372](https://labex.io/labs/configure-port-redirection-and-nat-663372) |

> Learn how to inspect a backend service, create an nftables NAT output chain, redirect one local port to another, verify the translation, and clean up the rule.

## Steps

1. Introduction
2. Inspect the Backend Service *(checked)* *(locked)*
3. Create a NAT Table and Output Chain *(checked)* *(locked)*
4. Add a Port Redirection Rule *(checked)* *(locked)*
5. Verify the Redirected Request *(checked)* *(locked)*
6. Remove the NAT Rule *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Network Address Translation changes packet addressing or port information as packets pass through the networking stack. A common use is port redirection: clients connect to one port, while the system sends that traffic to another local service port.

In this lab, you will use `nftables` to redirect local client traffic from `127.0.0.1:18082` to a backend service on `127.0.0.1:18083`. The lab uses only loopback traffic and a lab-owned NAT table, so it does not affect the platform connection or the default network path.

## 2. Inspect the Backend Service

*Locked on the site. Needs LabEx Pro.*

## 3. Create a NAT Table and Output Chain

*Locked on the site. Needs LabEx Pro.*

## 4. Add a Port Redirection Rule

*Locked on the site. Needs LabEx Pro.*

## 5. Verify the Redirected Request

*Locked on the site. Needs LabEx Pro.*

## 6. Remove the NAT Rule

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

