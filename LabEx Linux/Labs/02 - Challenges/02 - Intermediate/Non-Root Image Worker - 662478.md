# Non-Root Image Worker

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Processes, Dockerfile Instructions, Image Builds, Container Lifecycle, Container Security, Terminal File Editing, Privileged Access |
| Lab page | [https://labex.io/labs/non-root-image-worker-662478](https://labex.io/labs/non-root-image-worker-662478) |

> Update a Dockerized image processing worker so it runs as a non-root user while preserving its input-to-output job behavior.

## Steps

1. Introduction
2. Run the Worker as Non-Root *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

An image worker processes uploaded files and writes derived output. It was containerized quickly and currently runs as root, even though the job only needs to read from one input mount and write to one output mount.

Because the worker handles uploaded content, its runtime identity is part of the security boundary. In this challenge, you will inspect the running worker identity, update the Dockerfile to run the worker as a non-root UID, rebuild the image, and verify the processing job still succeeds.

## 2. Run the Worker as Non-Root

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

