# Least-Privilege Log Collector

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Inspection, Container Security, Container Lifecycle, Bind Mounts, Terminal File Editing, Privileged Access, Access Control Models |
| Lab page | [https://labex.io/labs/least-privilege-log-collector-662475](https://labex.io/labs/least-privilege-log-collector-662475) |

> Remove privileged mode from a Dockerized log collector while preserving its ability to read application logs and generate a summary.

## Steps

1. Introduction
2. Remove Privileged Mode *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A log collector was temporarily run as a privileged container during an incident. The incident is over, but the privileged mode is still present in the launch script.

The collector has a narrow job: read one log input and write one summary. In this challenge, you will inspect the runtime privilege setting, remove the unnecessary privileged mode, recreate the collector, and verify it can still read the intended log directory and produce its summary.

## 2. Remove Privileged Mode

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

