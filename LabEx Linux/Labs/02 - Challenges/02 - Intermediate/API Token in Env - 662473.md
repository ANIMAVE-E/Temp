# API Token in Env

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Inspection, Container Lifecycle, Bind Mounts, Environment Configuration, Terminal File Editing, Password Security, Secure Coding |
| Lab page | [https://labex.io/labs/api-token-in-env-662473](https://labex.io/labs/api-token-in-env-662473) |

> Move a report uploader API token out of Docker environment variables and into a restricted mounted secret file while preserving uploads.

## Steps

1. Introduction
2. Move the Token Out of Env *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A report uploader sends a daily report to an internal API. It currently receives its API token through a Docker environment variable, which makes the token visible through container inspection.

You are taking over this container during a runtime secret review. The boundary to tighten is not the report workflow itself, but where Docker stores and exposes the token at runtime.

In this challenge, you will move the token out of the container environment and into a restricted file mounted read-only into the container, while proving the uploader can still complete its report job.

## 2. Move the Token Out of Env

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

