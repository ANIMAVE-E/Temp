# Diagnostic Endpoint

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | Linux Security for DevSecOps |
| Skills | Connectivity Testing, Terminal File Editing, Service Control, Environment Variables, Web Application Risks, Attack Surface |
| Lab page | [https://labex.io/labs/diagnostic-endpoint-662279](https://labex.io/labs/diagnostic-endpoint-662279) |

> Disable a sensitive diagnostic endpoint while preserving health checks.

## Steps

1. Introduction
2. Close the Diagnostic Route *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

You are reviewing a local web service before handoff. The service has a required health endpoint for operations, but it also exposes a diagnostic route that returns internal runtime details.

The route boundary is too broad: `/health` should remain available for monitoring, while `/diag` should not expose sensitive internals during normal operation. Your mission is to disable the diagnostic route through configuration and prove the health path still works.

## 2. Close the Diagnostic Route

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

