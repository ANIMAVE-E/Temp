# Viewing Service Logs with journalctl

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | System Journal, Log Viewing, Service Control |
| Lab page | [https://labex.io/labs/viewing-service-logs-with-journalctl-636467](https://labex.io/labs/viewing-service-logs-with-journalctl-636467) |

> In this lab, you will learn how to use the journalctl command to view and monitor systemd service logs, specifically focusing on the SSH service to debug and track system activities.

## Steps

1. Introduction
2. View Service Filtered Logs *(checked)* *(locked)*
3. Follow Logs (Real-time) *(checked)* *(locked)*
4. Trigger Log Events *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

Every service produces logs, and on many modern Linux systems those logs are collected by the **systemd journal**.
`journalctl` is the tool used to read that journal. Unlike plain text logs in `/var/log`, the journal is a structured log database managed by `systemd`.

- **View Logs**: Read the history.
- **Follow Logs** (`-f`): Watch new entries appear in real-time.

In this lab, you will monitor the **SSH** service logs. This is a useful skill because service logs are often the fastest way to understand why a system component is failing or behaving strangely.

## 2. View Service Filtered Logs

*Locked on the site. Needs LabEx Pro.*

## 3. Follow Logs (Real-time)

*Locked on the site. Needs LabEx Pro.*

## 4. Trigger Log Events

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

