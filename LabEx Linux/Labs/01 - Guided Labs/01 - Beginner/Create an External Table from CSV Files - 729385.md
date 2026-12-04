# Create an External Table from CSV Files

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Hive Table Metadata, HDFS File Operations, Text Counting, Hive Serialization |
| Lab page | [https://labex.io/labs/linux-create-an-external-table-from-csv-files-729385](https://labex.io/labs/linux-create-an-external-table-from-csv-files-729385) |

> Map a simple retail CSV to a Hive external table, verify columns and header handling, change the mapped location, and observe data preservation when a disposable external table is dropped.

## Steps

1. Introduction
2. Inspect and Upload the Source Files *(checked)* *(locked)*
3. Define the File-to-Table Mapping *(checked)* *(locked)*
4. Point the Same Table at a New Source *(checked)* *(locked)*
5. Drop Only a Disposable Table Definition *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In the first Hive lab, a prepared table let you query order rows immediately. Now the retailer has supplied CSV files, but a file sitting in storage is not yet a table Hive knows how to query. You need to describe its fields and identify the directory holding its data.

An **external table** is a table definition referring to data managed separately from that definition. Its **schema** specifies column names and types, and its **LOCATION** points to stored files. Creating the definition does not upload the files or rewrite their contents. Hive keeps table metadata in its Metastore, while the records remain in storage.

You will upload two simple CSV sources, map the first with an explicit schema, switch the mapping to the second, and drop only a disposable external-table definition. The final experiment uses explicit data-retention properties on this course's Hive version; it is not a promise that dropping every possible Hive table preserves files. Services and local inputs are prepared independently, and no Hadoop course or programming language is required. Use the Terminal.

## 2. Inspect and Upload the Source Files

*Locked on the site. Needs LabEx Pro.*

## 3. Define the File-to-Table Mapping

*Locked on the site. Needs LabEx Pro.*

## 4. Point the Same Table at a New Source

*Locked on the site. Needs LabEx Pro.*

## 5. Drop Only a Disposable Table Definition

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

