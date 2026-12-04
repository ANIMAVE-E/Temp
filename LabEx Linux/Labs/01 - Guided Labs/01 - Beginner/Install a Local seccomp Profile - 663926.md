# Install a Local seccomp Profile

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Pod Security, Resource Inspection, Security Controls, Cluster Architecture, File Creation, File Copying, Filesystem Paths, Pods, Resource Manifests, Workload Logs, Container Exec, Remediation Validation |
| Lab page | [https://labex.io/labs/install-a-local-seccomp-profile-663926](https://labex.io/labs/install-a-local-seccomp-profile-663926) |

> Create a local seccomp profile, install it on a Kubernetes node, and verify that a Pod runs with the expected syscall filter.

## Steps

1. Introduction
2. Confirm seccomp Support *(checked)* *(locked)*
3. Create and Install the Profile *(checked)* *(locked)*
4. Run a Pod with the Localhost Profile *(checked)* *(locked)*
5. Verify Runtime Enforcement *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

seccomp is a Linux kernel feature that restricts which system calls a process can make. Kubernetes can apply seccomp profiles to Pods through `securityContext.seccompProfile`. For CKS-style work, the important skill is understanding the whole evidence chain: the profile must exist on the node, the Pod must reference the correct Localhost path, and runtime evidence must show that the filter is active.

In this lab, you will create a small seccomp profile that allows normal behavior but blocks the `mkdir` and `mkdirat` system calls. You will install it in the kubelet seccomp profile directory on the `labex-v134` minikube node, run a Pod that uses the Localhost profile, and verify that the container enters seccomp filter mode and cannot create a directory.

## 2. Confirm seccomp Support

*Locked on the site. Needs LabEx Pro.*

## 3. Create and Install the Profile

*Locked on the site. Needs LabEx Pro.*

## 4. Run a Pod with the Localhost Profile

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Runtime Enforcement

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

