# Manage Packet Filtering with iptables

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, Host Firewall Rules, Command Lookup, Elevated Privileges |
| Lab page | [https://labex.io/labs/linux-manage-packet-filtering-with-iptables-722404](https://labex.io/labs/linux-manage-packet-filtering-with-iptables-722404) |

> Inspect IPv4 firewall chains, add and verify a narrow iptables reject rule, replace it with an allow rule, and safely remove the lab-owned change.

## Steps

1. Introduction
2. Inspect the Firewall and Test Service *(checked)* *(locked)*
3. Inspect the INPUT Chain and Add a Reject Rule *(checked)* *(locked)*
4. Verify the Blocked Traffic *(checked)* *(locked)*
5. Replace the Reject Rule with an Allow Rule *(checked)* *(locked)*
6. Remove the Lab-Owned Rule *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

`iptables` is a command-line interface for managing Linux packet-filtering rules. Although many modern distributions implement these rules through an nftables backend, administrators still encounter tasks and existing systems that use the `iptables` command syntax.

A useful beginner's model is to picture a firewall as an ordered checklist. A packet enters a **chain**, each rule asks whether the packet matches conditions such as an interface, protocol, or port, and a **target** such as `ACCEPT` or `REJECT` decides what happens. The `INPUT` chain handles packets addressed to the local host. Because rules are evaluated from top to bottom, both the contents and the position of a rule matter.

In this lab, you will work with one local web service and make only narrowly scoped changes to its TCP port. You will inspect the current firewall, add a rule that rejects requests, prove the effect with real traffic, replace the rule with an explicit allow rule, and remove the lab-owned rule without flushing or rewriting unrelated firewall state.

## 2. Inspect the Firewall and Test Service

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect the INPUT Chain and Add a Reject Rule

*Locked on the site. Needs LabEx Pro.*

## 4. Verify the Blocked Traffic

*Locked on the site. Needs LabEx Pro.*

## 5. Replace the Reject Rule with an Allow Rule

*Locked on the site. Needs LabEx Pro.*

## 6. Remove the Lab-Owned Rule

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

