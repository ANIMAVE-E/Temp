# Alert Manager Configuration

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Directory Creation, Remote File Transfer, Archive Operations, Detached Command Execution, Terminal File Editing, Service Control, Connectivity Testing, Alert Triage |
| Lab page | [https://labex.io/labs/alert-manager-configuration-641238](https://labex.io/labs/alert-manager-configuration-641238) |

> In this challenge, you will configure Prometheus alerting rules and Alertmanager to detect service failures and handle notifications.

## Steps

1. Introduction
2. Alerting Pipeline *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

Welcome to **Project: Observability Stack**.

#### Phase 4: Alert Manager Configuration

Dashboards are great for investigation, but you can't stare at them 24/7. You need a system that proactively notifies you when something breaks.

Your task is to complete the alerting pipeline by deploying **Alertmanager** and configuring **Prometheus** to trigger alerts when a service goes down.

**Goals:**

1. **Deploy Alertmanager** to handle notifications.
2. **Configure Prometheus** to communicate with Alertmanager.
3. **Define** an alert rule named `InstanceDown` (trigger if `up == 0`).
4. **Simulate** a failure by stopping the monitored `node_exporter` service.
5. **Verify** that the alert fires and reaches Alertmanager.

## 2. Alerting Pipeline

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

