# Identify Application Library and Runtime Failures

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Log Viewing, File Creation, Package Inspection, File Searching, File Metadata, Elevated Privileges |
| Lab page | [https://labex.io/labs/identify-application-library-and-runtime-failures-664225](https://labex.io/labs/identify-application-library-and-runtime-failures-664225) |

> Practice diagnosing a shared library runtime failure with ldd, ld.so.conf.d, ldconfig, and final application validation.

## Steps

1. Introduction
2. Reproduce the Runtime Failure *(checked)* *(locked)*
3. Inspect Shared Library Resolution *(checked)* *(locked)*
4. Find the Library on Disk *(checked)* *(locked)*
5. Add the Library Directory to the Linker Cache *(checked)* *(locked)*
6. Run the Application Successfully *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

An application can fail even when the binary exists and the library file exists. The dynamic linker must know where to search for shared libraries at runtime.

In this lab, `/usr/local/bin/rhce-runtime-app` depends on `librhce_message.so`, which is stored in `/opt/rhce-runtime/lib`. The library directory is not in the linker cache, so the application fails. You will diagnose the missing runtime path and repair it.

## 2. Reproduce the Runtime Failure

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect Shared Library Resolution

*Locked on the site. Needs LabEx Pro.*

## 4. Find the Library on Disk

*Locked on the site. Needs LabEx Pro.*

## 5. Add the Library Directory to the Linker Cache

*Locked on the site. Needs LabEx Pro.*

## 6. Run the Application Successfully

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

