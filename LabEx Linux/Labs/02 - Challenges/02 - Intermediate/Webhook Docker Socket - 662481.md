# Webhook Docker Socket

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Inspection, Bind Mounts, Container Lifecycle, Terminal File Editing, Connectivity Testing, Privileged Access, Attack Surface |
| Lab page | [https://labex.io/labs/webhook-docker-socket-662481](https://labex.io/labs/webhook-docker-socket-662481) |

> Remove an unnecessary Docker socket mount from a containerized webhook receiver while preserving the webhook endpoint.

## Steps

1. Introduction
2. Remove the Socket Mount *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A webhook receiver accepts deployment notifications from an internal build system. During an earlier debug session, an operator mounted the host Docker socket into the container to inspect other containers from inside the app.

That debug path is no longer needed, and the socket mount creates a host-control boundary the webhook should not have. In this challenge, you will inspect the running mount state, remove the unnecessary Docker socket mount from the run script, recreate the container, and verify that the webhook endpoint still responds.

## 2. Remove the Socket Mount

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

