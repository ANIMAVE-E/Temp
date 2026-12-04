# Architecture and Database Setup

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Asset Identification, Server Status, Service Control, Elevated Privileges, Database Lifecycle, Server Connection, Security Reporting, Service Detection, Port Selection, Target Specification |
| Lab page | [https://labex.io/labs/linux-architecture-and-database-setup-656168](https://labex.io/labs/linux-architecture-and-database-setup-656168) |

> In this lab, you will understand the core architecture of the Metasploit Framework. You will learn how to properly initialize the PostgreSQL database, launch the msfconsole, and manage workspaces to keep your penetration testing data organized.

## Steps

1. Introduction
2. Initialize the PostgreSQL Database *(checked)* *(locked)*
3. Start msfconsole and Check DB Status *(checked)* *(locked)*
4. Create and Manage Workspaces *(checked)* *(locked)*
5. Import Nmap Scans into Workspace *(checked)* *(locked)*
6. Summary *(locked)*

---

## 1. Introduction

The Metasploit Framework is a powerful tool used by security professionals for penetration testing and vulnerability development. A core component of its architecture is the backend database, typically PostgreSQL.

This is worth emphasizing because Metasploit is not just a collection of exploits. It is a workflow platform. The database, modules, sessions, and workspaces all exist to help you manage an engagement as it becomes more complex.

Integrating a database with Metasploit allows you to efficiently store, search, and manage data gathered during your assessments. This includes discovered hosts, open ports, running services, and extracted credentials. By utilizing workspaces, you can logically separate this data for different projects or target networks, ensuring your penetration testing workflow remains clean and organized.

Without that structure, a larger assessment quickly becomes hard to reason about. The database turns one-off commands into persistent knowledge you can revisit and correlate.

In this lab, you will learn how to initialize the PostgreSQL database, interact with the primary Metasploit interface (`msfconsole`), manage project workspaces, and populate your database using built-in scanning tools.

## 2. Initialize the PostgreSQL Database

*Locked on the site. Needs LabEx Pro.*

## 3. Start msfconsole and Check DB Status

*Locked on the site. Needs LabEx Pro.*

## 4. Create and Manage Workspaces

*Locked on the site. Needs LabEx Pro.*

## 5. Import Nmap Scans into Workspace

*Locked on the site. Needs LabEx Pro.*

## 6. Summary

*Locked on the site. Needs LabEx Pro.*

