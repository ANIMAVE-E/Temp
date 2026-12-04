# Service-Aware Failover

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, Service Control, Terminal File Editing, Process Inspection, Service Definitions, System Journal, Text Pattern Searching |
| Lab page | [https://labex.io/labs/service-aware-failover-636574](https://labex.io/labs/service-aware-failover-636574) |

> In this lab, you will learn how to configure Keepalived to monitor a specific service (Nginx) and trigger a failover if the service stops, ensuring high availability.

## Steps

1. Introduction
2. Define the Health Check *(checked)* *(locked)*
3. Track the Script *(checked)* *(locked)*
4. Simulate Application Failure *(checked)* *(locked)*
5. Verify Priority Drop *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In the previous labs, we checked if the **Server** was alive. That's like checking if the actor is standing on stage.

But what if the server is still powered on while the actual application is broken? From a user's point of view, the service is still down even though the node is alive.

In this lab, you will make failover smarter by monitoring the application itself. This is important because node health and service health are not the same thing.

This is a crucial maturity step in HA design. A machine can still respond to VRRP packets while the real user-facing service on that machine is broken. Keepalived can therefore make failover decisions based on application usefulness, not just server existence.

- **The Test**: "Are you running Nginx?"
- **The Consequence**: "If Nginx is dead, your Rank drops by 20 points."

This allows the Backup node (Priority 90) to take over from a sick Master (Priority 100 -> 80) even if the Master's server is still ON.

## 2. Define the Health Check

*Locked on the site. Needs LabEx Pro.*

## 3. Track the Script

*Locked on the site. Needs LabEx Pro.*

## 4. Simulate Application Failure

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Priority Drop

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

