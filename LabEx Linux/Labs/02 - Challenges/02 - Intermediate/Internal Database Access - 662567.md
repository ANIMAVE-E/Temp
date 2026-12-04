# Internal Database Access

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Compose Services, Port Publishing, Container Connectivity, Compose Networks, Compose Lifecycle, Terminal File Editing, Network Segmentation |
| Lab page | [https://labex.io/labs/internal-database-access-662567](https://labex.io/labs/internal-database-access-662567) |

> Remove a Compose database host port while preserving application-to-database access through the internal service network.

## Steps

1. Introduction
2. Remove the Database Host Port *(checked)* *(locked)*
3. Summary *(locked)*

---

## 1. Introduction

An order API uses a database service through the Docker Compose network. During local debugging, the database port was also published on the host, and that temporary exposure is still present after the debugging window ended.

The boundary is database reachability: the application needs `database:5432` inside the Compose network, but the host does not need a published database port. In this challenge, you will remove the database host publishing while proving that internal application connectivity still works.

## 2. Remove the Database Host Port

*Locked on the site. Needs LabEx Pro.*

## 3. Summary

*Locked on the site. Needs LabEx Pro.*

