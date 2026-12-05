# Restore Application Data and Rebuild Resources

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 90 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | CloudFormation Stack Lifecycle, EBS Volume Management, RDS Data Recovery, Parameter Store Configuration, EBS Snapshot Recovery, Filesystem Mounting, Resource Queries |
| Lab page | [https://labex.io/labs/aws-restore-application-data-and-rebuild-resources-727717](https://labex.io/labs/aws-restore-application-data-and-rebuild-resources-727717) |

> Recover an order application from database and EBS snapshots, rebuild its private network with CloudFormation, prove the restored data and remove only the disposable deployment.

## Steps

1. Introduction
2. Recover the Order Service *(checked)* *(locked)*
3. Recover and Serve the Report *(checked)* *(locked)*
4. Remove the Disposable Recovery Deployment *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

An order application has lost its database and report volume. The recovery team has a database snapshot, an EBS snapshot and a network template, but no working application deployment. Rebuilding empty resources would make health checks pass while losing the business data.

Complete the previous two project challenges and the snapshot/recovery capabilities in AWS RDS, AWS EC2 and EBS and AWS CloudFormation for Beginners first. This challenge starts independently with its own recovery fixtures and configured CLI; it uses no resources or credentials from earlier VMs. Use Terminal for ordinary AWS commands and AWS View for the resulting service state.

Success means the original orders and report are served through a private application rebuilt from those recovery inputs, with permissions retained and only owned disposable resources removed afterward.

### Certification Relevance

| Certification | Exam task | Practice |
| --- | --- | --- |
| **[Solutions Architect – Associate (SAA-C03)](https://docs.aws.amazon.com/aws-certification/latest/solutions-architect-associate-03/solutions-architect-associate-03-domain2.html)** | Task 2.2; [Task 1.3](https://docs.aws.amazon.com/aws-certification/latest/solutions-architect-associate-03/solutions-architect-associate-03-domain1.html) | Apply backup and restore capabilities to recover a workload. Retain data protection and private access boundaries during recovery. This is scoped practice; it does not measure multi-Region disaster recovery, RTO or RPO. |

### Lab Overview

![Concept diagram: CloudFormation rebuilds the network; RDS and EBS snapshots restore separate order and report data for the private application.](../../../images/727717/intro-application-data-recovery.png)

## 2. Recover the Order Service

*Locked on the site. Needs LabEx Pro.*

## 3. Recover and Serve the Report

*Locked on the site. Needs LabEx Pro.*

## 4. Remove the Disposable Recovery Deployment

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

