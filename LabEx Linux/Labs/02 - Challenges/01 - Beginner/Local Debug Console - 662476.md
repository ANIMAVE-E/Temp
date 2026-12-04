# Local Debug Console

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Container Inspection, Port Publishing, Container Lifecycle, Terminal File Editing, Connectivity Testing, Attack Surface |
| Lab page | [https://labex.io/labs/local-debug-console-662476](https://labex.io/labs/local-debug-console-662476) |

> Restrict a containerized debug console to localhost while keeping both the public application and local troubleshooting endpoint usable.

## Steps

1. Introduction
2. Restrict the Debug Binding *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A customer support tool includes a small debug console that operators use during local troubleshooting. The console is still needed, but the current container launch script publishes it too broadly.

The boundary to tighten is the host bind address, not the existence of the console. In this challenge, you will inspect the Docker port binding, update the launch script, and recreate the container so the debug console remains available from localhost only while the main support tool continues to respond.

## 2. Restrict the Debug Binding

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

