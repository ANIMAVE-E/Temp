# Prepare Files for a Batch Job

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | HDFS File Operations, Glob Patterns, File Comparison, Pipelines |
| Lab page | [https://labex.io/labs/linux-prepare-files-for-a-batch-job-729397](https://labex.io/labs/linux-prepare-files-for-a-batch-job-729397) |

> Organize retail text files into daily HDFS batches, distinguish stored bytes from data semantics, and create a precise input manifest that excludes unrelated dates and prior results.

## Steps

1. Introduction
2. Separate Stored Text from Its Meaning *(checked)* *(locked)*
3. Organize Deliveries by Date *(checked)* *(locked)*
4. Select and Check One Batch *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

Your retailer now receives files from two stores on two dates. The counting program will process the files you give it; it cannot guess which day you intended or recognize that an old result file should be excluded. A correct program can therefore produce a wrong business answer when its input selection is wrong.

You have learned how to preserve, copy, archive, and export individual files. Here you will move from one file to a **batch input**, a deliberately selected collection of files. You will keep dates separate, compare file counts and contents, and save a **manifest**: a list of the exact HDFS files selected for one run.

HDFS stores file contents without understanding retail columns, dates, or CSV headers. You will observe that boundary before arranging the input. This lab prepares its own local files and an example prior result independently; it does not depend on earlier lab state. Use the Terminal.

## 2. Separate Stored Text from Its Meaning

*Locked on the site. Needs LabEx Pro.*

## 3. Organize Deliveries by Date

*Locked on the site. Needs LabEx Pro.*

## 4. Select and Check One Batch

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

