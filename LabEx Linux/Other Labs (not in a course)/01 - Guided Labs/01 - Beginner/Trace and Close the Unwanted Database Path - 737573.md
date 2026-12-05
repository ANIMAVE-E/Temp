# Trace and Close the Unwanted Database Path

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 60 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Connectivity Testing, Routing Tables, Attack Surface, Firewalls, Network Segmentation, Network Security |
| Lab page | [https://labex.io/labs/linux-trace-and-close-the-unwanted-database-path-737573](https://labex.io/labs/linux-trace-and-close-the-unwanted-database-path-737573) |

> Restrict database connections at a routed gateway while preserving application orders and public status access.

## Steps

1. Introduction
2. Follow an Order and Its Network Path *(checked)* *(locked)*
3. Permit Only the Application Database Path *(checked)* *(locked)*
4. Retest Security and the Shop *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

Corner Shop uses an order application to read and create records in a private PostgreSQL database. Its page works, but a Visitor can also reach the database directly. A working application therefore does not prove that the database boundary is safe.

You will compare real connections, restrict forwarding at the prepared Gateway, and preserve both orders and a public status service. Only basic terminal use is assumed. All people and records are synthetic. The three terminal nodes are containers with separate network namespaces sharing one instance kernel; they are not separate VMs.

## 2. Follow an Order and Its Network Path

*Locked on the site. Needs LabEx Pro.*

## 3. Permit Only the Application Database Path

*Locked on the site. Needs LabEx Pro.*

## 4. Retest Security and the Shop

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

