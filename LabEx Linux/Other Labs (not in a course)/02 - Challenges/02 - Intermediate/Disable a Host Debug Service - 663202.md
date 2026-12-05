# Disable a Host Debug Service

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Network Connection Inspection, Connectivity Testing, Cluster Architecture, Resource Inspection, Attack Surface, Remediation Validation |
| Lab page | [https://labex.io/labs/disable-a-host-debug-service-663202](https://labex.io/labs/disable-a-host-debug-service-663202) |

> Stop, disable, and mask a challenge-owned host debug service while keeping Docker and Kubernetes healthy.

## Steps

1. Introduction
2. Disable a Host Debug Service *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Cluster hosts sometimes accumulate temporary debug services during incident handling or troubleshooting. A service that exposes host or cluster notes on a local port may look harmless, but it becomes a persistence and information exposure risk when it remains enabled after the investigation.

In this challenge, a challenge-owned `systemd` service is running on the host and exposing local debug content. Your task is to remove that runtime exposure by stopping, disabling, and masking only the debug service while leaving Docker, minikube, and the Kubernetes API healthy.

## 2. Disable a Host Debug Service

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

