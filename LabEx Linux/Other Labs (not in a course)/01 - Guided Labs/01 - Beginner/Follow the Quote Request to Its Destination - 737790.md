# Follow the Quote Request to Its Destination

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 45 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Log Viewing, Here Documents, Variable Assignment, Connectivity Testing |
| Lab page | [https://labex.io/labs/linux-follow-the-quote-request-to-its-destination-737790](https://labex.io/labs/linux-follow-the-quote-request-to-its-destination-737790) |

> Connect real request logs across an entry and a quote service, repair routing, and preserve working estimates.

## Steps

1. Introduction
2. Give a Fresh Request One Reference *(checked)* *(locked)*
3. Restore the Route and Keep Both Estimates Working *(checked)* *(locked)*
4. Summary *(locked)*

---

## 1. Introduction

PARCEL is a fictional gift studio. Visitors browse an Arc lamp or Clay vase and compare delivery with collection. Collection already returns an estimate, but delivery fails. Your task is to follow a fresh failed request from the entry to the service that answered it, then restore accurate delivery prices without breaking collection.

Basic terminal familiarity is enough. You will edit two short Nginx configuration files, read real logs, and test actual responses. No application programming, SDK, external account, purchase or personal data is needed. All services run on one prepared training instance; this is request correlation, not a full distributed tracing platform.

Use **Website** to browse and request estimates. Use **Workstation** for all commands; it starts in `/home/labex/project/parcel`. Each unit has its own environment. The entry on port `8081` forwards each estimate request to one backend. The delivery service listens on `8091`, and collection on `8092`. A port identifies a network service; `127.0.0.1` means this lab instance when used in Workstation.

## 2. Give a Fresh Request One Reference

*Locked on the site. Needs LabEx Pro.*

## 3. Restore the Route and Keep Both Estimates Working

*Locked on the site. Needs LabEx Pro.*

## 4. Summary

*Locked on the site. Needs LabEx Pro.*

