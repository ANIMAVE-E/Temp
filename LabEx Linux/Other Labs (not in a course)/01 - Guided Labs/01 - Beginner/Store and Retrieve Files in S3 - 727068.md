# Store and Retrieve Files in S3

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | S3 Object Management, File Viewing, Redirection, File Comparison |
| Lab page | [https://labex.io/labs/linux-store-and-retrieve-files-in-s3-727068](https://labex.io/labs/linux-store-and-retrieve-files-in-s3-727068) |

> Use the AWS CLI to store, update, and retrieve reports in S3, observe storage changes, and clean up your resources.

## Steps

1. Introduction
2. Create Your Storage Bucket *(checked)* *(locked)*
3. Upload and Inspect the Report *(checked)* *(locked)*
4. Update and Retrieve the Stored Copy *(checked)* *(locked)*
5. Clean Up Your Storage *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

A daily report needs a stored copy that colleagues can retrieve after the source changes. This first S3 lab follows one report from upload through replacement and retrieval, then teaches the object-before-bucket deletion dependency.

Amazon S3 stores files as objects inside a bucket; each object has a key that names it within that bucket.

You should be comfortable entering AWS CLI commands in Terminal and viewing results in AWS View. If this is new, start with [AWS Foundations for Beginners](https://labex.io/courses/aws-foundations-for-beginners). The CLI connection and `report.txt` are prepared in this fresh VM; no personal AWS login or earlier resources are needed. Use Terminal for commands and the **AWS View** above Terminal to observe this lab's storage.


### Certification Relevance

| Certification | Exam task | Practice |
| --- | --- | --- |
| **[Cloud Practitioner (CLF-C02)](https://docs.aws.amazon.com/aws-certification/latest/cloud-practitioner-02/cloud-practitioner-02-domain3.html)** | Task 3.6 | S3 object storage, uploads, updates, and downloads. |
| **[Solutions Architect – Associate (SAA-C03)](https://docs.aws.amazon.com/aws-certification/latest/solutions-architect-associate-03/solutions-architect-associate-03-domain3.html)** | Task 3.1 | S3 object storage, uploads, updates, and downloads. |
| **[Developer – Associate (DVA-C02)](https://docs.aws.amazon.com/aws-certification/latest/developer-associate-02/developer-associate-02-domain1.html)** | Task 1.3 | S3 object storage, uploads, updates, and downloads. |
| **[Data Engineer – Associate (DEA-C01)](https://docs.aws.amazon.com/aws-certification/latest/data-engineer-associate-01/data-engineer-associate-01-domain1.html)** | Task 1.1 | Foundational practice: S3 object storage, uploads, updates, and downloads. |

### Lab Overview

![Concept diagram: AWS CLI uploads and replaces report.txt in an S3 bucket, then downloads the stored object for comparison; AWS View reads storage.](../../../images/727068/intro-report-round-trip.png)

## 2. Create Your Storage Bucket

*Locked on the site. Needs LabEx Pro.*

## 3. Upload and Inspect the Report

*Locked on the site. Needs LabEx Pro.*

## 4. Update and Retrieve the Stored Copy

*Locked on the site. Needs LabEx Pro.*

## 5. Clean Up Your Storage

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

