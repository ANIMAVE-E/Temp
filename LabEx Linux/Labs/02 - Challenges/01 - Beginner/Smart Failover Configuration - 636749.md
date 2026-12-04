# Smart Failover Configuration

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 15 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Service Control, Elevated Privileges, Terminal File Editing, Process Inspection, System Journal |
| Lab page | [https://labex.io/labs/ha-web-service-636749](https://labex.io/labs/ha-web-service-636749) |

> Learn to upgrade a basic Keepalived setup into a smart, service-aware high availability system.

## Steps

1. Introduction
2. Define the Health Check *(checked)* *(locked)*
3. Apply the Health Check *(checked)* *(locked)*
4. Verify Logic *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

In this challenge, you are provided with a working Basic High Availability setup. It manages a Virtual IP (VIP), but it has a major flaw: it is **blind**.

The Keepalived service currently checks if the *server* is alive, but it doesn't care if your *web service* (Nginx) is actually running. If Nginx crashes, your users will see an error page, even though the text-book "HA" is technically up.

Your mission is to make this setup **Smart**. You will add a Health Check monitor so that Keepalived can detect when Nginx fails and downgrade its own status.

## 2. Define the Health Check

*Locked on the site. Needs LabEx Pro.*

## 3. Apply the Health Check

*Locked on the site. Needs LabEx Pro.*

## 4. Verify Logic

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

