# Testing Failover

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Network Interface Inspection, Process Inspection, IP Addressing, Connectivity Testing, Process Signals, Detached Command Execution |
| Lab page | [https://labex.io/labs/testing-failover-636575](https://labex.io/labs/testing-failover-636575) |

> In this lab, you will learn how to test high availability failover by simulating a node failure and verifying Virtual IP (VIP) migration between Master and Backup nodes using Keepalived.

## Steps

1. Introduction
2. Check Initial State *(checked)* *(locked)*
3. Simulate Failure *(checked)* *(locked)*
4. Verify Failover *(checked)* *(locked)*
5. Verify Failback *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will verify the high-availability behavior of Keepalived by simulating a failure scenario.

To simulate a real cluster without needing multiple physical machines, we have pre-configured a "Network Namespace" environment for you. This creates two isolated "Virtual Nodes" on the current system:

1. **Master Node** (Priority 100):
   - Isolated in the `master` namespace.
   - IP Address: `192.168.10.2`
   - Primary role: Holds the Virtual IP (VIP) when active.
2. **Backup Node** (Priority 90):
   - Isolated in the `backup` namespace.
   - IP Address: `192.168.10.3`
   - Secondary role: Takes over the VIP only if the Master fails.
3. **Virtual IP (VIP)**: `192.168.10.10`
   - This is the floating address that your users would connect to. It automatically moves between nodes.

Testing matters because HA configuration is only useful if failover actually works under failure conditions. You will validate the setup through three key stages:

This is one of the most important operational lessons in the module. High availability should never be assumed just because configuration files look correct. It must be exercised under realistic failure conditions.

1. **Health Check**: Confirm the cluster is healthy and the Master holds the VIP.
2. **Simulate Disaster**: Intentionally "kill" the Master node to force a failover.
3. **Verify Recovery**: Observe the Backup node taking charge, and then watch the Master reclaim authority when it comes back online.

Let's verify that your setup allows the show to go on, even when the lead actor quits!

## 2. Check Initial State

*Locked on the site. Needs LabEx Pro.*

## 3. Simulate Failure

*Locked on the site. Needs LabEx Pro.*

## 4. Verify Failover

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Failback

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

