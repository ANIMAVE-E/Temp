# Forensic Imaging with dd

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Digital Forensics, Elevated Privileges, Output Redirection, Block Device Inspection, Command Execution, Security Controls, Remediation Validation, File Viewing |
| Lab page | [https://labex.io/labs/linux-forensic-imaging-with-dd-656198](https://labex.io/labs/linux-forensic-imaging-with-dd-656198) |

> In this lab, you will practice the absolute first rule of digital forensics - never work on the original evidence. You will use the low-level Linux dd command to securely create an exact, bit-by-bit raw image copy of a suspect storage device, and verify its integrity.

## Steps

1. Introduction
2. Identify the Target Drive (lsblk) *(checked)* *(locked)*
3. Create the Disk Image (dd) *(checked)* *(locked)*
4. Generate Original Drive Hash *(checked)* *(locked)*
5. Verify Image Hash Integrity *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In the field of digital forensics, the absolute first rule is to never perform analysis on the original evidence. Interacting with an original storage device can alter its data, potentially destroying crucial evidence and rendering it inadmissible in a court of law.

To safely analyze a suspect drive, forensic investigators create a "forensic image"—an exact, bit-by-bit replica of the original storage media. This image captures everything, including hidden files, deleted data, and unallocated space.

That last point is what separates forensic imaging from ordinary file copying. A normal file copy only preserves files the operating system currently understands. A forensic image preserves the raw storage contents, including data the filesystem no longer references but which may still contain evidence.

In this lab, you will step into the shoes of a digital forensic investigator. You will learn how to identify a target drive, use the powerful Linux `dd` command to create a raw forensic image, and use cryptographic hashing to mathematically prove that your copy is an exact match of the original evidence.

## 2. Identify the Target Drive (lsblk)

*Locked on the site. Needs LabEx Pro.*

## 3. Create the Disk Image (dd)

*Locked on the site. Needs LabEx Pro.*

## 4. Generate Original Drive Hash

*Locked on the site. Needs LabEx Pro.*

## 5. Verify Image Hash Integrity

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

