# Split Service Networks

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 35 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Compose Networks, Container Connectivity, Network Isolation, Compose Lifecycle, Terminal File Editing, Connectivity Testing, Network Segmentation |
| Lab page | [https://labex.io/labs/split-service-networks-662571](https://labex.io/labs/split-service-networks-662571) |

> Segment a Docker Compose app so the API can reach the database but the public web service cannot directly connect to it.

## Steps

1. Introduction
2. Segment the Service Networks *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

A Docker Compose app has public web, internal API, and database services. All services currently share one network, so the public web container can directly reach the database even though only the API should need that path.

The network boundary should reflect service roles: web talks to the API, and the API talks to the database. In this challenge, you will split the network membership so required API-to-database access stays available while direct web-to-database access is blocked.

## 2. Segment the Service Networks

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

