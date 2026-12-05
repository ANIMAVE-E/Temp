# Inspect Traffic and Firewall Service Paths

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Host Firewall Rules, Service Control, Network Connection Inspection, Service Definitions |
| Lab page | [https://labex.io/labs/inspect-traffic-and-firewall-service-paths-664227](https://labex.io/labs/inspect-traffic-and-firewall-service-paths-664227) |

> Practice checking a listening service, testing loopback traffic, finding a missing firewalld port rule, and opening the port.

## Steps

1. Introduction
2. Check the Service State *(checked)* *(locked)*
3. Inspect the Listening Socket *(checked)* *(locked)*
4. Find the Missing Firewall Rule *(checked)* *(locked)*
5. Open the Service Port *(checked)* *(locked)*
6. Verify the Complete Service Path *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

When a network service is unreachable, check the path in layers: service state, listening socket, local request, firewall rule, then final access. This keeps you from opening firewall ports for a service that is not even listening.

In this lab, a small HTTP service listens on TCP port `8088`, but firewalld does not allow that port. You will inspect the service path and add the missing permanent firewall rule.

## 2. Check the Service State

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect the Listening Socket

*Locked on the site. Needs LabEx Pro.*

## 4. Find the Missing Firewall Rule

*Locked on the site. Needs LabEx Pro.*

## 5. Open the Service Port

*Locked on the site. Needs LabEx Pro.*

## 6. Verify the Complete Service Path

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

