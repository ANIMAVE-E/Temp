# Build Token Leak

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Dockerfile Instructions, Image Builds, Image Layers, Container Lifecycle, Terminal File Editing, Connectivity Testing, Password Security, Secure Coding |
| Lab page | [https://labex.io/labs/build-token-leak-662474](https://labex.io/labs/build-token-leak-662474) |

> Remove a build-time token from a Dockerfile and rebuilt image history while keeping the notifier container functional.

## Steps

1. Introduction
2. Remove the Build Token *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A legacy notifier image was built during a rushed release. The image works, but the Dockerfile includes a private dependency token in a build step, and that token is visible in the image history.

You are reviewing the image after handoff, so the evidence is not limited to the running container. The Dockerfile and image history are part of the security boundary because build instructions can preserve secret strings long after the build finishes.

In this challenge, you will inspect the build evidence, remove the token from the Dockerfile and rebuilt image, and verify the notifier container still runs.

## 2. Remove the Build Token

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

