# Monitor Storage Performance

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Block Device Inspection, Text Field Extraction, Output Redirection, File Viewing, Command Execution, Kernel Information |
| Lab page | [https://labex.io/labs/monitor-storage-performance-663396](https://labex.io/labs/monitor-storage-performance-663396) |

> Learn how to observe storage I/O with a lab-owned block device, timed dd workloads, and kernel disk statistics.

## Steps

1. Introduction
2. Inspect the Lab Storage Device *(checked)* *(locked)*
3. Capture Baseline I/O Counters *(checked)* *(locked)*
4. Run and Measure a Write Workload *(checked)* *(locked)*
5. Run and Measure a Read Workload *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Storage performance troubleshooting starts by connecting a workload to observable I/O evidence. Linux exposes block device information through tools such as `lsblk`, and it exposes live I/O counters through kernel interfaces such as `/sys/block/<device>/stat`. You do not always need a large benchmarking suite to start investigating; a careful before-and-after measurement can already show whether reads or writes reached the expected device.

In this lab, setup prepares a safe loop-backed block device under `/home/labex/project`. You will inspect the device, capture baseline kernel counters, run timed write and read workloads with `dd`, then compare the counters after each workload. The goal is not to chase a specific speed number; the goal is to learn a repeatable observation workflow.

## 2. Inspect the Lab Storage Device

*Locked on the site. Needs LabEx Pro.*

## 3. Capture Baseline I/O Counters

*Locked on the site. Needs LabEx Pro.*

## 4. Run and Measure a Write Workload

*Locked on the site. Needs LabEx Pro.*

## 5. Run and Measure a Read Workload

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

