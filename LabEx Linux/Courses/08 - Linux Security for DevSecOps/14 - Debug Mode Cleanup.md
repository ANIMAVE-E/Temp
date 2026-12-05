# Debug Mode Cleanup

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | Linux Security for DevSecOps |
| Skills | Connectivity Testing, Terminal File Editing, Service Control, Environment Variables, Web Application Risks, Security Controls |
| Lab page | [https://labex.io/labs/debug-mode-cleanup-662277](https://labex.io/labs/debug-mode-cleanup-662277) |

> Disable debug behavior in a running local web service without breaking health checks.

## Steps

1. Introduction
2. Disable Debug Responses *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

You are reviewing a Linux web service after a release rehearsal. The application is reachable and its health check is useful, but the error path still behaves as if the service were in a debugging session.

The risk is information exposure through error responses: stack traces and debug markers can reveal implementation details that normal users should not see. Your mission is to turn off debug behavior through the project configuration, restart the service, and verify that the health path still works.

## 2. Disable Debug Responses

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

