# Smarter Labeling

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Output Redirection, File Metadata, Terminal File Editing, Detached Command Execution, Process Inspection, Connectivity Testing, Text Pattern Searching, File Creation |
| Lab page | [https://labex.io/labs/smarter-labeling-636591](https://labex.io/labs/smarter-labeling-636591) |

> In this lab, you will learn how to add static labels to Promtail configurations to organize logs by environment and understand the concept of high cardinality.

## Steps

1. Introduction
2. Add a Static Label *(checked)* *(locked)*
3. Restart Promtail *(checked)* *(locked)*
4. Query by Label *(checked)* *(locked)*
5. Understanding High Cardinality *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Imagine a library where every book is thrown into one giant pile. Finding anything would be impossible. To fix this, Librarians use **Labels** (Tags) like "Fiction", "History", or "Cooking" to categorize books on shelves.

In Loki, we use **labels** to organize logs in a similar way.

However, there is a critical rule: do not create too many highly unique labels.

This is one of the most important Loki design rules. Labels are powerful because they make stream selection fast, but they are also expensive when they become too unique.

This matters because log systems store and index labels. Poor labeling strategy can make a logging system expensive or slow, even if the raw logs are fine.

In this lab, you will:

- **Add a Label**: You will tag your logs with `env="production"`.
- **Filter**: You will search for logs using this specific tag.
- **Learn the Rule**: You will learn about "High Cardinality" (Why you shouldn't create a tag for every single user).

## 2. Add a Static Label

*Locked on the site. Needs LabEx Pro.*

## 3. Restart Promtail

*Locked on the site. Needs LabEx Pro.*

## 4. Query by Label

*Locked on the site. Needs LabEx Pro.*

## 5. Understanding High Cardinality

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

