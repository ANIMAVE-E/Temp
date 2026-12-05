# Shipping Logs with Promtail

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Terminal File Editing, Connectivity Testing, Directory Navigation, Remote File Transfer, Archive Operations, Command Execution, File Creation, Filesystem Paths, Detached Command Execution, Process Inspection, Log Viewing, Elevated Privileges |
| Lab page | [https://labex.io/labs/shipping-logs-with-promtail-636590](https://labex.io/labs/shipping-logs-with-promtail-636590) |

> In this lab, you will learn how to install and configure Promtail to collect local system logs and ship them to a Loki server, acting as a log collector agent.

## Steps

1. Introduction
2. Download Promtail *(checked)* *(locked)*
3. Configure Scrape Job *(checked)* *(locked)*
4. Configure Destination *(checked)* *(locked)*
5. Start and Verify *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

Once Loki exists as the log store, you still need an agent to collect logs from machines and send them there.

This person is **Promtail** (The Journalist).

Promtail's job is to discover local log files, attach labels, and ship the log streams to Loki.

That makes Promtail the ingestion side of the pipeline. Without a shipper, a log store like Loki has nothing to index because no one is feeding it log streams.

This agent role is important because centralized logging is a pipeline, not just a database. Logs must be collected, labeled, transported, and stored.

In this lab, you will download Promtail, give it an assignment (via a config file), and run it to ship logs to a running Loki server.

## 2. Download Promtail

*Locked on the site. Needs LabEx Pro.*

## 3. Configure Scrape Job

*Locked on the site. Needs LabEx Pro.*

## 4. Configure Destination

*Locked on the site. Needs LabEx Pro.*

## 5. Start and Verify

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

