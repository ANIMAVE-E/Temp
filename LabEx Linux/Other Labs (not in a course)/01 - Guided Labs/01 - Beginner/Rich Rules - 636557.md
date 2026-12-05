# Rich Rules

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Elevated Privileges, Firewalls, Security Logging, Secure Remote Access, Output Redirection, File Viewing |
| Lab page | [https://labex.io/labs/rich-rules-636557](https://labex.io/labs/rich-rules-636557) |

> In this lab, you will learn how to use firewalld rich rules to create advanced filtering configurations, including blocking specific IPs, logging dropped packets, and restricting SSH access.

## Steps

1. Introduction
2. Block a Specific IP *(checked)* *(locked)*
3. Log Dropped Packets *(checked)* *(locked)*
4. Restrict Service Access *(checked)* *(locked)*
5. Audit Your Rules *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In the previous labs, you opened and closed "doors" (ports) for everyone. But what if you want to open the door *only* for your friend, or lock it specifically for a known troublemaker?

This is where **rich rules** come in. Instead of only opening or closing a service broadly, rich rules let you express more detailed policy such as matching source addresses, logging, or rejecting specific traffic.

They matter because real firewall policy is often conditional. Security decisions are rarely only "port open" or "port closed."

**Note on Lab Environment:** To ensure you don't accidentally lock yourself out of the web terminal, we will use the **trusted** zone by default. This means all traffic is allowed unless we explicitly block it. In a real production environment, you would use a more restrictive zone like `public` or `drop`.

In this lab, you will learn how to:

1. **Block specific people:** Reject connections from a specific IP address.
2. **Keep records:** Log attempts so you can see who tried to get in.
3. **Restrict access:** Configure a rule to allow remote control (SSH) only from a specific network.
4. **Audit:** Save your rules to a file for review.

## 2. Block a Specific IP

*Locked on the site. Needs LabEx Pro.*

## 3. Log Dropped Packets

*Locked on the site. Needs LabEx Pro.*

## 4. Restrict Service Access

*Locked on the site. Needs LabEx Pro.*

## 5. Audit Your Rules

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

