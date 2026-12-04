# Verify Kubernetes Binaries

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Security Controls, Hashing, Kubectl Operations, Asset Identification, Resource Inspection, Security Reporting, File Copying, Permission Modification, Remediation Validation, Deployments, Rolling Updates |
| Lab page | [https://labex.io/labs/verify-kubernetes-binaries-663948](https://labex.io/labs/verify-kubernetes-binaries-663948) |

> Learn how to verify staged Kubernetes helper binaries with SHA256 before using an approved local kubectl helper.

## Steps

1. Introduction
2. Inspect the Verification Request and Candidates *(checked)* *(locked)*
3. Compare SHA256 Digests *(checked)* *(locked)*
4. Install and Test the Approved Helper *(checked)* *(locked)*
5. Deploy with the Verified Helper *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Before using an administrative binary, you should verify that it is the expected artifact. A filename such as `kubectl-alpha` or a version-looking string is not enough. Attackers can rename a file, change a wrapper script, or ship a tool that prints a believable version while doing something else.

In this lab, you will inspect three staged Kubernetes helper candidates, compare their SHA256 digests with an approved checksum, install only the approved helper as `/home/labex/project/bin/kubectl`, record stable verification evidence, and use the selected helper to deploy a small workload. The staged helpers are local wrapper scripts for training, but the verification workflow is the same pattern you use for real binaries: inspect, hash, compare, select, and then use only the verified artifact.

## 2. Inspect the Verification Request and Candidates

*Locked on the site. Needs LabEx Pro.*

## 3. Compare SHA256 Digests

*Locked on the site. Needs LabEx Pro.*

## 4. Install and Test the Approved Helper

*Locked on the site. Needs LabEx Pro.*

## 5. Deploy with the Verified Helper

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

