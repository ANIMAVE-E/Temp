# Restore the Report Server After a Disk Mistake

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | EBS Volume Management, Filesystem Mounting, EBS Snapshot Recovery, EC2 Instance Lifecycle |
| Lab page | [https://labex.io/labs/aws-restore-the-report-server-after-a-disk-mistake-727645](https://labex.io/labs/aws-restore-the-report-server-after-a-disk-mistake-727645) |

> Recover an EC2 report application from a pre-incident EBS snapshot, preserve an unrelated reference file and clean up the owned recovery resources.

## Steps

1. Introduction
2. Recover the Application Report *(checked)* *(locked)*
3. Remove the Recovery Exercise Resources *(checked)* *(locked)*
4. Summary *(locked)*

---

## 1. Introduction

A report server is healthy, but a disk mistake erased its working report. An earlier EBS snapshot is available. Your task is to restore the application's original data without damaging the unrelated reference file on the server.

Use the EC2, SSH, volume and snapshot skills from the guided labs. This fresh environment supplies the incident server, damaged data volume, backup and network; it does not reuse resources from earlier labs. Recover the report first, then remove the exercise resources.

### Certification Relevance

| Certification | Exam task | Practice |
| --- | --- | --- |
| **[AWS Certified Cloud Practitioner (CLF-C02)](https://docs.aws.amazon.com/aws-certification/latest/cloud-practitioner-02/cloud-practitioner-02-domain3.html)** | Task 3.3, Task 3.6 | Apply EC2 operation and EBS block storage in one recovery scenario; this does not cover the full certification syllabus. |

### Lab Overview

![Target overview: an earlier snapshot supplies a recovered report volume for the incident EC2 server; the unrelated reference file is preserved.](../../../images/727645/intro-report-recovery-challenge.png)

## 2. Recover the Application Report

*Locked on the site. Needs LabEx Pro.*

## 3. Remove the Recovery Exercise Resources

*Locked on the site. Needs LabEx Pro.*

## 4. Summary

*Locked on the site. Needs LabEx Pro.*

