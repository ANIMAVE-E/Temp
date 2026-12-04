# Your First Hadoop Lab

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | HDFS File Operations, File Comparison, Redirection |
| Lab page | [https://labex.io/labs/linux-your-first-hadoop-lab-729415](https://labex.io/labs/linux-your-first-hadoop-lab-729415) |

> Discover what big data means and where Hadoop fits, then upload a retail text file to HDFS, read it back, and verify its contents in a prepared environment.

## Steps

1. Introduction
2. Upload Your First File to HDFS *(checked)* *(locked)*
3. Read Back and Check the Contents *(checked)* *(locked)*
4. Practice with a New Destination Name *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

You are helping a retailer answer a simple question: **Which products appeared most often in our stores' daily records?** Before you can count anything, you need to collect the files and make sure their contents are available and correct. This lab is your first step in that journey.

### From Everyday Data to Big Data

A single store might keep its daily records in a small file that you can open on a laptop. Now imagine thousands of stores sending records every day, alongside website activity and warehouse updates. You have more data to keep, new data keeps arriving, and the files may have different structures.

**Big data** describes data workloads whose size, arrival rate, or complexity makes them difficult to handle with the tools and resources you currently use. There is no universal number of rows that turns a file into big data. The practical questions are: Can you store the data, process it in the time available, and keep working when equipment fails?

For a small sales file, a spreadsheet, a database, or a Python script may be enough. As workloads grow, one approach is to share storage and processing across several connected computers. A group of computers working together is called a **cluster**; sharing work across them is called **distributed** computing.

### Where Hadoop Fits

**Apache Hadoop** is an open-source collection of tools for storing and processing data across a cluster. Two parts give you a useful starting picture:

| Part | Its job | The retailer's question |
| --- | --- | --- |
| **HDFS** — Hadoop Distributed File System | Store files across machines and maintain copies of their data when configured to do so | Where can we keep the daily input files? |
| **MapReduce** — a batch-processing framework | Divide a processing job into smaller tasks and combine their results | How can we count product labels across those files? |

A **batch** is a bounded collection of data processed together, such as yesterday's files. In later labs, you will run a ready-made counting program. In this lab, you will work with HDFS, the storage part: a calculation is only useful if it reads the intended data.

Hadoop is one part of the wider data-tool landscape. Later courses introduce Hive for SQL queries over files, Spark for programmable data processing, and Kafka for ongoing event delivery. You do not need those tools to begin this lab, and you do not need to memorize their names yet.

### Your First Piece of the Workflow

The retailer's simplified workflow is:

```plaintext
Collect product files → Store them in HDFS → Process a batch → Inspect the counts
                        You start here
```

Your task is to upload one file, read it back, and check that its contents were preserved. Think of this as checking an ingredient before using it in a recipe: successful storage comes before a trustworthy calculation.

The lab provides Hadoop on **one machine**, so you can learn real HDFS commands without installing a cluster. Local files and HDFS files still have separate paths and access commands in this environment. This setup does not demonstrate storage spread across multiple machines or recovery from a machine failure; those ideas will become clearer as you explore HDFS later.

By the end of this lab, you will be able to:

- Distinguish a local file from a file stored in HDFS.
- Create an HDFS directory and upload a file.
- Read an HDFS file and compare it with the local original.
- Upload the same data under a different destination name.

Use the **Terminal** tab throughout this lab. You only need basic terminal skills; Java and Python programming are not required. If paths and terminal commands are new to you, start with the [Linux learning path](https://labex.io/learn/linux).

## 2. Upload Your First File to HDFS

*Locked on the site. Needs LabEx Pro.*

## 3. Read Back and Check the Contents

*Locked on the site. Needs LabEx Pro.*

## 4. Practice with a New Destination Name

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

