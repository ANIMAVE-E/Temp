# Healthcheck Contract

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Compose Services, Health Checks, Container Inspection, Compose Lifecycle, Terminal File Editing, Connectivity Testing |
| Lab page | [https://labex.io/labs/healthcheck-contract-662565](https://labex.io/labs/healthcheck-contract-662565) |

> Add meaningful Docker Compose healthchecks for an API and database dependency so runtime health reflects real service readiness.

## Steps

1. Introduction
2. Add Readiness Healthchecks *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

An API stack shows containers as running, but the team wants Docker Compose health to reflect real readiness. The API and database processes can start before their service endpoints are actually ready to answer requests.

The operational boundary is the health contract: "container started" is not the same as "service ready." In this challenge, you will add meaningful healthchecks for both services and verify that Compose reports healthy status after the endpoints are actually reachable.

## 2. Add Readiness Healthchecks

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

