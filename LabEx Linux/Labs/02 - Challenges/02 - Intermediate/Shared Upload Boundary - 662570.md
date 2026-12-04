# Shared Upload Boundary

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Compose Services, Bind Mounts, Compose Lifecycle, Container Inspection, Terminal File Editing, Access Control Models |
| Lab page | [https://labex.io/labs/shared-upload-boundary-662570](https://labex.io/labs/shared-upload-boundary-662570) |

> Harden a Compose upload workflow by making the worker's raw upload mount read-only while preserving processed output.

## Steps

1. Introduction
2. Separate Upload Write Access *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

An upload pipeline is running in Docker Compose. The `web` service receives files from users and serves the raw upload directory, while the `worker` service reads those raw files and writes derived output into a separate processed directory.

During a release review, the team notices that both services can write to the raw upload directory. That is wider access than the workflow needs: a worker bug, unsafe processing step, or compromised worker process could overwrite the original user upload instead of only producing derived output.

This is a service-role boundary problem inside a shared volume workflow. In this challenge, you will inspect the running Compose stack, identify the shared upload boundary, and adjust service-specific mount modes so `web` can still write uploads, `worker` can only read raw uploads, and `worker` can still write processed output.

## 2. Separate Upload Write Access

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

