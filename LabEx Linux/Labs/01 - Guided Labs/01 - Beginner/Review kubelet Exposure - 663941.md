# Review kubelet Exposure

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Cluster Architecture, Resource Inspection, Attack Surface, Security Controls, Kubectl Operations, Asset Identification, Secure Remote Access, Connectivity Testing, File Viewing, Security Reporting, Remediation Validation |
| Lab page | [https://labex.io/labs/review-kubelet-exposure-663941](https://labex.io/labs/review-kubelet-exposure-663941) |

> Inspect kubelet endpoint reachability and kubelet security configuration without changing node settings.

## Steps

1. Introduction
2. Locate the Node and kubelet Target *(checked)* *(locked)*
3. Test Unauthenticated kubelet HTTPS Access *(checked)* *(locked)*
4. Inspect kubelet Security Configuration *(checked)* *(locked)*
5. Confirm the Review Stayed Read-Only *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Kubelet runs on each Kubernetes node and is responsible for managing Pods, volumes, container status, and node-level interactions. Because kubelet sits close to the container runtime and workload data, kubelet exposure is an important CKS system-hardening topic. A poorly protected kubelet endpoint can reveal Pod information or allow dangerous operations.

In the previous labs, you inspected the host attack surface and disabled a lab-created debug service. In this lab, you will stay in read-only mode and review kubelet exposure safely. You will identify the node address, test what unauthenticated HTTPS requests can reach, inspect kubelet security-related configuration inside the `labex-v134` minikube node, and summarize the evidence without changing kubelet flags or restarting services.

## 2. Locate the Node and kubelet Target

*Locked on the site. Needs LabEx Pro.*

## 3. Test Unauthenticated kubelet HTTPS Access

*Locked on the site. Needs LabEx Pro.*

## 4. Inspect kubelet Security Configuration

*Locked on the site. Needs LabEx Pro.*

## 5. Confirm the Review Stayed Read-Only

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

