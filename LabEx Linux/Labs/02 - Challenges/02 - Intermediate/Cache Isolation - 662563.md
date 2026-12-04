# Cache Isolation

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Compose Services, Compose Networks, Port Publishing, Container Connectivity, Network Isolation, Container Logs, Connectivity Testing, Network Segmentation |
| Lab page | [https://labex.io/labs/cache-isolation-662563](https://labex.io/labs/cache-isolation-662563) |

> Keep a Compose cache service reachable to app and worker services while removing host and admin-helper access.

## Steps

1. Introduction
2. Isolate the Cache Service *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A cache service supports app sessions and worker queue state in a Docker Compose stack. During troubleshooting, the cache was published to the host and placed on the same network as an admin helper, even though it is meant to be an internal dependency.

The boundary is cache reachability: the app and worker need it, but the host and admin helper do not. In this challenge, you will keep the cache available to the app and worker while removing host publishing and admin-helper access.

## 2. Isolate the Cache Service

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

