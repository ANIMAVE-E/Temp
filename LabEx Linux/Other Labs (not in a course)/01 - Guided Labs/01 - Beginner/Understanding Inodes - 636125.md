# Understanding Inodes

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Filesystem Inspection, File Metadata, Disk Usage Analysis, File Creation |
| Lab page | [https://labex.io/labs/understanding-inodes-636125](https://labex.io/labs/understanding-inodes-636125) |

> In this lab, you will learn about inodes in Linux. You will diagnose inode exhaustion, check inode usage, and understand why "disk full" errors can occur even when there is free disk space available.

## Steps

1. Introduction
2. Check Inode Usage (df -i) *(checked)* *(locked)*
3. Check File Inode (ls -i) *(checked)* *(locked)*
4. Inode Consumption Test *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

Imagine a library limits both **Shelf Space** and **Index Cards**.

- **Shelf Space**: Disk Space (Bytes).
- **Index Cards**: Inodes (File Count).

Every file needs 1 Inode. If you run out of cards, you can't add books, even if shelves are empty.

In this lab, you will check your supply of "Index Cards".

Inodes are one of those Linux concepts that often stay invisible until something breaks. Then they suddenly matter a lot, because a filesystem can run out of file metadata capacity before it runs out of byte capacity.

## 2. Check Inode Usage (df -i)

*Locked on the site. Needs LabEx Pro.*

## 3. Check File Inode (ls -i)

*Locked on the site. Needs LabEx Pro.*

## 4. Inode Consumption Test

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

