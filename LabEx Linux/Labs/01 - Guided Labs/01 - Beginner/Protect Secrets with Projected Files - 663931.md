# Protect Secrets with Projected Files

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Secret Handling, Secrets, Container Exec, Configuration Volumes, Pods, Workload Configuration, Resource Manifests, Permission Modes, Security Controls |
| Lab page | [https://labex.io/labs/protect-secrets-with-projected-files-663931](https://labex.io/labs/protect-secrets-with-projected-files-663931) |

> Compare environment-based Secret exposure with projected Secret files, then mount only the needed key with a restrictive file mode.

## Steps

1. Introduction
2. Observe Secret Exposure Through Environment Variables *(checked)* *(locked)*
3. Mount Only the Needed Secret Key *(checked)* *(locked)*
4. Inspect the Projected File and Permissions *(checked)* *(locked)*
5. Confirm the Final Container Environment *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Kubernetes Secrets are often needed by workloads, but the way a Pod consumes a Secret affects how much sensitive data the application can see. A common beginner mistake is to expose an entire Secret through environment variables. That makes every key available to the process, even when the application only needs one value.

In this lab, you will create a Secret with several keys, observe how `envFrom` exposes all of them, and then replace that pattern with a projected Secret file. The safer Pod will mount only the needed key at a known path, use a restrictive file mode, and avoid putting the Secret values into the container environment.

## 2. Observe Secret Exposure Through Environment Variables

*Locked on the site. Needs LabEx Pro.*

## 3. Mount Only the Needed Secret Key

*Locked on the site. Needs LabEx Pro.*

## 4. Inspect the Projected File and Permissions

*Locked on the site. Needs LabEx Pro.*

## 5. Confirm the Final Container Environment

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

