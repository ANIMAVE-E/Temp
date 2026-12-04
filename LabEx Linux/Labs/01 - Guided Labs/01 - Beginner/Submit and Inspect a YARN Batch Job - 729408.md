# Submit and Inspect a YARN Batch Job

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | YARN Applications, HDFS File Operations, Command Substitution, File Comparison |
| Lab page | [https://labex.io/labs/shell-submit-and-inspect-a-yarn-batch-job-729408](https://labex.io/labs/shell-submit-and-inspect-a-yarn-batch-job-729408) |

> Run the familiar product WordCount over HDFS inputs using real YARN execution, inspect the application status and logs, and validate and rerun its output safely.

## Steps

1. Introduction
2. Submit the Familiar Algorithm to YARN *(checked)* *(locked)*
3. Inspect the Completed Application *(checked)* *(locked)*
4. Validate and Rerun Without Polluting Input *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

You have followed Map, Shuffle, and Reduce and checked a real local WordCount run. The retailer now wants the same counting rule applied to files in HDFS, using the environment's resource-management services. The business question stays the same; the storage and execution arrangement changes.

**YARN** manages resources for applications. Its **ResourceManager** coordinates resource allocation, while a **NodeManager** manages execution on a worker machine. Each submitted application has an **ApplicationMaster** to coordinate its work, and runs work in allocated **containers**, resource allocations with processes inside them. These YARN containers are not necessarily Docker containers.

You will submit the prepared WordCount JAR, identify its real YARN application, inspect its completed state and logs, and check the HDFS results. A second run will use a different output path so the original input and first result remain available. The lab prepares its own data and starts the services; you do not need the preceding lab's files or Java programming skills. Use the Terminal.

## 2. Submit the Familiar Algorithm to YARN

*Locked on the site. Needs LabEx Pro.*

## 3. Inspect the Completed Application

*Locked on the site. Needs LabEx Pro.*

## 4. Validate and Rerun Without Polluting Input

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

