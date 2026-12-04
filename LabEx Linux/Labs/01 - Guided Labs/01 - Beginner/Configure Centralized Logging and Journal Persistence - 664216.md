# Configure Centralized Logging and Journal Persistence

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Log Viewing, Service Control, System Journal, Network Connection Inspection, Text Pattern Searching |
| Lab page | [https://labex.io/labs/configure-centralized-logging-and-journal-persistence-664216](https://labex.io/labs/configure-centralized-logging-and-journal-persistence-664216) |

> Practice enabling persistent systemd journals and configuring rsyslog to forward messages to a local central receiver.

## Steps

1. Introduction
2. Inspect the Logging Baseline *(checked)* *(locked)*
3. Enable Persistent Journal Storage *(checked)* *(locked)*
4. Configure a Local Central Log Receiver *(checked)* *(locked)*
5. Add a Forwarding Rule and Restart rsyslog *(checked)* *(locked)*
6. Send and Verify a Forwarded Log Message *(checked)* *(locked)*
7. Summary *(locked)*

---

## 1. Introduction

Logs are more useful when they survive reboots and can be sent to a central collection point. In a real environment, the receiver is usually another host. In this lab, you will use the same VM to simulate both sides: rsyslog will listen locally on TCP port `1514`, and a forwarding rule will send selected messages to that listener.

You will inspect the current logging state, enable persistent journals, configure a local rsyslog receiver, add a forwarding rule, and prove that a test message reaches the central log file.

## 2. Inspect the Logging Baseline

*Locked on the site. Needs LabEx Pro.*

## 3. Enable Persistent Journal Storage

*Locked on the site. Needs LabEx Pro.*

## 4. Configure a Local Central Log Receiver

*Locked on the site. Needs LabEx Pro.*

## 5. Add a Forwarding Rule and Restart rsyslog

*Locked on the site. Needs LabEx Pro.*

## 6. Send and Verify a Forwarded Log Message

*Locked on the site. Needs LabEx Pro.*

## 7. Summary

*Locked on the site. Needs LabEx Pro.*

