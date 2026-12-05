# Restoring Contexts

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Security Controls, File Metadata, Command Execution, Directory Listing, File Searching |
| Lab page | [https://labex.io/labs/restoring-contexts-636560](https://labex.io/labs/restoring-contexts-636560) |

> In this lab, you will learn how to manage SELinux file contexts. You will practice identifying incorrect labels using matchpathcon and fixing them using the restorecon command on individual files and directories.

## Steps

1. Introduction
2. Verify Context Mismatch *(checked)* *(locked)*
3. Fix the Context *(checked)* *(locked)*
4. Verify the Fix *(checked)* *(locked)*
5. Restore Recursively *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

In this lab, you will learn how to fix SELinux file contexts.

Sometimes, files end up with the wrong security label. This can happen if you move files from one place to another or create them in non-standard ways. When labels are wrong, SELinux blocks access, and services stop working even though the files seem to exist normally.

You will work with two primary tools:

- `matchpathcon`: Checks what the correct label *should* be for a file path.
- `restorecon`: Resets the file label to its correct default value.

You will start by identifying a file with an incorrect context and then fix it. Finally, you will learn how to fix an entire directory at once.

## 2. Verify Context Mismatch

*Locked on the site. Needs LabEx Pro.*

## 3. Fix the Context

*Locked on the site. Needs LabEx Pro.*

## 4. Verify the Fix

*Locked on the site. Needs LabEx Pro.*

## 5. Restore Recursively

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

