# Index the Collection Within Budget

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 60 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Resource Limits, Kernel Messages, Container Inspection |
| Lab page | [https://labex.io/labs/docker-index-the-collection-within-budget-738172](https://labex.io/labs/docker-index-the-collection-within-budget-738172) |

> Diagnose a real container memory-limit failure and build a complete searchable HTML index within the unchanged budget.

## Steps

1. Introduction
2. Build the Complete Index Within Its Budget *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

The Riverside collection needs a searchable index of six HTML oral-history documents. The provided container tool really parses their HTML and counts Unicode words, but its four-worker batch exceeds a 160 MiB memory budget. Diagnose that failure using evidence tied to the exact container, then produce the complete index without raising the limit or removing documents.

You should know basic Docker run, terminal paths and the purpose of bind mounts. This lab explains the memory options, actual user IDs, quoted paths, command substitution and small evidence-reading pipeline before use. Python programming, HTML authoring and search-algorithm implementation are not required. Docker, the indexing image and read-only Search Desk are prepared.

The corpus is explicitly synthetic: each document contains 10,000 expanded teaching excerpts to make real parser memory pressure observable. The result is a real index over those bytes, not a simulated allocation or production capacity guarantee. Allow about 60 minutes including reading and ordinary mistakes; this is an author estimate.

## 2. Build the Complete Index Within Its Budget

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

