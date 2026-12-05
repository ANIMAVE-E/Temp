# Configure IPv6 Addressing

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | IP Addressing, Routing Tables, Network Interface Configuration, Network Interface Inspection, Elevated Privileges, Host Name Resolution, Terminal File Editing, Connectivity Testing, Output Duplication |
| Lab page | [https://labex.io/labs/configure-ipv6-addressing-663365](https://labex.io/labs/configure-ipv6-addressing-663365) |

> Learn how to inspect IPv6 settings, create a safe dummy interface, assign an IPv6 address, configure local IPv6 name resolution, and verify connectivity.

## Steps

1. Introduction
2. Inspect Current IPv6 State *(checked)* *(locked)*
3. Create an IPv6 Practice Interface *(checked)* *(locked)*
4. Assign an IPv6 Address *(checked)* *(locked)*
5. Resolve a Hostname to IPv6 *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

IPv6 administration uses the same careful workflow as IPv4: inspect first, change a safe target, then verify both the address and the name that points to it. IPv6 addresses are longer, but the operational pattern is familiar once you learn the `ip -6` view and the `/64` prefix notation.

In this lab, you will configure IPv6 on a safe dummy interface named `lfcs6dummy0`. You will inspect the current IPv6 state, create the dummy interface, assign `2001:db8:50::10/64`, add a local IPv6 hostname mapping, and verify it with `getent` and `ping -6`. The `2001:db8::/32` range is reserved for documentation, which makes it appropriate for lab examples.

## 2. Inspect Current IPv6 State

*Locked on the site. Needs LabEx Pro.*

## 3. Create an IPv6 Practice Interface

*Locked on the site. Needs LabEx Pro.*

## 4. Assign an IPv6 Address

*Locked on the site. Needs LabEx Pro.*

## 5. Resolve a Hostname to IPv6

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

