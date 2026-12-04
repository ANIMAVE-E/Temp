# Detect Runtime File Drift

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | ConfigMaps, Hashing, Digital Forensics, Security Reporting, Container Exec, Remediation Validation, File Viewing, Pods, Resource Inspection, Deployments, Rolling Updates, Volumes |
| Lab page | [https://labex.io/labs/detect-runtime-file-drift-663914](https://labex.io/labs/detect-runtime-file-drift-663914) |

> Compare approved configuration with a live runtime file, restore the declarative source, restart the workload, and verify the runtime copy.

## Steps

1. Introduction
2. Review the Approved Source and Observed Drift *(checked)* *(locked)*
3. Compare the Manifest, ConfigMap, and Runtime File *(checked)* *(locked)*
4. Restore the Declarative Source and Restart the Workload *(checked)* *(locked)*
5. Verify the Runtime File and Record Evidence *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Runtime file drift happens when a file inside a running container no longer matches the approved configuration source. It can be caused by a manual edit, unsafe debug behavior, or a container command that writes into a mutable path. The fix should restore the declarative source and restart the workload, not only edit the current container.

In this lab, a payment workload copies a ConfigMap file into a writable runtime directory. The approved source file has a checksum, but both the running file and the staged manifest contain drift indicators. You will compare the sources, restore the manifest and live ConfigMap, roll out a clean Pod, and verify the runtime file checksum.

## 2. Review the Approved Source and Observed Drift

*Locked on the site. Needs LabEx Pro.*

## 3. Compare the Manifest, ConfigMap, and Runtime File

*Locked on the site. Needs LabEx Pro.*

## 4. Restore the Declarative Source and Restart the Workload

*Locked on the site. Needs LabEx Pro.*

## 5. Verify the Runtime File and Record Evidence

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

