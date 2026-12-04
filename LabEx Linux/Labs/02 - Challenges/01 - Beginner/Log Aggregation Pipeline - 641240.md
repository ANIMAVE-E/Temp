# Log Aggregation Pipeline

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Directory Creation, Remote File Transfer, Archive Operations, Terminal File Editing, Detached Command Execution, Process Inspection, Connectivity Testing, Log Viewing |
| Lab page | [https://labex.io/labs/log-aggregation-pipeline-641240](https://labex.io/labs/log-aggregation-pipeline-641240) |

> In this challenge, you will deploy the Loki stack (Loki and Promtail) to aggregate and query system logs centrally.

## Steps

1. Introduction
2. Log Aggregation Pipeline *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Welcome to **Project: Observability Stack**.

#### Phase 3: Log Aggregation Pipeline

Metrics tell you *when* something is wrong, but logs tell you *why*. Debugging issues by SSH-ing into servers and running `grep` is inefficient and dangerous at scale. You need a centralized logging system.

Your task is to deploy the logging stack using **Loki** (the aggregator) and **Promtail** (the collector).

**Goals:**

1. **Deploy Loki** to store and query logs.
2. **Deploy Promtail** to scrape system logs.
3. **Configure** the pipeline to ship `/var/log/syslog` to Loki.

## 2. Log Aggregation Pipeline

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

