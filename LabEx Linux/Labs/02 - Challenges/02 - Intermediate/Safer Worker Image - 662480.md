# Safer Worker Image

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Dockerfile Instructions, Image References, Image Builds, Container File Transfer, Container Lifecycle, Terminal File Editing, Secure Coding |
| Lab page | [https://labex.io/labs/safer-worker-image-662480](https://labex.io/labs/safer-worker-image-662480) |

> Rebuild a worker image from a pinned base tag and remove debug leftovers while preserving the worker job output.

## Steps

1. Introduction
2. Rebuild the Worker Image *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A background worker image was changed during incident debugging. It now uses a loose `latest` base tag and leaves a debug marker file in the image.

The incident workaround affects image reproducibility and image contents, not the worker's job contract. In this challenge, you will tighten the Dockerfile by pinning the base image to the approved tag, remove the debug leftover, rebuild the worker, and verify that the worker job still completes.

## 2. Rebuild the Worker Image

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

