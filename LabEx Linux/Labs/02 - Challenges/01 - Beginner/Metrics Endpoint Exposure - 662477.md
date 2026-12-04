# Metrics Endpoint Exposure

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Inspection, Port Publishing, Container Lifecycle, Terminal File Editing, Connectivity Testing, Attack Surface |
| Lab page | [https://labex.io/labs/metrics-endpoint-exposure-662477](https://labex.io/labs/metrics-endpoint-exposure-662477) |

> Remediate a containerized billing helper whose internal metrics endpoint is accidentally published on the host while preserving the business endpoint.

## Steps

1. Introduction
2. Remove the Metrics Host Port *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A billing helper was containerized during a release rehearsal. The business endpoint is meant to stay available from the host, but a metrics endpoint used for internal troubleshooting was also published during testing.

The boundary is per-port: the business port belongs on the host, while the metrics port does not. In this challenge, you will inspect the running container, identify the unnecessary host exposure, update the run script, and recreate the container so the metrics endpoint is no longer published while the billing helper still works.

## 2. Remove the Metrics Host Port

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

