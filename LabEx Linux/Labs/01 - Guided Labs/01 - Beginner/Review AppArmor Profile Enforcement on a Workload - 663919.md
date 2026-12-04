# Review AppArmor Profile Enforcement on a Workload

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Pod Security, Resource Inspection, Kernel Information, Cluster Architecture, Command Execution, Security Controls, Pods, Resource Manifests, Workload Logs, Container Exec, Remediation Validation, Security Reporting |
| Lab page | [https://labex.io/labs/review-apparmor-profile-enforcement-on-a-workload-663919](https://labex.io/labs/review-apparmor-profile-enforcement-on-a-workload-663919) |

> Load a local AppArmor profile, request it from a Pod, and verify whether the runtime actually enforces it.

## Steps

1. Introduction
2. Confirm AppArmor and Kubernetes Support *(checked)* *(locked)*
3. Write and Load a Localhost Profile *(checked)* *(locked)*
4. Request the Profile from a Pod *(checked)* *(locked)*
5. Verify Runtime Enforcement Evidence *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

AppArmor is a Linux security module that can confine what a process is allowed to do. In Kubernetes, a Pod can request the runtime default AppArmor profile, an unconfined profile, or a Localhost profile that has already been loaded on the node. For CKS-style work, the important skill is not only writing the field in a manifest. You also need to prove that the profile is loaded and that the container runtime actually applied it.

In the previous lab, you reviewed kubelet exposure without changing node configuration. In this lab, you will move one step deeper into node and workload security. You will load a small AppArmor profile, create a workload that requests that profile, and then inspect the runtime evidence. The LabEx `labex-v134` minikube environment accepts the AppArmor request but does not apply the profile to the container runtime path, so this lab teaches an important practical lesson: a security setting in YAML is not enough until runtime evidence confirms enforcement.

## 2. Confirm AppArmor and Kubernetes Support

*Locked on the site. Needs LabEx Pro.*

## 3. Write and Load a Localhost Profile

*Locked on the site. Needs LabEx Pro.*

## 4. Request the Profile from a Pod

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Runtime Enforcement Evidence

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

