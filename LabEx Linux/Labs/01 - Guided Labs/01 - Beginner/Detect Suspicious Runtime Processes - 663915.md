# Detect Suspicious Runtime Processes

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Deployments, Container Exec, Process Inspection, Remediation Validation, Pods, Resource Inspection, Incident Response, Intrusion Detection, Digital Forensics, Resource Manifests, Rolling Updates, Security Reporting |
| Lab page | [https://labex.io/labs/detect-suspicious-runtime-processes-663915](https://labex.io/labs/detect-suspicious-runtime-processes-663915) |

> Inspect live container process arguments, identify unauthorized command drift, repair the workload manifest, and verify a clean rollout.

## Steps

1. Introduction
2. Inspect the Incident Request and Running Pod *(checked)* *(locked)*
3. Find the Suspicious Runtime Process *(checked)* *(locked)*
4. Repair the Source Manifest and Roll Out a Clean Pod *(checked)* *(locked)*
5. Verify a Clean Runtime and Record Evidence *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Runtime inspection helps confirm whether a running container still matches its intended workload source. A suspicious background process can indicate command drift, an unsafe debug change, or a compromised startup command. In Kubernetes, removing that drift only from the live process is not enough; if the Deployment manifest still contains the suspicious command, the next rollout can recreate it.

In this lab, you will inspect a running Pod, find an unauthorized command marker named `shadow-collector`, repair the Deployment source manifest, roll out a clean Pod, and record evidence that the workload is both clean and still healthy.

## 2. Inspect the Incident Request and Running Pod

*Locked on the site. Needs LabEx Pro.*

## 3. Find the Suspicious Runtime Process

*Locked on the site. Needs LabEx Pro.*

## 4. Repair the Source Manifest and Roll Out a Clean Pod

*Locked on the site. Needs LabEx Pro.*

## 5. Verify a Clean Runtime and Record Evidence

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

