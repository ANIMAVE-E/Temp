# High Availability Cluster

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Network Interface Inspection, Routing Tables, Package Lifecycle, Terminal File Editing, Service Control, IP Addressing |
| Lab page | [https://labex.io/labs/high-availability-cluster-641236](https://labex.io/labs/high-availability-cluster-641236) |

> In this challenge, you will configure Keepalived to manage a Virtual IP (VIP), ensuring high availability for your services.

## Steps

1. Introduction
2. High Availability Cluster *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Welcome to **Project: High Availability & Automation**.

#### Phase 3: High Availability Cluster

We have scalable web servers and a load balancer. But the Load Balancer is now a Single Point of Failure (SPOF). If it crashes, the entire site goes dark.

Your task is to implement **Keepalived** to manage a floating Virtual IP (VIP). This ensures that if the primary node fails, a backup node can instantly take over the IP address.

**Goals:**

1. **Identify** the primary network interface.
2. **Install** and configure Keepalived.
3. **Define** a VRRP instance with `state MASTER`.
4. **Assign** a Virtual IP (`10.0.0.100`) that will float between nodes.

## 2. High Availability Cluster

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

