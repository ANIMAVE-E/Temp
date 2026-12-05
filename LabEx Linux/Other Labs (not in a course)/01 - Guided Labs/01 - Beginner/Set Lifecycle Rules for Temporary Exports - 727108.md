# Set Lifecycle Rules for Temporary Exports

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 40 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | S3 Lifecycle Policies, S3 Object Management, S3 Object Organization, File Viewing, Here Documents, File Comparison |
| Lab page | [https://labex.io/labs/aws-set-lifecycle-rules-for-temporary-exports-727108](https://labex.io/labs/aws-set-lifecycle-rules-for-temporary-exports-727108) |

> Configure a scoped S3 lifecycle rule for temporary exports, inspect the stored policy, protect permanent records, and clean up.

## Steps

1. Introduction
2. Inspect Temporary and Permanent Data *(checked)* *(locked)*
3. Write and Apply a Scoped Lifecycle Rule *(checked)* *(locked)*
4. Review the Stored Policy and Unaffected Record *(checked)* *(locked)*
5. Remove the Policy and Exercise Resources *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Temporary exports and permanent records need different retention decisions. Configure an exports-only lifecycle rule, read back its scope and age thresholds, and distinguish saved configuration from future scheduled actions.

Complete **Organize Documents with Keys and Metadata** first for prefixes, properties, downloads, and scoped deletion. The CLI connection, bucket, export, and permanent record are prepared in this fresh VM. Use Terminal and the **AWS View** above Terminal. You will check stored configuration rather than wait for future age-based actions.


### Certification Relevance

| Certification | Exam task | Practice |
| --- | --- | --- |
| **[Cloud Practitioner (CLF-C02)](https://docs.aws.amazon.com/aws-certification/latest/cloud-practitioner-02/cloud-practitioner-02-domain3.html)** | Task 3.6 | S3 storage classes and scoped lifecycle configuration. |
| **[Solutions Architect – Associate (SAA-C03)](https://docs.aws.amazon.com/aws-certification/latest/solutions-architect-associate-03/solutions-architect-associate-03-domain4.html)** | Task 4.1 | S3 storage classes and scoped lifecycle configuration. |
| **[Developer – Associate (DVA-C02)](https://docs.aws.amazon.com/aws-certification/latest/developer-associate-02/developer-associate-02-domain1.html)** | Task 1.3 | S3 storage classes and scoped lifecycle configuration. |
| **[CloudOps Engineer – Associate (SOA-C03)](https://docs.aws.amazon.com/aws-certification/latest/sysops-administrator-associate-03/sysops-administrator-associate-03-domain1.html)** | Task 1.3 | S3 storage classes and scoped lifecycle configuration. |
| **[Security – Specialty (SCS-C03)](https://docs.aws.amazon.com/aws-certification/latest/security-specialty-03/security-specialty-03-domain5.html)** | Task 5.2 | Foundational practice: S3 storage classes and scoped lifecycle configuration. |
| **[Data Engineer – Associate (DEA-C01)](https://docs.aws.amazon.com/aws-certification/latest/data-engineer-associate-01/data-engineer-associate-01-domain2.html)** | Task 2.3 | Foundational practice: S3 storage classes and scoped lifecycle configuration. |

### Lab Overview

![Concept diagram: the stored S3 lifecycle rule targets exports/ with Standard-IA at 30 days and expiration at 90 days; records/ is excluded. This lab configures and reads back the rule without executing future actions.](../../../images/727108/intro-export-retention-policy.png)

## 2. Inspect Temporary and Permanent Data

*Locked on the site. Needs LabEx Pro.*

## 3. Write and Apply a Scoped Lifecycle Rule

*Locked on the site. Needs LabEx Pro.*

## 4. Review the Stored Policy and Unaffected Record

*Locked on the site. Needs LabEx Pro.*

## 5. Remove the Policy and Exercise Resources

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

