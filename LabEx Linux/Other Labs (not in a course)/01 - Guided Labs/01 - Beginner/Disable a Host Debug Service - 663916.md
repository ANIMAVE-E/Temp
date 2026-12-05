# Disable a Host Debug Service

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Cluster Architecture, Resource Inspection, Attack Surface, Network Connection Inspection, Connectivity Testing, Remediation Validation, Service Definitions |
| Lab page | [https://labex.io/labs/disable-a-host-debug-service-663916](https://labex.io/labs/disable-a-host-debug-service-663916) |

> Practice disabling a lab-created host debug service while keeping Kubernetes and LabEx platform services healthy.

## Steps

1. Introduction
2. Identify the Target Service Safely *(checked)* *(locked)*
3. Inspect the Debug Endpoint *(checked)* *(locked)*
4. Stop and Disable the Debug Service *(checked)* *(locked)*
5. Confirm Kubernetes Still Works *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In the previous host-hardening lab, you inspected listening sockets and running services without changing the host. The next safe step is to practice reducing host attack surface on a controlled target. In real systems, disabling the wrong service can break SSH access, container runtime behavior, kubelet health, or the learner environment itself, so this lab uses a harmless debug service created only for this exercise.

In this lab, you will inspect a lab-created `cks-debug-server.service`, understand why an unnecessary debug endpoint is risky, stop the service, disable it from starting again, and then confirm the Kubernetes cluster still works. The goal is not to disable as many services as possible. The goal is to make one narrow, evidence-based hardening change and verify both the security outcome and the operational impact.

## 2. Identify the Target Service Safely

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect the Debug Endpoint

*Locked on the site. Needs LabEx Pro.*

## 4. Stop and Disable the Debug Service

*Locked on the site. Needs LabEx Pro.*

## 5. Confirm Kubernetes Still Works

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

