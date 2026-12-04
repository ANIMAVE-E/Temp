# Configure Firewall Packet Filtering

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Elevated Privileges, Connectivity Testing, Command Lookup, Firewalls |
| Lab page | [https://labex.io/labs/configure-firewall-packet-filtering-663363](https://labex.io/labs/configure-firewall-packet-filtering-663363) |

> Learn how to inspect firewall tools, create a safe nftables input chain, drop traffic to a local test service, verify the block, then replace it with an allow rule.

## Steps

1. Introduction
2. Inspect Firewall Tools and Test Service *(checked)* *(locked)*
3. Create a Dedicated nftables Table *(checked)* *(locked)*
4. Drop Traffic to the Test Port *(checked)* *(locked)*
5. Replace the Rule with an Allow Rule *(checked)* *(locked)*
6. Verify Access and Clean Up *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Packet filtering controls whether traffic is accepted, dropped, rejected, or forwarded. On modern Linux systems, `nftables` is a common packet filtering framework. It organizes rules into tables and chains, and chains can attach to packet flow hooks such as `input`.

In this lab, you will practice packet filtering without touching the primary network path. The setup starts a local web service on `127.0.0.1:18081`. You will confirm the service works, create a dedicated `nftables` table that affects only loopback traffic to that port, add a drop rule, verify the blocked request, then replace the rule with an allow rule and verify access again.

## 2. Inspect Firewall Tools and Test Service

*Locked on the site. Needs LabEx Pro.*

## 3. Create a Dedicated nftables Table

*Locked on the site. Needs LabEx Pro.*

## 4. Drop Traffic to the Test Port

*Locked on the site. Needs LabEx Pro.*

## 5. Replace the Rule with an Allow Rule

*Locked on the site. Needs LabEx Pro.*

## 6. Verify Access and Clean Up

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

