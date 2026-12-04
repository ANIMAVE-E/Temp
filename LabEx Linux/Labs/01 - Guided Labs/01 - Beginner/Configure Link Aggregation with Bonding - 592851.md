# Configure Link Aggregation with Bonding

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Network Interface Inspection, Network Interface Configuration, Elevated Privileges, Connectivity Testing, File Viewing |
| Lab page | [https://labex.io/labs/comptia-link-aggregation-port-bonding-in-linux-592851](https://labex.io/labs/comptia-link-aggregation-port-bonding-in-linux-592851) |

> In this lab, you will learn to implement Link Aggregation (port bonding) in Linux. This technique combines multiple network interfaces into one logical interface to increase throughput and provide fault tolerance. You will use commands like `ip a` to configure, manage, and verify a bonded connection.

## Steps

1. Introduction
2. Identify Available Network Interfaces with `ip a` *(checked)* *(locked)*
3. Create and Enable the Bond Interface 'bond0' *(checked)* *(locked)*
4. Add Interfaces as Slaves to 'bond0' *(checked)* *(locked)*
5. Test Bond Interface Connectivity *(checked)* *(locked)*
6. Verify the Bond Status with `cat /proc/net/bonding/bond0` *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to implement Link Aggregation, also known as port bonding, in a Linux environment. This powerful technique allows you to combine multiple physical network interfaces into a single logical interface, which can increase network throughput and provide fault tolerance. You will gain hands-on experience with essential Linux networking commands to configure and manage a bonded connection.

Following a step-by-step process, you will first identify the available network interfaces on your system using the `ip a` command. For a safe and practical demonstration, we will create two virtual "dummy" interfaces, `dummy1` and `dummy2`, to simulate a multi-interface environment. You will then create a new virtual bond interface, `bond0`, and enslave these two dummy interfaces to it. Subsequently, you will assign a static IP address to the newly created `bond0` interface to enable communication. Finally, you will verify the entire configuration and check the status of the active bond to ensure it is functioning correctly.

## 2. Identify Available Network Interfaces with `ip a`

*Locked on the site. Needs LabEx Pro.*

## 3. Create and Enable the Bond Interface 'bond0'

*Locked on the site. Needs LabEx Pro.*

## 4. Add Interfaces as Slaves to 'bond0'

*Locked on the site. Needs LabEx Pro.*

## 5. Test Bond Interface Connectivity

*Locked on the site. Needs LabEx Pro.*

## 6. Verify the Bond Status with `cat /proc/net/bonding/bond0`

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

